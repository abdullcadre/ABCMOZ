B4A=true
Group=Default Group
ModulesStructureVersion=1
Type=Class
Version=9.85
@EndOfDesignText@
#Region Shared Files
#CustomBuildAction: folders ready, %WINDIR%\System32\Robocopy.exe,"..\..\Shared Files" "..\Files"
'Ctrl + click to sync files: ide://run?file=%WINDIR%\System32\Robocopy.exe&args=..\..\Shared+Files&args=..\Files&FilesSync=True
#End Region

'Ctrl + click to export as zip: ide://run?File=%B4X%\Zipper.jar&Args=%PROJECT_NAME%.zip

Sub Class_Globals
	Private Root As B4XView
	Private xui As XUI
	' Page Instances
	Private HomeContainer As AC_Home
	Private LetterGrid As AC_LetterGrid
	Private vitoryscreen As ShowVictoryScreen 
	Private GameEngine_c As GameEngine
	Private Panel2 As B4XView 
	Private ImageView1 As ImageView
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
	Utils.PlayFeedback(Me,"splash.mp3")   
	popup.Initialize(Root)
	popup.BackgroundColor=Colors.Transparent
	popup.OverlayColor=Colors.Transparent
	popup.BorderWidth=0
End Sub
Private Sub InitializeNavigationPages
	' Initialize Page Objects
	HomeContainer.Initialize
	GameEngine_c.Initialize
	LetterGrid.Initialize 
	vitoryscreen.Initialize 
	B4XPages.AddPageAndCreate("GameEngine", GameEngine_c)
	B4XPages.AddPage("home", HomeContainer)
	B4XPages.AddPageAndCreate("grelhaLetras", LetterGrid) 
	B4XPages.AddPage("vitoryscreen", vitoryscreen) 
End Sub
 

' Event triggered when the splash sound finishes
Private Sub MP_Complete 
	If Starter.checkNamekid Then
		B4XPages.ShowPageAndRemovePreviousPages("home")
	Else
		Dim pnl As B4XView = xui.CreatePanel("")
		' 2. Definir o tamanho que ele terá dentro do diálogo
		pnl.SetLayoutAnimated(0, 0, 0,100%x,100%y)
		pnl.LoadLayout("addkid")
		ImageView1logo.visible=True
		ImageView3menino.Width=Panel5menino.Width
		ImageView3menino.Height=Panel5menino.Height
		ImageView2menina.Width=Panel4menina.Width
		ImageView2menina.Height=Panel4menina.Height
		Utils.AdjustImageView(ImageView2menina,ImageView2menina.GetBitmap)
		Utils.AdjustImageView(ImageView3menino,ImageView3menino.GetBitmap)
		effectinpanel(Null)
		EditText1name.Color=Colors.Transparent
		EditText1name.InputType = Bit.Or(1, 8192)
		Dim rs As ResumableSub = popup.ShowCustom(pnl, "acept", "negative", "cancel")
		Wait For (rs) Complete (res As Int)
	End If
'	Dim currentCategory As String="PROVINCE"
'	B4XPages.GetPage("vitoryscreen").As(ShowVictoryScreen).category=currentCategory
'	B4XPages.ShowPageAndRemovePreviousPages("vitoryscreen")
'	Starter.ResetPoints(currentCategory)
'	Starter.InsertCertificate(currentCategory&".png",currentCategory)
End Sub 



Private Sub B4XPage_Appear
	ApplySystemUITheme
End Sub

Private Sub ApplySystemUITheme
	Utils.SetStatusNavBarColor(0xff2281FC, 0xff012E1E)
	Utils.SetSystemBarsMode("dark")
	Utils.SetSystemBarsMode("navdark")
End Sub

Sub effectinpanel(actual As B4XView)
	Panel5menino.SetColorAndBorder(Colors.Transparent,0dip,Colors.Red,5dip)
	Panel4menina.SetColorAndBorder(Colors.Transparent,0dip,Colors.Red,5dip)
	gender=""
	If actual.IsInitialized  Then actual.SetColorAndBorder(Colors.Transparent,2dip,0xFF237843,5dip)
End Sub


Private Sub Button1savekid_Click
'	Utils.PlayFeedback(Me,"click.wav")
	Utils.PlayFeedback(Me,"click.wav")
	If EditText1name.Text.Trim = "" Then 
		ToastMessageShow("Por favor, escreva o seu nome.", True)
'		EditText1name.RequestFocus
'		EditText1name.Color = 0xFFFFCCCC ' vermelho claro
		Utils.PiscarView(Panel2name)
		Return
	End If
	Log(gender)
	If gender = "" Then
		Utils.PiscarView(Panel3gender)
		ToastMessageShow("Por favor, selecione o género.",True)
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