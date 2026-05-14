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
	Dim Root As B4XView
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
	Private ImageView1help As ImageView
	Private ProgressBar1 As ProgressBar
	Private Label1title As Label
	Private Label2tip As B4XView
	Private Label1progress As Label
	Dim isponed As Boolean=False
	Dim popup As B4XDialog
	Private Label2content As Label
	Private Label3error As Label
	Private ProgressBar2 As ProgressBar
	Private Label1msg As Label
	Private Panel1certPanel As Panel
	Private ImageView2cert As ImageView
	Dim FileName As String = "cert.png"
	Public Provider As FileProvider
	Private Panel2 As Panel
	Private Label1math As Label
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
	popup.Initialize(Root)
	popup.BackgroundColor=0xFFF9F9F9
	popup.OverlayColor=0xFFF9F9F9
	popup.BorderWidth=0 
	Provider.Initialize
End Sub


Public Sub AnimateFromBotton
    #if B4A
	Root.Top = 100%y
	Root.SetLayoutAnimated(300, 0, 0, Root.Width, Root.Height)
    #End If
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
	If gameMode = "SPELLING" Or gameMode="MATH" Then InitializeKeyboardSystem 
	RefreshScoreCounter
	ProcessNextChallenge 
	ApplyTheme
'	Sleep(20)
'	TerminateSession
End Sub

Private Sub ApplyTheme
	Utils.SetStatusNavBarColor(Colors.White, Root.Color)
	Utils.SetSystemBarsMode("navdark")
	Utils.SetSystemBarsMode("light")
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
	If GameQueue.Size = 0 Then
		popupWinnder
'		TerminateSession 
	Else 
		currentItem = GameQueue.Get(0)  
		If gameMode="TRACE" Then
		Dim query As String = "UPDATE tbl_content SET status = 2 WHERE item_name = ? AND category = ? AND status <> 1" 
		Starter.sqlCurio.ExecNonQuery2(query, Array As Object(currentItem, currentCategory))
'		Log("Update attempted for: " & currentItem) 
		Log(query)
		Dim GridPage As AC_LetterGrid = B4XPages.GetPage("grelhaLetras")
		GridPage.openGame
		End If 
		GameQueue.RemoveAt(0)
		UpdateInterface 
	End If 
End Sub

' ############################################################
' GAMEPLAY MODES
' ############################################################

Private Sub UpdateInterface
	Log(gameMode)
	SetComponentVisibility(False) 
	Select gameMode
		Case "TRACE":    SetupTraceMode
		Case "SPELLING": SetupSpellingMode
		Case "CHOICE":   SetupChoiceMode
		Case "MAP":   SetupChoiceMode
		Case "MATH": SetupMATHMode  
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
	ConfigureKeyboard(Utils.GenerateLetterSalad(currentItem))
End Sub
 ' autor: @Abdullcadre (https://www.b4x.com/android/forum/members/abdull-cadre.115614/)
' Date: 13/05/2026
' Version: 1.5.0
' Description: Evaluates math expressions using Split (requires spaces between parts).

Public Sub Calculate1(Expression As String) As Double
	Try
		' 1. Faz o split por espaço.
		' Importante: A string deve ser "4 + 5" e não "4+5"
		Dim parts() As String = Regex.Split("\s+", Expression.Trim)
        
		If parts.Length < 3 Then
			' Se não houver espaços, tentamos uma limpeza manual (opcional)
			Log("Erro: Use espaços entre os números e o operador (ex: 4 + 5)")
			Return 0
		End If
        
		Dim val1 As Double = parts(0)
		Dim op   As String = parts(1).ToLowerCase
		Dim val2 As Double = parts(2)
        
		Select op
			Case "+"
				Return val1 + val2
			Case "-"
				Return val1 - val2
			Case "*", "x"
				Return val1 * val2
			Case "/"
				If val2 = 0 Then Return 0
				Return val1 / val2
			Case Else
				Log("Operador desconhecido: " & op)
				Return 0
		End Select
	Catch
		Log("Erro no Split/Cálculo: " & LastException.Message)
		Return 0
	End Try
End Sub

Private Sub SetupMATHMode
	Label1math.Text=currentItem&" =?"
	ConfigureKeyboard(Utils.GenerateNumberSalad(Calculate1(currentItem)))
	ImageView1help.Visible=False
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
		SD_Keyboard1.GetBase.SetColorAndBorder(Colors.Transparent, 0dip, Colors.Transparent, 8dip)
'		SD_Keyboard1.keyShiftUp'.SetColorAndBorder(Colors.Transparent, 0dip, Colors.Transparent, 8dip)
		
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
	Log(Letters.Size-1)
	Dim final As Int=Letters.Size-1
	If gameMode="MATH" Then
		Dim final As Int=Letters.Size-1
		Else
		Dim final As Int=12		
	End If
	
	For i = 0 To final Step 4
		Dim Row(4) As String
		For j = 0 To 3
			Row(j) = Letters.Get(i + j)
		Next
		Ck.AddSimpleCharToNewRow(Row)
	Next
	' Preenche 4 linhas de 4 teclas (Total 16)

	SD_Keyboard1.SetKeyboard(hiddenInput, "GameKeyboard", Ck, True, hiddenInput)
	SD_Keyboard1.ShifOn(True)
End Sub

' ############################################################
' ACTIONS & FEEDBACK
' ############################################################

Private Sub HandleVictory(sucess As Boolean) As ResumableSub
	PlayCelebration(sucess)
If sucess Then
		Dim query As String="UPDATE tbl_content SET status = 1 WHERE item_name = ? AND category = ?"
		Starter.sqlCurio.ExecNonQuery2(query, Array As Object(currentItem, currentCategory))   
		RefreshScoreCounter 
		ProcessNextChallenge 
Else
'		Sleep(200)
		erro
End If
	Return sucess
End Sub



Sub erro 
	popuploser
	If ASDraw1.IsInitialized Then	ASDraw1.Enable=False
	Label3error.Visible=True
	ProgressBar2.Visible=True
	Utils.SetNativeColors(ProgressBar2,0xFFFF6347,0xFFFF6325)
	Utils.SetThickness(ProgressBar2,3)
	For i = 100 To 0 Step -1 
		ProgressBar2.Progress = i
		
		Label3error.text= Starter.GetErrorMessage(currentCategory,gameMode,i)' "ⓘ Oups! Resposta errada."&CRLF&"Vamos tentar outra vez! em "&i& " s"
		Sleep(10) ' espera 100ms
	Next 
	ProgressBar2.Visible=False
	Label3error.Visible=False 
	If ASDraw1.IsInitialized  Then	ASDraw1.Enable= True
	If gameMode="TRACE" Then ASDraw1.Clear
	If gameMode="CHOICE" Or gameMode="MAP" Then 	AC_ChoiceInput1.ResetAllOptions 
	If gameMode="SPELLING" Then AC_WordGameView1.ClearAll
'	If gameMode="MATH" Then AC_WordGameView1.ClearAll
	Log(gameMode)
	closepopup
End Sub


Private Sub ShowHelpHint
	' 1. Segurança: Verifica se existe um item ativo
	If currentItem = "" Then Return
'	Log(gameMode)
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
'		ParticleEffect.Celebrate(ParticleEffect.MODE_DEFEAT)
	End If 
End Sub

' ############################################################
' EVENTOS
' ############################################################

Private Sub btnAction_Click
	Dim btn As B4XView = Sender 
	Log(btn.Tag)
	Select btn.Tag 
		Case "done":
			If gameMode = "TRACE" Then
				If TextRecognizer.Compare(ASDraw1.l, ASDraw1.ImageComplete) > 0.5 Then 
					Wait For(HandleVictory(True)) Complete (Result As Boolean)
					Dim GridPage As AC_LetterGrid = B4XPages.GetPage("grelhaLetras")
					GridPage.openGame
				Else
					Wait For(HandleVictory(False)) Complete (Result As Boolean)
				End If
			End If
		Case "clear": 
'			If Label3error.IsInitialized Then Return
			If ASDraw1.IsInitialized Then
				ASDraw1.Clear
			End If
			 
		Case "help":  ShowHelpHint
		Case "btn_play_again" :
			Starter.ResetPoints(currentCategory)
			SetupGame(currentCategory,gameMode,"")
			openGame
			
			
'			Dim achome As AC_Home = B4XPages.GetPage("home")
'			achome.adjust
			
		Case "certificate" : 
'			openvitoryscreen
'			Panel1certPanel
'			share
		Case "btn_view_certificate":
			ShareCertificate
'			openImg
	End Select
End Sub



'autor: @Abdullcadre (https://www.b4x.com/android/forum/members/abdull-cadre.115614/)
'Date: 14/05/2026
'Version: 1.5.0
'Description: Unified and Internationalized Certificate Generation and Sharing.


Private Sub ShareCertificate
	Utils.PlayFeedback(Me, "click.wav")
    
	' 1. Gerar e Salvar o ficheiro temporário
	Dim FileName As String = "certificado_conquista.png"
	Dim Out As OutputStream = File.OpenOutput(Provider.SharedFolder, FileName, False)
	Utils.GerarCertificado(currentCategory).WriteToStream(Out, 100, "PNG")
	Out.Close
    
	' 2. Mensagem de Partilha Localizada
	Dim msg As String = Starter.loc.Localize("share_message")
	msg = msg.Replace("{REASON}", Utils.GetTextoCategoria(currentCategory))
	msg = msg.Replace("{APP}", Application.LabelName)
    
	Dim PlayStoreUrl As String = "https://play.google.com/store/apps/details?id=" & Application.PackageName
	Dim FinalMessage As String = msg & CRLF & PlayStoreUrl
    
	' 3. Intent de Partilha
	Dim in As Intent
	in.Initialize(in.ACTION_SEND, "")
	in.SetType("image/png")
	in.PutExtra("android.intent.extra.STREAM", Provider.GetFileUri(FileName))
	in.PutExtra("android.intent.extra.TEXT", FinalMessage)
	in.Flags = 1 ' FLAG_GRANT_READ_URI_PERMISSION
    
	Dim jo As JavaObject
	Dim chooser As Intent = jo.InitializeStatic("android.content.Intent").RunMethod("createChooser", Array(in, Starter.loc.Localize("btn_share")))
	StartActivity(chooser)
End Sub



Sub openImg
	Dim Out As OutputStream
	Out = File.OpenOutput(Provider.SharedFolder, FileName, False)
	Utils.GerarCertificado(currentCategory).WriteToStream(Out, 100, "PNG")
	Out.Close
	Dim in As Intent
	in.Initialize(in.ACTION_VIEW, "")
	Provider.SetFileUriAsIntentData(in, FileName)
	in.SetType("image/*")
	StartActivity(in)
End Sub






'
'Private Sub share
'	Utils.PlayFeedback(Me, "click.wav")
'	
'	Dim Out As OutputStream
'	Out = File.OpenOutput(Provider.SharedFolder, FileName, False)
'	Utils.GerarCertificado(currentCategory).WriteToStream(Out, 100, "PNG")
'	Out.Close
'	' --- Construção da Mensagem Personalizada ---
'	Dim ApplicationLabel As String = Application.LabelName
'	Dim PackageName As String = Application.PackageName
'	Dim PlayStoreUrl As String = "https://play.google.com/store/apps/details?id=" & PackageName
'	' Usamos CRLF para quebrar linhas e tornar o texto legível no WhatsApp/Telegram
'	Dim ShareMessage As String
'	ShareMessage = "Confira o meu certificado que consegui " & Utils.GetTextoCategoria(currentCategory) & " no jogo " & ApplicationLabel & "!" & CRLF & CRLF & _
'	               "Baixe o jogo, aprenda e conquiste seu certificado também:" & CRLF & _
'	               PlayStoreUrl
'	
'	Dim in As Intent
'	in.Initialize(in.ACTION_SEND, "")
'	in.SetType("image/png")
'	
'	' Adiciona a Imagem e o Texto
'	in.PutExtra("android.intent.extra.TITLE", "Certificado de Conquista")
'	in.PutExtra("android.intent.extra.STREAM", Provider.GetFileUri(FileName))
'	in.PutExtra("android.intent.extra.TEXT", ShareMessage)
'	in.Flags = 1 ' FLAG_GRANT_READ_URI_PERMISSION
'	' Uso do JavaObject para evitar o erro de "Unknown member: createchooser"
'	Dim jo As JavaObject
'	Dim chooser As Intent = jo.InitializeStatic("android.content.Intent").RunMethod("createChooser", Array(in, "Partilhar Certificado"))
'	StartActivity(chooser)
'End Sub


 
Sub AC_WordGameView1_Finished (FullWord As String, Success As Boolean)
'	Log(Success)
	Wait For(HandleVictory(Success)) Complete (Result As Boolean) 
End Sub

Sub AC_ChoiceInput1_OptionSelected (Value As String, IsCorrect As Boolean)
	Sleep(90)
	Wait For(HandleVictory(IsCorrect)) Complete (Result As Boolean) 
	AC_ChoiceInput1.ReleaseLock
End Sub

' Evento do Teclado SD
Private Sub SD_Keyboard1_Digit(Key As String) 
	If gameMode="MATH" Then
		Log(Key.As(Int))
		Log(currentItem)
		Log(Calculate1(currentItem))
		Log(Key)
		Dim Success As Boolean = Calculate1(currentItem)=Key 
		Wait For(HandleVictory(Success)) Complete (Result As Boolean)
		Else
	Dim k As String = Key.Trim
	If k = "" Then
		AC_WordGameView1.Backspace
	Else
		AC_WordGameView1.AddChar(k.ToUpperCase)
	End If
	
	If SD_Keyboard1.ShiftStatus=False Then
		SD_Keyboard1.ShifOn(True)
	End If	
	End If 
End Sub


' ############################################################
' HELPERS
' ############################################################

Private Sub RefreshScoreCounter
'	Label2tip.Visible=False
'	Log(Starter.GetCategoryContext(currentCategory))
	Dim Context As Map =Starter.GetCategoryContext(currentCategory)
	If Label2tip.IsInitialized Then
		Label2tip.Text=Context.Get("question")
	End If
	If Label1title.IsInitialized Then
		Label1title.Text=Context.Get("title")
	End If
'	Label2tip.SetVisibleAnimated(500,True)
	If lblScore.IsInitialized Then lblScore.Text = Starter.GetTotalPoints(currentCategory)
	 
 

	Dim jogosFeitos As Int = Starter.GetTotalPoints(currentCategory)
	Dim totalJogos As Int = Starter.GetAllgames(currentCategory)

	Dim percentagem As Double = 0

	If totalJogos > 0 Then
		percentagem = (jogosFeitos / totalJogos) * 100
	End If
	
	ProgressBar1.Progress=percentagem
	Utils.SetNativeColors(ProgressBar1,Label2tip.TextColor,Label2tip.Color)
	Label1progress.Text=jogosFeitos&"/"&totalJogos
	
	
	
	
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
'	Log(ItemName)
	Try
		Dim FileName As String = Utils.NormalizeFileName(ItemName).ToLowerCase & ".png"
		If (File.Exists(File.DirAssets, FileName)) And imgDisplay.IsInitialized Then
		imgDisplay.SetBitmap(xui.LoadBitmapResize(File.DirAssets, FileName, imgDisplay.Width, imgDisplay.Height, True))	
		End If 
		If AC_ImageProcessor1.IsInitialized Then
			Sleep(10)
			AC_ImageProcessor1.IsolateProvince(ItemName.ToLowerCase) 
		End If
	Catch 
		 Log("Image Error: " & ItemName) 
	End Try
End Sub

'Private Sub TerminateSession 
'	Dim jogosFeitos As Int = Starter.GetTotalPoints(currentCategory)
'	Dim totalJogos As Int = Starter.GetAllgames(currentCategory) 
'	Dim percentagem As Double = 0 
'	Dim percentage As Double = 0
'	If totalJogos > 0 Then
'		percentagem = (jogosFeitos / totalJogos) * 100
'		percentage = (jogosFeitos / totalJogos) * 100
'	End If 
'	Log(percentagem)
'	
'	
'	' Logical check for completion and certification
'	If percentage >= 100 Then
'		' 1. Assign category to the victory screen
'	
'    
'		' 4. Reset points for the next run
''		Starter.ResetPoints(currentCategory)
'    
'		' 5. Optional: open profile or advance
'		' openprofile
'	Else
'		' Logic for when the child finishes but didn't hit 100%
'		' You can call the GetDynamicRetryMessage here to show the "Try Again" screen
'		Log("Score below 100%: " & percentage & "%")
''		ShowRetryScreen(percentage) ' Sua sub que usa o CSBuilder anterior
'		openprofile
'	End If
'	
''	
'''	openprofile 
''	If percentagem>=100 Then
''		openprofile
''	Else
''		B4XPages.GetPage("vitoryscreen").As(ShowVictoryScreen).category=currentCategory
''		B4XPages.ShowPage("vitoryscreen")
''		Starter.ResetPoints(currentCategory)
''		Starter.InsertCertificate(currentCategory&".png",currentCategory)
''	End If
'End Sub


'Sub openvitoryscreen
'	Dim vPage As ShowVictoryScreen = B4XPages.GetPage("vitoryscreen")
'	vPage.category = currentCategory
'    
'	' 2. Save/Insert the certificate only for perfect score
'	Starter.InsertCertificate(currentCategory & ".png", currentCategory)
'    
'	' 3. Show victory celebration
'	B4XPages.ShowPage("vitoryscreen")
'End Sub

'
'Sub openprofile
'	Dim pnl As B4XView = xui.CreatePanel("")
''	pnl.SetLayoutAnimated(0, 0, 0,100%x,100%y)
'	pnl.SetLayoutAnimated(100, 0, 0,100%x,100%y-Panel2.Height)
'	pnl.LoadLayout("loser") 
'	Dim jogosFeitos As Int = Starter.GetTotalPoints(currentCategory)
'	Label2content.Text=GetDynamicRetryMessage(jogosFeitos)
'	pnl.As(Panel).Elevation=90dip
'	openPopup(pnl)
'End Sub

  
Sub popupWinnder
	Dim pnl As B4XView = xui.CreatePanel("")
	pnl.SetLayoutAnimated(100, 0, 0,100%x,100%y-Panel2.Height)
	pnl.LoadLayout("winner")
	ImageView1help.Visible=False
	Dim x As String=Utils.GetTextoCategoria(currentCategory)
	Label1msg.Text = Utils.parabens(x)
	popup.BackgroundColor=Colors.Transparent
	popup.OverlayColor=Colors.Transparent
	openPopup(pnl)    
	popup.Base.Top=Panel2.Height
	Log("FillGrid")
	Dim GridPage As AC_LetterGrid = B4XPages.GetPage("grelhaLetras")
	GridPage.openGame 
	Dim achome As AC_Home = B4XPages.GetPage("home")
	achome.adjust
	Starter.loc.LocalizeLayout(Root)'("Hello {1}!", Array(edtName.Text))
End Sub
  
  
  Sub popuploser
'Log(popup.Base)
	Dim pnl As B4XView = xui.CreatePanel("") 
	pnl.SetLayoutAnimated(5, 0,0,100%x,100%y)
	pnl.LoadLayout("fail") 
	popup.BackgroundColor=Colors.Transparent
	popup.OverlayColor=Colors.Transparent 
	openPopup(pnl)
End Sub
 
Public Sub GetDynamicRetryMessage(Score As Int) As CSBuilder
	Dim cs As CSBuilder
	Dim RedColor As Int = 0xFFE53935
	Dim BlueColor As Int = 0xFF1E88E5
	Dim SuccessColor As Int = 0xFF4CAF50
    
	cs.Initialize.Alignment("ALIGN_CENTER")
    
	' Logic based on score performance
	If Score = 0 Then
		cs.Size(22).Color(RedColor).Bold.Append("Vamos estudar de novo?").PopAll.Append(CRLF)
		cs.Size(16).Append("Não se preocupe, na próxima você vai conseguir marcar pontos!").PopAll
	Else If Score > 0 And Score <= 5 Then
		cs.Size(22).Color(0xFFFF9800).Bold.Append("Estava quase! 😮").PopAll.Append(CRLF)
		cs.Size(16).Append("Você fez ").Bold.Append(Score).Pop.Append(" pontos. Falta pouquinho para melhorar!").PopAll
	End If
    
	' Instructional Footer
	cs.Append(CRLF).Append(CRLF)
	cs.Size(14).Color(BlueColor).Append("Clique no botão abaixo para tentar de novo").PopAll
    
	Return cs
	
End Sub	



Sub openPopup(pnl As B4XView)
	isponed=True
	popup.ShowCustom(pnl, "", "", "")
	ApplyTheme
End Sub

Sub closepopup
	isponed=False
	popup.Close(xui.DialogResponse_Negative) 
	ApplyTheme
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
 

Private Sub ImageView1help_Click
	ShowHelpHint
End Sub

'Private Sub Label2try_Click
'	Starter.ResetPoints(currentCategory)
'	SetupGame(currentCategory, gameMode,"")
'	openGame 
'End Sub


'Private Sub ASDraw1_Touch (Action As Int, XY As Map)
'	If Label3error.Visible Then Return
'End Sub

Private Sub imgClosePopup_Click
	Panel1certPanel.Visible=false
End Sub