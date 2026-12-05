B4A=true
Group=Default Group
ModulesStructureVersion=1
Type=Class
Version=9.85
@EndOfDesignText@
#Region Shared Files
'#CustomBuildAction: folders ready, %WINDIR%\System32\Robocopy.exe,"..\..\Shared Files" "..\Files"
'Ctrl + click to sync files: ide://run?file=%WINDIR%\System32\Robocopy.exe&args=..\..\Shared+Files&args=..\Files&FilesSync=True
#End Region

'Ctrl + click to export as zip: ide://run?File=%B4X%\Zipper.jar&Args=%PROJECT_NAME%.zip


Sub Class_Globals
	Private Root As B4XView
	Private xui As XUI
	' Page Instances
	Private HomeContainer As AC_Home
	Private LetterGrid As AC_LetterGrid 
	Private GameEngine_c As GameEngine
	Private ColorGamePage As ColorGame
	Private CountingGamePage As CountingGame
	Private MemoryGamePage As MemoryGame
	Private Panel2 As Panel 
	Dim gender As String=""
	Dim popup As B4XDialog
	Private EditText1name As EditText 
	Private Panel4menina As B4XView
	Private Panel5menino As B4XView
	Private Panel2name As B4XView
	Private Panel3gender As B4XView
	Private ImageView2menina As B4XView
	Private ImageView3menino As B4XView
	Private ImageView1logo As ImageView
	Private Label3 As Label
	Private Label2 As Label
	Private ImageView2 As ImageView
	Private ImageView1help As ImageView
	Private ImageView1back As ImageView
	Private Label1title As Label
	Dim isponed As Boolean
	Private Label2info As Label
	
'	Private Label2lang As Label
	Private ImageView4lang As ImageView
	' Splash
	Private mpSplash As MediaPlayer
	Private splashDone As Boolean
	Private Const SPLASH_MAX_MS As Int = 6000 ' seguranca: avanca mesmo que o som falhe
End Sub

Public Sub Initialize
	' Standard B4XPages Manager configuration
	B4XPages.GetManager.LogEvents = True
	B4XPages.GetManager.TransitionAnimationDuration = 0
End Sub

' This event will be called once, before the page becomes visible.
Private Sub B4XPage_Created (Root1 As B4XView)
	Root = Root1
	Root.LoadLayout("MainPage")  
	InitializeNavigationPages 
	popup.Initialize(Root)
	popup.BackgroundColor=Colors.White
	popup.OverlayColor=Colors.White
	popup.BorderWidth=0
	StartSplash
End Sub

' Toca o som de abertura e avanca quando termina (ou ao fim de SPLASH_MAX_MS).
Private Sub StartSplash
	Try
		mpSplash.Initialize2("MP")
		mpSplash.Load(File.DirAssets, "splash.mp3")
		Dim vol As Float = 0
		If Starter.kvs.GetDefault("music", True) = True Then vol = Starter.kvs.GetDefault("volume", 100) / 100
		mpSplash.SetVolume(vol, vol)
		mpSplash.Play
	Catch
		Log("Splash: " & LastException)
		MP_Complete
		Return
	End Try
	Sleep(SPLASH_MAX_MS)
	MP_Complete
End Sub

Private Sub InitializeNavigationPages
	' Initialize Page Objects
	HomeContainer.Initialize
	GameEngine_c.Initialize
	LetterGrid.Initialize  
	B4XPages.AddPageAndCreate("GameEngine", GameEngine_c)
	B4XPages.AddPage("home", HomeContainer)
	B4XPages.AddPageAndCreate("grelhaLetras", LetterGrid) 
	' Code-built games: page id = "<category>_game" (see AC_Home.OpenCodeBuiltGame)
	ColorGamePage.Initialize
	CountingGamePage.Initialize
	MemoryGamePage.Initialize
	B4XPages.AddPageAndCreate("colors_game", ColorGamePage)
	B4XPages.AddPageAndCreate("counting_game", CountingGamePage)
	B4XPages.AddPageAndCreate("memory_game", MemoryGamePage)
End Sub 



' Event triggered when the splash sound finishes
Private Sub MP_Complete 
	If splashDone Then Return ' pode ser chamado pelo fim do som e pelo temporizador
	splashDone = True
	Try
		mpSplash.Release
	Catch
		Log(LastException) 'ignore
	End Try
	If Starter.checkNamekid Then
		B4XPages.ShowPageAndRemovePreviousPages("home")
	Else
		isponed=True
		ApplyTheme
		popup.BorderColor=0xFFF9F9F9
		popup.BackgroundColor=0xFFF9F9F9
		popup.OverlayColor=0xFFF9F9F9
		Dim pnl As B4XView = xui.CreatePanel("")
		pnl.SetLayoutAnimated(0, 0, 0,100%x,100%y)
		pnl.LoadLayout("perfil")
		Dim b As Bitmap = xui.LoadBitmap(File.DirAssets, Starter.GetLanguageFlag)
		If ImageView4lang.IsInitialized Then Utils.AdjustImageView(ImageView4lang, b)
		Utils.AdjustImageView(ImageView2menina,ImageView2menina.GetBitmap)
		Utils.AdjustImageView(ImageView3menino,ImageView3menino.GetBitmap)
		effectinpanel(Null)
		EditText1name.Color=Colors.Transparent 
		EditText1name.InputType = Bit.Or(Bit.Or(1, 4096), 524288)
		popup.ShowCustom(pnl, "", "", "") 
		UpdateNameLabel 
	End If 
End Sub


Sub UpdateNameLabel 
Starter.loc.LocalizeLayout(Root)'("Hello {1}!", Array(edtName.Text))
End Sub


Private Sub B4XPage_Appear
	ApplySystemUITheme
End Sub

Private Sub ApplySystemUITheme
	If isponed Then
		Utils.ApplySystemBarsAuto(0xFFF9F9F9, 0xFFF9F9F9) ' popup de perfil (fundo claro)
	Else
		Utils.ApplySystemBarsAuto(0xff2281FC, 0xff012E1E) ' splash (fundo escuro -> icones claros)
	End If
End Sub

Private Sub ApplyTheme
	Sleep(12)
	ApplySystemUITheme
End Sub


Sub effectinpanel(actual As B4XView)
	Panel5menino.SetColorAndBorder(Colors.Transparent,1.0dip,0xFF237843,5dip)
	Panel4menina.SetColorAndBorder(Colors.Transparent,1.0dip,0xFF237843,5dip)
	gender=""
	If actual.IsInitialized  Then actual.SetColorAndBorder(Colors.Transparent,3dip,0xFF237843,8dip)
End Sub

Private Sub saveinfo
	Utils.PlayFeedback(Me,"click.wav")
	If EditText1name.Text.Trim = "" Then 
		ToastMessageShow(Starter.loc.Localize("write_name"), True)
		Utils.PiscarView(Panel2name)
		Return
	End If
	Log(gender)
	If gender = "" Then
		Utils.PiscarView(Panel3gender)
		ToastMessageShow(Starter.loc.Localize("select_gender"), True)
		Return
	End If
	Starter.savenameKid(EditText1name.Text.Trim, gender)
	B4XPages.ShowPageAndRemovePreviousPages("home")
End Sub
Private Sub genderPnl_Click
	Utils.PlayFeedback(Me,"click.wav")
	Dim p As Phone
	p.HideKeyboard(Root)
	Dim b As B4XView = Sender
	Log(b.tag)
	effectinpanel(b) 
	gender=b.tag
End Sub

Private Sub Panel2_Click
	Utils.ApplyHalo(Panel2,Colors.Red)
End Sub

Private Sub Label2_Click
	Utils.ApplyHalo(Label2,Colors.Red)
	
End Sub

Private Sub Label3_Click
	Utils.ApplyHalo(Label3,Colors.Red)
End Sub

Private Sub ImageView2_Click
	Utils.ApplyHalo(ImageView2,Colors.Red)
End Sub 

Private Sub B4XPage_CloseRequest As ResumableSub 
	Dim messageResult As Object = xui.Msgbox2Async(Starter.loc.Localize("exit_confirm"),Starter.loc.Localize("exit_title"), Starter.loc.Localize("yes"), "", Starter.loc.Localize("no"), Null)
	Wait For (messageResult) Msgbox_Result (Result As Int)
	If Result = xui.DialogResponse_Positive Then
		Return True
	End If
	Return False
End Sub

Private Sub btnAction_Click
	Dim b As B4XView = Sender
	Log(b.tag)
	If b.Tag="continue" Then
		saveinfo
	End If
	If b.Tag="skip" Then
		Starter.savenameKid("", "menina")
		B4XPages.ShowPageAndRemovePreviousPages("home")
	End If
End Sub
 
Private Sub ImageView4lang_Click
	Utils.PlayFeedback(Me, "click.wav")
	Dim nextLang As String = Starter.NextLanguage ' pt -> en -> fr -> ch
	Dim b As Bitmap = xui.LoadBitmap(File.DirAssets, Starter.GetLanguageFlag)
	Utils.AdjustImageView(ImageView4lang, b)
	Log("Idioma alterado para: " & nextLang)
	UpdateNameLabel
End Sub
