B4A=true
Group=Default Group
ModulesStructureVersion=1
Type=Class
Version=13.4
@EndOfDesignText@
' ==========================================================
' autor: @Abdullcadre (https://www.b4x.com/android/forum/members/abdull-cadre.115614/)
' Date: 28/03/2026
' Version: 1.1.0
' Description: Home screen controller that manages game selection 
'              using a grid-based CustomListView.
' ==========================================================

Sub Class_Globals
	Private Root As B4XView 'ignore
	Private xui As XUI 'ignore
	Dim popup As B4XDialog
	' UI Components
	Private clvGames As CustomListView
	Dim gender As String=""
	' Layout Views (Card1.bal)
	' Note: These must match the names in your "card1" layout
	Private ImageView1, ImageView2, ImageView3 As B4XView
    
	' Media
'	Private ClickSound As MediaPlayer
    
	' Constants
	Private Const ITEMS_PER_ROW As Int = 3
	Private Const TOTAL_GAMES As Int = 9 
'	Private pnlBlur As B4XView
'	Private AC_ImageProcessor1 As AC_ImageProcessor
'	Private Activity As Activity
	Private Button1 As B4XView
	Private EditText1name As EditText
	Private ImageView2menina As B4XView
	Private ImageView3menino As B4XView
	Private Label1 As B4XView
	Private Label2 As B4XView
	Private Panel2 As B4XView
	Private Panel2name As B4XView
	Private Panel3 As B4XView
	Private Panel3gender As B4XView
	Private Panel4 As B4XView
	Private Panel4menina As B4XView
	Private Panel5menino As B4XView
	Private Button1savekid As Button
	Private B4XSwitch1music As B4XSwitch
	Private B4XSwitch2fx As B4XSwitch
	Private B4XSwitch3help As B4XSwitch
	Private SeekBar1volume As SeekBar
	Private ImageView1closepopup As ImageView
	
	Private CustomListView1cers As CustomListView
	Private ImageView1cardCert As ImageView
	
	Public Provider As FileProvider
	
	Private ImageView3Configs As ImageView
	Private ImageView2profile As ImageView
	Private ImageView4certi As ImageView 
	Dim sound As Boolean=False
End Sub

Public Sub Initialize As Object
	Return Me
End Sub

Private Sub B4XPage_Created (Root1 As B4XView)
	Root = Root1
	Root.LoadLayout("home") 
	adjust
'	InitializeAudio
	FillGameList
	popup.Initialize(Root)
	popup.BackgroundColor=Colors.Transparent
	popup.OverlayColor=Colors.Transparent
	popup.BorderWidth=0 
	Provider.Initialize
End Sub

Private Sub B4XPage_Appear
	ApplyTheme
End Sub

Sub adjust
	Dim Bitmap1 As Bitmap
	Bitmap1.Initialize(File.DirAssets, "perfil.png")
	Utils.AdjustImageView(ImageView2profile,Bitmap1)
	
	Dim Bitmap1 As Bitmap
	Bitmap1.Initialize(File.DirAssets, "cert.png")
	Utils.AdjustImageView(ImageView4certi,Bitmap1)
	
	Dim Bitmap1 As Bitmap
	Bitmap1.Initialize(File.DirAssets, "config.png")
	Utils.AdjustImageView(ImageView3Configs,Bitmap1)
End Sub

' ==========================================================
' Initialization & Setup
' ==========================================================
Private Sub ApplyTheme
	Utils.SetStatusNavBarColor(0xff4AB5FD, 0xff237843)
	Utils.SetSystemBarsMode("light")
	Utils.SetSystemBarsMode("lightnav")
End Sub

' ==========================================================
' Logic & Content
' ==========================================================

Private Sub FillGameList
	clvGames.Clear
    
	For i = 1 To TOTAL_GAMES Step ITEMS_PER_ROW
		Dim RowData As Map
		RowData.Initialize
        
		' Build a map for the current row (up to 3 items)
		For j = 0 To ITEMS_PER_ROW - 1
			Dim GameIndex As Int = i + j 
			If GameIndex <= TOTAL_GAMES Then
				Dim ItemData As Map = CreateItemMap("card" & GameIndex & ".png","Jogo " & GameIndex, "6 jogos", 0xffF4E9F2) 
				RowData.Put("item" & j, ItemData)
			End If
		Next
        
		clvGames.Add(CreateRowPanel(RowData), "")
	Next
End Sub 

Private Sub CreateItemMap(Image As String, Title As String, Subtitle As String, Color As Int) As Map
	Return CreateMap("img": Image, "title": Title, "sub": Subtitle, "color": Color)
End Sub

Private Sub CreateRowPanel(DataMap As Map) As B4XView
	Dim pBase As B4XView = xui.CreatePanel("")
	Dim RowHeight As Int = 125dip
    
	pBase.SetLayoutAnimated(0, 0, 0, clvGames.AsView.Width, RowHeight)
	pBase.LoadLayout("card1")
    
	' Reference views in an array for iterative access
	Dim GameIcons() As B4XView = Array As B4XView(ImageView1, ImageView2, ImageView3)

	For i = 0 To ITEMS_PER_ROW - 1
		Dim Key As String = "item" & i
		Dim CurrentIcon As B4XView = GameIcons(i)
        
		If DataMap.ContainsKey(Key) Then
			Dim ItemInfo As Map = DataMap.Get(Key)
			Dim BmpName As String = ItemInfo.Get("img")
            
			CurrentIcon.Visible = True
			CurrentIcon.Tag = ItemInfo.Get("title")
            
			If File.Exists(File.DirAssets, BmpName) Then
				CurrentIcon.SetBitmap(xui.LoadBitmapResize(File.DirAssets, BmpName, _
                    CurrentIcon.Width, CurrentIcon.Height, True))
			End If
		Else
			' Hide unused slots in the last row
			CurrentIcon.Visible = False
		End If
	Next
    
	Return pBase
End Sub
 
' ==========================================================
' Events & Navigation
' ==========================================================
 
Private Sub HandleGameSelection(GameTitle As String)
	' Referências das páginas
	Dim GridPage As AC_LetterGrid = B4XPages.GetPage("grelhaLetras")
	Dim Engine As GameEngine = B4XPages.GetPage("GameEngine") ' Usando a sua nova Engine
    
	Log("Selected Game: " & GameTitle)
    
	Select GameTitle
		Case "Jogo 1" ' 1. Abre grelha (Números 1-20)
			GridPage.CurrentCategory = "ALPHABET"
			GridPage.FillGrid
			B4XPages.ShowPage("grelhaLetras")

		Case "Jogo 2" ' 2. Abre grelha (Alfabeto A-Z)
			GridPage.CurrentCategory = "NUMBERS"
			GridPage.FillGrid
			B4XPages.ShowPage("grelhaLetras")

		Case "Jogo 3" ' 3. Frutas (Usando a Engine Universal)
			Engine.SetupGame("FRUITS", "CHOICE","") ' Ou "CHOICE", como preferir
			Engine.openGame
			B4XPages.ShowPage("GameEngine")

		Case "Jogo 4" ' 4. Formas (Shapes)
			Engine.SetupGame("SHAPES", "CHOICE","")
			Engine.openGame
			B4XPages.ShowPage("GameEngine")

		Case "Jogo 5" ' 5. Animais
			Engine.SetupGame("ANIMALS", "SPELLING","")
			Engine.openGame
			B4XPages.ShowPage("GameEngine")
            
		Case "Jogo 8" ' Símbolos Nacionais
			Engine.SetupGame("NATIONAL_CULTURE", "CHOICE","")
			Engine.openGame
			B4XPages.ShowPage("GameEngine")
			
		Case "Jogo 7" ' Símbolos Nacionais
			Engine.SetupGame("NATIONAL_CULTURE", "CHOICE","")
			Engine.openGame
			B4XPages.ShowPage("GameEngine")
			
		Case "Jogo 6" ' Símbolos Nacionais
			Engine.SetupGame("PROVINCE", "MAP","")
			Engine.openGame
			B4XPages.ShowPage("GameEngine")
			
		Case "Jogo 9"  
			Dim pnl As B4XView = xui.CreatePanel("")
			' 2. Definir o tamanho que ele terá dentro do diálogo
			pnl.SetLayoutAnimated(0, 0, 0,100%x,100%y)
			pnl.LoadLayout("popup")
			Dim rs As ResumableSub = popup.ShowCustom(pnl, "acept", "negative", "cancel")
'			Dim dialogbutton_ok As B4XView = popup.GetButton(xui.DialogResponse_Positive)
'			dialogbutton_ok.SetLayoutAnimated(0, 0, 0, 100, dialogbutton_ok.HeiGHT)
			Wait For (rs) Complete (res As Int) 
		Case Else
			Log("Nenhuma ação definida para: " & GameTitle)
	End Select
End Sub
 

' UI Event Handlers
Private Sub game_Click
	Dim View As B4XView = Sender
	Utils.PlayFeedback(Me,"click.wav")
	HandleGameSelection(View.Tag)
End Sub

Private Sub bottommenu_Click 
	Utils.PlayFeedback(Me,"click.wav")
	Dim View As B4XView = Sender
	Log(View.Tag)
	If View.Tag="perfil" Then  
		openprofile 
	End If
	If View.Tag="Configuracoes" Then
		sound=False  
		Wait For (opensettings) Complete (res As Boolean) 
		sound=True 
	End If 
	
	If View.Tag="certs" Then
		If Starter.GetTotalCertificados=0 Then
			MsgboxAsync("Você ainda não possui nenhum certificado.","")
			Else
			openCerts
		End If 
	End If
	
End Sub


Sub openCerts
	Dim pnl As B4XView = xui.CreatePanel("")
	' 2. Definir o tamanho que ele terá dentro do diálogo
	pnl.SetLayoutAnimated(0, 0, 0,100%x,100%y)
	pnl.LoadLayout("listcerts")
	ShowMyCertificates
	Dim rs As ResumableSub = popup.ShowCustom(pnl, "acept", "negative", "cancel")
'			Dim dialogbutton_ok As B4XView = popup.GetButton(xui.DialogResponse_Positive)
'			dialogbutton_ok.SetLayoutAnimated(0, 0, 0, 100, dialogbutton_ok.HeiGHT)
	Wait For (rs) Complete (res As Int)
End Sub


Sub ShowMyCertificates
	Dim certs As List = Starter.ListCertificates 
	For Each cert As AC_CertificateItem In certs
		CustomListView1cers.Add(CreateRowCert(cert.FileName),"") 
	Next
End Sub



Private Sub CreateRowCert(FileName As String) As B4XView
	Dim pBase As B4XView = xui.CreatePanel("")
	Dim RowHeight As Int = 250dip
	pBase.SetLayoutAnimated(0, 0, 0, CustomListView1cers.AsView.Width, RowHeight)
	pBase.LoadLayout("cardCert")
	ImageView1cardCert.Tag=FileName
'   	ImageView1cardCert.
	Dim bmp As B4XBitmap = xui.LoadBitmap(File.DirInternal, FileName)
	Utils.AdjustImageView(ImageView1cardCert,bmp)
    
	Return pBase
End Sub


Sub opensettings As ResumableSub
	Dim pnl As B4XView = xui.CreatePanel("") 
	pnl.SetLayoutAnimated(0, 0, 0,100%x,100%y)
	pnl.LoadLayout("settings")
	B4XSwitch2fx.Value=Starter.kvs.Get("fx")
	B4XSwitch3help.Value=Starter.kvs.Get("help")
	B4XSwitch1music.Value=Starter.kvs.Get("music") 
	SeekBar1volume.Value=Starter.kvs.Get("volume") 
	popup.ShowCustom(pnl, "acept", "negative", "cancel") 
	Return True
End Sub

Sub openprofile
	
	Utils.SetStatusNavBarColor(0xff2281FC, 0xff012E1E)
	Utils.SetSystemBarsMode("dark")
	Utils.SetSystemBarsMode("navdark")
	Dim pnl As B4XView = xui.CreatePanel("")
	' 2. Definir o tamanho que ele terá dentro do diálogo
	pnl.SetLayoutAnimated(0, 0, 0,100%x,100%y)
	pnl.LoadLayout("addkid")  
	ImageView1closepopup.Visible=True
	ImageView3menino.Width=Panel5menino.Width
	ImageView3menino.Height=Panel5menino.Height
	ImageView2menina.Width=Panel4menina.Width
	ImageView2menina.Height=Panel4menina.Height
	Utils.AdjustImageView(ImageView2menina,ImageView2menina.GetBitmap)
	Utils.AdjustImageView(ImageView3menino,ImageView3menino.GetBitmap)
	effectinpanel(Null)
	EditText1name.Color=Colors.Transparent
	EditText1name.InputType = Bit.Or(1, 8192)
	EditText1name.Text = Starter.kvs.Get("name")
	Button1savekid.Text="Salvar"
	
	If  Starter.kvs.Get("gender") ="menino" Then 
		effectinpanel(Panel5menino) 
	End If
	If  Starter.kvs.Get("gender") ="menina" Then 
		effectinpanel(Panel4menina)
	End If
	Log(Starter.kvs.Get("gender"))
	gender=Starter.kvs.Get("gender")
	Dim rs As ResumableSub = popup.ShowCustom(pnl, "acept", "negative", "cancel") 
	Wait For (rs) Complete (res As Int)
	ApplyTheme
End Sub
  

Sub effectinpanel(actual As B4XView)
	Panel5menino.SetColorAndBorder(Colors.Transparent,0dip,Colors.Red,5dip)
	Panel4menina.SetColorAndBorder(Colors.Transparent,0dip,Colors.Red,5dip)
	gender=""
	If actual.IsInitialized  Then actual.SetColorAndBorder(Colors.Transparent,2dip,0xFF237843,5dip)
End Sub


Private Sub Button1savekid_Click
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
	popup.Close(xui.DialogResponse_Negative)
End Sub
Private Sub genderPnl_Click
	Utils.PlayFeedback(Me,"click.wav")
	Dim p As Phone
	p.HideKeyboard(Root)
	Dim b As B4XView = Sender 
	effectinpanel(b) 
	gender=b.tag
End Sub
 

Private Sub ImageView1closepopup_Click
	popup.Close(xui.DialogResponse_Positive)
	Utils.PlayFeedback(Me,"click.wav")
End Sub
 
'Return True to close, False to cancel
Private Sub B4XPage_CloseRequest As ResumableSub
	'Check if the popup is currently visible
	If popup.Visible Then
		popup.Close(xui.DialogResponse_Negative)'= False
		Return False 'Cancel page close, only close the popup
	End If
    
	' Mostrar mensagem de confirmação
	Dim messageResult As Object = xui.Msgbox2Async("Queres mesmo sair do jogo?", "Sair", "Sim", "", "Não", Null)
	Wait For (messageResult) Msgbox_Result (Result As Int)
    
	If Result = xui.DialogResponse_Positive Then
		Return True
	End If
    
	Return False
End Sub
 
 

Private Sub B4XSwitch1music_ValueChanged (Value As Boolean)
	Log(sound)
	If sound Then
		Utils.PlayFeedback(Me,"click.wav")
	End If

	Starter.kvs.Put("music",Value)
End Sub

 
Private Sub B4XSwitch3help_ValueChanged (Value As Boolean)
	Log(sound)
	
	If sound Then
		Utils.PlayFeedback(Me,"click.wav")
	End If
'	Utils.PlayFeedback(Me,"click.wav")
	Starter.kvs.Put("help",Value) 
End Sub

Private Sub B4XSwitch2fx_ValueChanged (Value As Boolean)
	Log(sound)
	
	If sound Then
		Utils.PlayFeedback(Me,"click.wav")
	End If
	Starter.kvs.Put("fx",Value) 
End Sub

Private Sub SeekBar1volume_ValueChanged (Value As Int, UserChanged As Boolean)
	If sound Then
		Utils.PlayFeedback(Me,"click.wav")
	End If
	If UserChanged Then	Starter.kvs.Put("volume",Value) 
End Sub

Private Sub cert_Click
	Dim View As B4XView = Sender
	Log(View.Tag)  
	Dim FileName As String = View.Tag
	File.Copy(File.DirInternal, FileName, Provider.SharedFolder, FileName)
	Dim in As Intent
	in.Initialize(in.ACTION_VIEW, "")
	Provider.SetFileUriAsIntentData(in, FileName)
	'Type must be set after calling SetFileUriAsIntentData
	in.SetType("image/*")
	StartActivity(in)
End Sub