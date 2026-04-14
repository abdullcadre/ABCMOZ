B4A=true
Group=Default Group
ModulesStructureVersion=1
Type=Class
Version=13.4
@EndOfDesignText@
' ############################################################
' autor: @Abdullcadre (https://www.b4x.com/android/forum/members/abdull-cadre.115614/)
' Date: 09/04/2026
' Version: 6.9.0
' Description: Universal Game Engine com correções de sintaxe e teclado.
' ############################################################

Sub Class_Globals
	Private Root As B4XView
	Private xui As XUI 
	' --- UI Core ---
	Private imgDisplay As B4XView
	Private lblScore As B4XView
'	Private lblInstructions As B4XView
	
	' --- Custom Components ---
	Private SD_Keyboard1 As SD_Keyboard
	Private AC_WordGameView1 As AC_WordGameView
	Private ASDraw1 As ASDraw
	Private AC_ChoiceInput1 As AC_ChoiceInput
	
	' --- Engine State ---
	Private GameQueue As List
	Private currentItem As String
	Public  currentCategory As String
	Public  gameMode As String
	
	' --- Services ---
	Private TextRecognizer As mTextRecognizer
	Private ParticleEffect As AC_VisualEffects
	Private hiddenInput As EditText
	
	' --- Constants ---
	Private Const COLOR_PRIMARY As Int = 0xff4AB5FD
	Private Const COLOR_SECONDARY As Int = 0xff237843
	Private AC_ImageProcessor1 As AC_ImageProcessor
	Private Button1Help As Button
End Sub

Public Sub Initialize As Object
	GameQueue.Initialize
	Return Me
End Sub

' ############################################################
' LIFECYCLE
' ############################################################

Private Sub B4XPage_Created (Root1 As B4XView)
	Root = Root1
	TextRecognizer.Initialize
	ParticleEffect.Initialize(Root)
	ParticleEffect.DurationMs = 4000 
End Sub

' ############################################################
' PUBLIC CONTROL
' ############################################################

Public Sub SetupGame(Category As String, Mode As String, StartingItem As String)
	currentCategory = Category.ToUpperCase
	gameMode = Mode.ToUpperCase
	BuildGameQueue(StartingItem)
End Sub

Public Sub openGame
	Log("openGame")
	If Not(Root.IsInitialized) Then Return
	Root.Visible=True
	Root.RemoveAllViews
	Dim layoutName As String = "layout_" & gameMode.ToLowerCase 
	Root.LoadLayout(layoutName)  
	If gameMode = "SPELLING" Then InitializeKeyboardSystem 
	RefreshScoreCounter
	ProcessNextChallenge  
End Sub

' ############################################################
' DATA & QUEUE LOGIC
' ############################################################

Private Sub BuildGameQueue(StartingItem As String)
	GameQueue.Clear
	
	Dim query As String
	If currentCategory = "ALPHABET" Or currentCategory = "NUMBERS" Then
		query = "SELECT item_name FROM tbl_content WHERE category = ? ORDER BY (item_name + 0), item_name ASC"
	Else
		query = "SELECT item_name FROM tbl_content WHERE category = ? AND status = 0 ORDER BY RANDOM()"
	End If
	
	Dim rs As ResultSet = Starter.sqlCurio.ExecQuery2(query, Array As String(currentCategory))
	Do While rs.NextRow
		GameQueue.Add(rs.GetString("item_name"))
	Loop
	rs.Close
'	rs.ColumnCount
	' Correção Erro 102: Verificação de existência na lista (IndexOf)
	If StartingItem <> "" Then
		Dim idx As Int = -1
		For i = 0 To GameQueue.Size - 1
			If GameQueue.Get(i) = StartingItem Then
				idx = i
				Exit
			End If
		Next 
		If idx > 0 Then
			For i = idx - 1 To 0 Step -1 : GameQueue.RemoveAt(i) : Next
			End If
		End If
	End Sub

Private Sub ProcessNextChallenge 
'	AC_ChoiceInput1.
	If GameQueue.Size = 0 Then
		TerminateSession 
	Else 
'		Log("GameQueue.Size:"&GameQueue.Size)
'Q		Log("GameQueue: "&GameQueue.Get(0))
		currentItem = GameQueue.Get(0)
		GameQueue.RemoveAt(0)
		UpdateInterface
	End If 
End Sub

' ############################################################
' GAMEPLAY MODES
' ############################################################

Private Sub UpdateInterface
	SetComponentVisibility(False) 
	Select gameMode
		Case "TRACE":    SetupTraceMode
		Case "SPELLING": SetupSpellingMode
		Case "CHOICE":   SetupChoiceMode
		Case "MAP":   SetupChoiceMode
	End Select 
	LoadItemImage(currentItem)
	SetComponentVisibility(True)
End Sub

Private Sub SetupTraceMode
	If Not(ASDraw1.IsInitialized) Then Return
	ASDraw1.Clear
	ASDraw1.StrokeWidth = 12dip 
	Dim isAlpha As Boolean = (currentCategory = "ALPHABET")
'	lblInstructions.Text = IIf(isAlpha, "Aprende a letra ", "Aprende o número ") & currentItem
	ASDraw1.setText(IIf(isAlpha, currentItem.ToUpperCase & " " & currentItem.ToLowerCase, currentItem))
End Sub

Private Sub SetupSpellingMode
	If Not(AC_WordGameView1.IsInitialized) Then Return
	AC_WordGameView1.ClearAll
	AC_WordGameView1.SetWord(currentItem)
	' Correção Erro 150: Agora a sub existe abaixo
	ConfigureKeyboard(Utils.GenerateLetterSalad(currentItem))
End Sub

Private Sub SetupChoiceMode
	If AC_ChoiceInput1.IsInitialized Then
		AC_ChoiceInput1.mBase.tag="click"
		AC_ChoiceInput1.SetChallenge(currentCategory, currentItem) 
	End If
End Sub

' ############################################################
' SISTEMA DE TECLADO (CORREÇÃO DE ERROS DE COMPILAÇÃO)
' ############################################################

Private Sub InitializeKeyboardSystem
	If SD_Keyboard1.IsInitialized Then
		SD_Keyboard1.SpecialKeyFont = xui.CreateMaterialIcons(22)
		SD_Keyboard1.GetBase.SetColorAndBorder(COLOR_SECONDARY, 0dip, Colors.Transparent, 8dip)
		
		If Not(hiddenInput.IsInitialized) Then
			hiddenInput.Initialize("HiddenInput")
			Root.AddView(hiddenInput, 0, 0, 10dip, 10dip)
		End If
		hiddenInput.Visible = False
	End If
End Sub

Private Sub ConfigureKeyboard(Letters As List)
	If Not(SD_Keyboard1.IsInitialized) Then Return
	Dim Ck As CustomKey
	Ck.Initialize
	
	' Preenche 4 linhas de 4 teclas (Total 16)
	For i = 0 To 12 Step 4
		Dim Row(4) As String
		For j = 0 To 3
			Row(j) = Letters.Get(i + j)
		Next
		Ck.AddSimpleCharToNewRow(Row)
	Next
	
	SD_Keyboard1.SetKeyboard(hiddenInput, "GameKeyboard", Ck, True, hiddenInput)
	SD_Keyboard1.ShifOn(True)
End Sub

' ############################################################
' ACTIONS & FEEDBACK
' ############################################################

Private Sub HandleVictory As ResumableSub
	Log("HandleVictory")
	Starter.sqlCurio.ExecNonQuery2("UPDATE tbl_content SET status = 1 WHERE item_name = ? AND category = ?", _
		Array As Object(currentItem, currentCategory)) 
	PlayCelebration(True)
	RefreshScoreCounter 
	Sleep(1500)
	ProcessNextChallenge
	Return True
End Sub

Private Sub ShowHelpHint
	' 1. Segurança: Verifica se existe um item ativo
	If currentItem = "" Then Return
	Log(gameMode)
	' 2. Fluxo por Modo de Jogo
	Select gameMode
		Case "CHOICE", "MAP"
			' Busca a charada (riddle) no banco de dados
			Dim riddle As String = Starter.GetItemRiddle(currentItem)  
				MsgboxAsync(riddle, "DICA")
				Utils.PlayFeedback(Me, "click.wav") 
		Case "SPELLING"
			' Lógica de revelar letras iniciais
			If AC_WordGameView1.IsInitialized Then
				AC_WordGameView1.ClearAll
				
				' Define quantas letras revelar (1 para palavras curtas, 2 para longas)
				Dim revealCount As Int = IIf(currentItem.Length > 4, 2, 1)
				Dim hint As String = currentItem.SubString2(0, revealCount)
				
				' Adiciona as letras ao componente visual
				For i = 0 To hint.Length - 1
					AC_WordGameView1.AddChar(hint.CharAt(i))
				Next
				
				Utils.PlayFeedback(Me, "click.wav")
			End If
			
		Case "TRACE"
			' Opcional: No modo de desenho, você pode mostrar um Toast com o nome do item
			' ou simplesmente não fazer nada se não houver dica visual necessária.
	End Select
End Sub

Private Sub PlayCelebration(Success As Boolean)
	If Success Then
		Utils.PlayFeedback(Me, "win.wav")
		ParticleEffect.Celebrate(ParticleEffect.MODE_EXPLOSION)
		If lblScore.IsInitialized Then ParticleEffect.Celebrate2("+1", lblScore)
	Else
		Utils.PlayFeedback(Me, "loser.wav")
		ParticleEffect.Celebrate(ParticleEffect.MODE_DEFEAT)
	End If
	
End Sub

' ############################################################
' EVENTOS
' ############################################################

Private Sub btnAction_Click
	Dim btn As B4XView = Sender
	Select btn.Tag
		Case "done":
			If gameMode = "TRACE" Then
				If TextRecognizer.Compare(ASDraw1.l, ASDraw1.ImageComplete) > 0.5 Then 
					HandleVictory
					Dim GridPage As AC_LetterGrid = B4XPages.GetPage("grelhaLetras")
					GridPage.FillGrid
				Else
					PlayCelebration(False)
				End If
			End If
		Case "clear": If ASDraw1.IsInitialized Then ASDraw1.Clear
		Case "help":  ShowHelpHint
	End Select
End Sub

' Evento do Teclado SD
Private Sub SD_Keyboard1_Digit(Key As String)
	Dim k As String = Key.Trim
	If k = "" Then
		AC_WordGameView1.Backspace
	Else
		AC_WordGameView1.AddChar(k.ToUpperCase)
	End If
End Sub

Sub AC_WordGameView1_Finished (FullWord As String, Success As Boolean)
	If Success Then HandleVictory Else PlayCelebration(False)
End Sub

Sub AC_ChoiceInput1_OptionSelected (Value As String, IsCorrect As Boolean)
	If IsCorrect Then
		Wait For(HandleVictory) Complete (Result As Boolean)
	Else
		PlayCelebration(False)
	End If
	AC_ChoiceInput1.ReleaseLock
End Sub

' ############################################################
' HELPERS
' ############################################################

Private Sub RefreshScoreCounter
	If lblScore.IsInitialized Then lblScore.Text = Starter.GetTotalPoints(currentCategory)
End Sub

Private Sub SetComponentVisibility(Visible As Boolean)
	Dim alpha As Float = IIf(Visible, 1.0, 0.0)
	If imgDisplay.IsInitialized Then imgDisplay.Alpha = alpha
	If ASDraw1.IsInitialized Then ASDraw1.mBase.Alpha = alpha
	If AC_WordGameView1.IsInitialized Then AC_WordGameView1.mBase.Alpha = alpha
	If AC_ChoiceInput1.IsInitialized Then AC_ChoiceInput1.mBase.Alpha = alpha
	If AC_ImageProcessor1.IsInitialized Then AC_ImageProcessor1.mBase.Alpha = alpha
	If 	Button1Help.IsInitialized Then Button1Help.Visible=Starter.kvs.Get("help")
	
End Sub

Private Sub LoadItemImage(ItemName As String)
	Log(ItemName)
	Try
		Dim fileName As String = Utils.NormalizeFileName(ItemName).ToLowerCase & ".png"
		If (File.Exists(File.DirAssets, fileName)) And imgDisplay.IsInitialized Then
		imgDisplay.SetBitmap(xui.LoadBitmapResize(File.DirAssets, fileName, imgDisplay.Width, imgDisplay.Height, True))	
		End If 
		If AC_ImageProcessor1.IsInitialized Then
			Sleep(10)
			AC_ImageProcessor1.IsolateProvince(ItemName.ToLowerCase) 
		End If
	Catch 
		 Log("Image Error: " & ItemName) 
	End Try
End Sub

Private Sub TerminateSession
	B4XPages.GetPage("vitoryscreen").As(ShowVictoryScreen).category=currentCategory
	B4XPages.ShowPageAndRemovePreviousPages("vitoryscreen")
	Starter.ResetPoints(currentCategory) 
	Starter.InsertCertificate(currentCategory&".png",currentCategory)
	
	
End Sub

Private Sub ImageView1back_Click
	Utils.PlayFeedback(Me,"click.wav")
	B4XPages.ClosePage(Me)
End Sub 

'Return True to close, False to cancel
Private Sub B4XPage_CloseRequest As ResumableSub 
	Return True
'	' Mostrar mensagem de confirmação
'	Dim messageResult As Object = xui.Msgbox2Async("Queres mesmo sair do jogo?", "Sair", "Sim", "", "Não", Null)
'	Wait For (messageResult) Msgbox_Result (Result As Int)
'    
'	If Result = xui.DialogResponse_Positive Then
'		Return True
'	End If
'	Return True
'	Return False
End Sub
 