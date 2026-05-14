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
	Private GameEngine_c As GameEngine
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
	popup.BackgroundColor=Colors.White
	popup.OverlayColor=Colors.White
	popup.BorderWidth=0
End Sub
Private Sub InitializeNavigationPages
	' Initialize Page Objects
	HomeContainer.Initialize
	GameEngine_c.Initialize
	LetterGrid.Initialize  
	B4XPages.AddPageAndCreate("GameEngine", GameEngine_c)
	B4XPages.AddPage("home", HomeContainer)
	B4XPages.AddPageAndCreate("grelhaLetras", LetterGrid) 
End Sub 



' Event triggered when the splash sound finishes
Private Sub MP_Complete 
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
		Dim fileName As String = "f" & Starter.kvs.Get("lang") & ".png"
		Log(fileName)
		If File.Exists(File.DirAssets, fileName) Then
			Dim b As Bitmap = xui.LoadBitmap(File.DirAssets, fileName)
			If ImageView4lang.IsInitialized Then	Utils.AdjustImageView(ImageView4lang, b)
		End If 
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
	Utils.SetStatusNavBarColor(0xff2281FC, 0xff012E1E)
	Utils.SetSystemBarsMode("dark")
	Utils.SetSystemBarsMode("navdark")
	If isponed Then
	Utils.SetStatusNavBarColor(0xFFF9F9F9, 0xFFF9F9F9)
	Utils.SetSystemBarsMode("navdark")
	Utils.SetSystemBarsMode("light")
	End If
End Sub

Private Sub ApplyTheme
	Sleep(12)
'	Log(isponed)
	If isponed Then
		Utils.SetStatusNavBarColor(0xFFF9F9F9, 0xFFF9F9F9)
		Utils.SetSystemBarsMode("navdark")
		Utils.SetSystemBarsMode("light") 
	Else
		Utils.SetStatusNavBarColor(0xffB1D3C2, Colors.White)
		Utils.SetSystemBarsMode("navdark")
		Utils.SetSystemBarsMode("light") 
	End If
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
 
'Private Sub lang_Click
'	Dim currentLang As String = Label2lang.Text
'    
'	If currentLang = "PT" Then
'		Label2lang.Text = "EN"
'	Else If currentLang = "EN" Then
'		Label2lang.Text = "FR"
'	Else If currentLang = "FR" Then
'		Label2lang.Text = "CH"
'	Else
'		Label2lang.Text = "PT"
'	End If
'	Log(Label2lang.Text.ToLowerCase)
'	Starter.kvs.put("lang",Label2lang.Text.ToLowerCase)
'	UpdateNameLabel
'End Sub



Private Sub ImageView4lang_Click
	' 1. Busca o idioma atual (ex: "pt", "ch", "fr", "en")
	Dim currentLang As String = Starter.kvs.GetDefault("lang", "pt")
	Dim nextLang As String
    
	' 2. Lógica de Toggle entre os IDs de idioma
	Select currentLang
		Case "pt"
			nextLang = "ch"
		Case "ch"
			nextLang = "fr"
		Case "fr"
			nextLang = "en"
		Case "en"
			nextLang = "pt"
		Case Else
			nextLang = "pt"
	End Select
    
	' 3. Atualiza o KVS com o novo ID (sem o "f")
	Starter.kvs.Put("lang", nextLang)
    
	' 4. Carrega a imagem usando o prefixo "f" + ID
	' Exemplo: se nextLang for "ch", carrega "fch.png"
	Dim fileName As String = "f" & nextLang & ".png"
	Log(fileName)
	'    Try
	'If File.ex
	If File.Exists(File.DirAssets, fileName) Then
		Dim b As Bitmap = xui.LoadBitmap(File.DirAssets, fileName)
		Utils.AdjustImageView(ImageView4lang, b)
	Else
		Dim b As Bitmap = xui.LoadBitmap(File.DirAssets, "ffr.png")
		Utils.AdjustImageView(ImageView4lang, b)
		'    Catch
	End If
      
	'        Log("Erro ao carregar imagem: " & fileName)
	'    End Try
    
	Log("Idioma alterado para: " & nextLang & " (Imagem: " & fileName & ")")
    
	' 5. Aqui você chama a rotina para atualizar os textos/listas
	' RefreshData
	UpdateNameLabel
	
End Sub
