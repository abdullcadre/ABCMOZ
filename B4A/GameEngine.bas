B4A=true
Group=Default Group
ModulesStructureVersion=1
Type=Class
Version=13.4
@EndOfDesignText@
' ############################################################
' autor: @Abdullcadre (https://www.b4x.com/android/forum/members/abdull-cadre.115614/)
' Date: 08/04/2026
' Version: 6.1.0
' Description: Universal Game Engine com Fila Sequencial Inquebrável.
'              Suporta Modos: TRACE, SPELLING e CHOICE.
'              Lógica de Progressão: A -> B, 1 -> 2.
' ############################################################

Sub Class_Globals
	Private Root As B4XView
	Private xui As XUI
	
	' --- Common UI ---
	Private imgDisplay As B4XView
	Private lblScore As B4XView
	Private lblInstructions As B4XView
	
	' --- Specific UI Components ---
	Private SD_Keyboard1 As SD_Keyboard
	Private AC_WordGameView1 As AC_WordGameView
	Private ASDraw1 As ASDraw
	Private AC_ChoiceInput1 As AC_ChoiceInput
	
	' --- Logic State ---
	Private GameQueue As List              ' Fila de itens (item_names)
	Private currentItem As String          ' Item atual (ex: "A", "Apple", "1")
	Public currentCategory As String       ' ALPHABET, NUMBERS, etc.
	Public gameMode As String              ' TRACE, SPELLING, CHOICE
	Private TextRecognizer As mTextRecognizer
	' --- Infrastructure ---
	Private hiddenInput As EditText
	Private Const COLOR_PRIMARY As Int = 0xff4AB5FD
	Private Const COLOR_SECONDARY As Int = 0xff237843
	
	
	Private ParticleEffect As AC_VisualEffects
End Sub

Public Sub Initialize As Object
	GameQueue.Initialize
	Return Me
End Sub

' ############################################################
' B4XPAGE LIFECYCLE
' ############################################################

Private Sub B4XPage_Created (Root1 As B4XView)
	Root = Root1
	TextRecognizer.Initialize
	ParticleEffect.Initialize(Root)
	ParticleEffect.DurationMs = 4000
End Sub

Private Sub B4XPage_Appear
	Utils.SetStatusNavBarColor(COLOR_PRIMARY, COLOR_SECONDARY)
	Utils.SetSystemBarsMode("light")
End Sub

' ############################################################
' PUBLIC API
' ############################################################

''' <summary>
''' Configura o jogo antes de iniciar. ItemName "" segue a sequência normal.
''' </summary>
Public Sub SetupGame(Category As String, Mode As String, StartingItem As String)
	currentCategory = Category.ToUpperCase
	gameMode = Mode.ToUpperCase
	BuildGameQueue(StartingItem)
End Sub

''' <summary>
''' Limpa o Root, carrega o layout correto e inicia o desafio.
''' </summary>
Public Sub openGame
	If Not(Root.IsInitialized) Then Return
	
	' Limpeza e troca dinâmica de layout
	Root.RemoveAllViews
	Select gameMode
		Case "TRACE":    Root.LoadLayout("layout_trace")
		Case "SPELLING": Root.LoadLayout("layout_spelling")
		Case "CHOICE":   Root.LoadLayout("layout_choice")
	End Select
	
	' Inicialização de sistemas dependentes de layout
	If gameMode = "SPELLING" Then InitializeKeyboardSystem
	
	RefreshScoreCounter
	ProcessNextChallenge
End Sub

' ############################################################
' LÓGICA DE FILA (SEQUENCIAMENTO ABSOLUTO)
' ############################################################

Private Sub BuildGameQueue(StartingItem As String)
	GameQueue.Clear
	
	' Busca ordenada: (item_name + 0) resolve 1, 2, 10... em vez de 1, 10, 2
	Dim query As String = "SELECT item_name FROM tbl_content WHERE category = ? ORDER BY (item_name + 0), item_name ASC"
	Dim rs As ResultSet = Starter.sqlCurio.ExecQuery2(query, Array As String(currentCategory))
	
	Do While rs.NextRow
		GameQueue.Add(rs.GetString("item_name"))
	Loop
	rs.Close
	
	' Se começar de um ponto específico, removemos o passado da fila
	If StartingItem <> "" Then
		Dim startIndex As Int = GameQueue.IndexOf(StartingItem)
		If startIndex > 0 Then
			For i = startIndex - 1 To 0 Step -1
				GameQueue.RemoveAt(i)
			Next
		End If
	End If
End Sub

Private Sub ProcessNextChallenge
	If GameQueue.Size = 0 Then
		TerminateSession
		Return
	End If 
	' Pega o topo da fila (FIFO)
	currentItem = GameQueue.Get(0)
	GameQueue.RemoveAt(0) 
	UpdateInterface(currentItem)
End Sub

' ############################################################
' RENDERIZAÇÃO DE INTERFACE
' ############################################################

Private Sub UpdateInterface(ItemName As String)
	' Ocultar componentes antes de configurar
	SetComponentVisibility(False)
	
	Select gameMode
		Case "TRACE"
			SetupTraceMode(ItemName)
		Case "SPELLING"
			SetupSpellingMode(ItemName)
		Case "CHOICE"
			SetupChoiceMode(ItemName)
	End Select
	
	LoadItemImage(ItemName)
	SetComponentVisibility(True)
End Sub

Private Sub SetupTraceMode(ItemName As String)
	If ASDraw1.IsInitialized Then
		ASDraw1.Clear
		ASDraw1.StrokeWidth = 10dip
		
		If currentCategory = "ALPHABET" Then
			ASDraw1.setText(ItemName.ToUpperCase & " " & ItemName.ToLowerCase)
			lblInstructions.Text = "Aprende a letra " & ItemName
		Else
			ASDraw1.setText(ItemName)
			lblInstructions.Text = "Aprende o número " & ItemName
		End If
	End If
End Sub

Private Sub SetupSpellingMode(ItemName As String)
	If AC_WordGameView1.IsInitialized Then
		AC_WordGameView1.ClearAll
		AC_WordGameView1.SetWord(ItemName)
		
		' Gera teclado dinâmico
		Dim letters As List = Utils.GenerateLetterSalad(ItemName)
		ConfigureKeyboard(letters)
	End If
End Sub

Private Sub SetupChoiceMode(ItemName As String)
	If AC_ChoiceInput1.IsInitialized Then
		AC_ChoiceInput1.SetChallenge(currentCategory,ItemName)
	End If
End Sub

' ############################################################
' PROCESSAMENTO DE VITÓRIA
' ############################################################

Private Sub HandleVictory
	' 1. Salva progresso no Banco
	Starter.sqlCurio.ExecNonQuery2( _
		"UPDATE tbl_content SET status = 1 WHERE item_name = ? AND category = ?", _
		Array As Object(currentItem, currentCategory))
'	lblScore.TextSize=0 
	' 2. Efeitos e Pontuação
	Celebrate2(Me, Root, lblScore, "win")
'	lblScore.SetTextSizeAnimated(1000,15)
	RefreshScoreCounter
	
	' 3. Próximo da fila (A->B, 1->2)
	Sleep(500)
	ProcessNextChallenge
End Sub

' ############################################################
' SISTEMA DE TECLADO E AJUDA (MÉTODOS QUE FALTAVAM)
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
	' Preenche 4 linhas de 4 teclas
	For i = 0 To 15 Step 4
		Dim Row(4) As String
		For j = 0 To 3 : Row(j) = Letters.Get(i + j) : Next
			Ck.AddSimpleCharToNewRow(Row)
		Next 
		SD_Keyboard1.SetKeyboard(hiddenInput, "GameKeyboard", Ck, True, hiddenInput)
		SD_Keyboard1.ShifOn(True)
	End Sub
	
Private Sub ShowHelpHint
	' 1. Validação de Segurança
	If currentItem = "" Then Return
    
	' 2. Lógica para SHAPES e NATIONAL_SYMBOLS (Exibição de Charada/Dica)
'	If currentCategory = "NATIONAL_SYMBOLS" Or currentCategory = "SHAPES" Then
		Dim riddle As String = Starter.GetItemRiddle(currentItem)
        
		If gameMode = "CHOICE" Then
			' Emite um Toast se for modo de escolha
			' Nota: Usando B4XPages.ShowToast ou uma biblioteca de Toast padrão do seu projeto
			MsgboxAsync(riddle, "DICA")
		Return
		End If
        
		' Feedback sonoro de que a dica foi aberta
		Utils.PlayFeedback(Me, "click.wav")
'		Return
'	End If
    
	' 3. Lógica legada para modo SPELLING (Revelar letras iniciais)
	If gameMode = "SPELLING" And AC_WordGameView1.IsInitialized Then
		AC_WordGameView1.ClearAll 
		Dim revealCount As Int = IIf(currentItem.Length > 4, 2, 1)
		Dim hint As String = currentItem.SubString2(0, revealCount)
        
		For i = 0 To hint.Length - 1
			AC_WordGameView1.AddChar(hint.CharAt(i))
		Next
		Return
	End If
End Sub
' ############################################################
' EVENTOS
' ############################################################
  
Private Sub btnAction_Click
	Utils.PlayFeedback(Me, "click.wav")
	Dim btn As B4XView = Sender
	Select btn.Tag
		Case "done":  
			If gameMode = "TRACE" Then 
				' Validação simples de precisão
				If TextRecognizer.Compare(ASDraw1.l, ASDraw1.ImageComplete) > 0.5 Then
					HandleVictory
					Dim GridPage As AC_LetterGrid = B4XPages.GetPage("grelhaLetras")
					GridPage.FillGrid
				Else
					Celebrate2(Me,Root,Null,"loser")
				End If
			End If
			
			 
		Case "clear": If ASDraw1.IsInitialized Then ASDraw1.Clear
		Case "help":  ShowHelpHint
	End Select
End Sub

Private Sub SD_Keyboard1_Digit(Key As String)
	Dim k As String = Key.Trim
	If k = "" Then
		AC_WordGameView1.Backspace
	Else
		AC_WordGameView1.AddChar(k.ToUpperCase)
	End If
End Sub

Sub AC_WordGameView1_Finished (FullWord As String, Success As Boolean)
	If Success Then HandleVictory Else Celebrate2(Me, Root, lblScore, "loser")
End Sub

Sub AC_ChoiceInput1_OptionSelected (Value As String, IsCorrect As Boolean)
	If IsCorrect Then HandleVictory Else Celebrate2(Me, Root, lblScore, "loser")
End Sub

' ############################################################
' HELPERS DE UI
' ############################################################

Private Sub RefreshScoreCounter 
	If lblScore.IsInitialized Then
		lblScore.Text = Starter.GetTotalPoints(currentCategory)
	End If
End Sub

Private Sub SetComponentVisibility(Visible As Boolean)
	Dim alpha As Int = IIf(Visible, 1, 0)
	If imgDisplay.IsInitialized Then imgDisplay.Alpha = alpha
	If ASDraw1.IsInitialized Then ASDraw1.mBase.Alpha = alpha
	If AC_WordGameView1.IsInitialized Then AC_WordGameView1.mBase.Alpha = alpha
	If AC_ChoiceInput1.IsInitialized Then AC_ChoiceInput1.mBase.Alpha = alpha
End Sub

Private Sub LoadItemImage(ItemName As String)
	Try
		Dim cleanName As String = Utils.NormalizeFileName(ItemName).ToLowerCase
		Dim fileName As String = cleanName & ".png"
		Log(fileName)
		If (File.Exists(File.DirAssets, fileName)) Then
			If imgDisplay.IsInitialized Then
				imgDisplay.SetBitmap(xui.LoadBitmapResize(File.DirAssets, fileName, imgDisplay.Width, imgDisplay.Height, True))
			End If
		End If 
		
	Catch
'		tambor mapiko
		Log("Erro imagem: " & ItemName)
	End Try
End Sub

Private Sub TerminateSession
	B4XPages.ShowPageAndRemovePreviousPages("vitoryscreen")
	Starter.ResetPoints(currentCategory)
End Sub

Private Sub ImageView1back_Click
	Utils.PlayFeedback(Me, "click.wav")
	B4XPages.ClosePage(Me)
End Sub

Sub Celebrate2(target As Object,parent As B4XView,view As B4XView, loser As String) 
	If loser="loser" Then
		Utils.PlayFeedback(target,"loser.wav")
		ParticleEffect.Celebrate(ParticleEffect.MODE_DEFEAT)
	End If
	If loser="win" Then
		Utils.PlayFeedback(target,"win.wav")
		ParticleEffect.Celebrate(ParticleEffect.MODE_EXPLOSION)
		If view.IsInitialized Then
			ParticleEffect.Celebrate2("+1", view)
		End If
	End If
End Sub


 