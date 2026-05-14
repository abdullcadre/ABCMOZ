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
	Private ImageView1, ImageView2, ImageView3 As B4XView
	Private Const ITEMS_PER_ROW As Int = 3
	Private Const TOTAL_GAMES As Int = 8 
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
'	Private ImageView1closepopup As ImageView
	Private CustomListView1cers As CustomListView
	Private ImageView1cardCert As ImageView
	Public Provider As FileProvider
	Dim sound As Boolean=False
	Private Panel1menuB As Panel
	Private Panel1line1 As Panel
	Private Panel3line2 As Panel
	Private Panel2line3 As Panel
	Private Label1line1 As Label
	Private Label3line2 As Label
	Private Label2line3 As Label
	Private Label2welcome As Label
	Private Label2linesub2 As Label
	Private Label1linesub1 As Label
	Private Label3linesub3 As Label
	Dim T As TransitionPage

	Private Panel5 As Panel
	Private Panel2h As Panel
	Private Panel3h As Panel
	Private Panel4h As Panel
	Private Panel5h As Panel
'	Private Label1score As B4XView
	Private CustomListView1conquistas As CustomListView
	Private Label1desc As Label
	Private ProgressBar1cnqu As ProgressBar
	Private Label1progress As Label
	Dim isponed As Boolean=False
	Private WebView1 As WebView
	Private ImageView1back As ImageView
	Private ImageView1help As ImageView
	Private ImageView4 As B4XView
	Private ImageView5 As B4XView
	Private ImageView6 As B4XView
	Private ImageView51 As B4XView
	Private ImageView61 As B4XView
	Private ImageView41 As B4XView
	Private ProgressBar1 As ProgressBar
	Private ProgressBar2 As ProgressBar
	Private ProgressBar3 As ProgressBar
	 
	Private Label4skip As Label
	Private Label3save As Label
	Private Label2info As Label
	
	Dim text As String
	
	Private Label2lang As Label
	Private ImageView4lang As ImageView
End Sub

Public Sub Initialize As Object
	Return Me
End Sub

Private Sub B4XPage_Created (Root1 As B4XView)
	Root = Root1
	Root.LoadLayout("HomeFinal") 
	setcornder
	adjust 
	popup.Initialize(Root)
	popup.BackgroundColor=0xFFF9F9F9
	popup.OverlayColor=0xFFF9F9F9
	popup.BorderWidth=0  
	Provider.Initialize 
	clvGames.AsView.SetColorAndBorder(Colors.Transparent, 0dip,Colors.Black,15dip)
	gender=Starter.kvs.Get("gender") 
End Sub 

Sub refreshname
	Dim cs As CSBuilder
	cs.Initialize.Color(0xFF325631).Size(18).Bold.Typeface(Typeface.LoadFromAssets("Montserrat-Bold.ttf")).Append(Starter.loc.Localize("hello")&Starter.kvs.Get("name")&CRLF.ToUpperCase).Pop.Size(12).Color(Colors.Gray).Typeface(Typeface.LoadFromAssets("montserrat-light.ttf")).Append(Starter.loc.Localize("what_learn_today")).PopAll
	Label2welcome.Text=cs
End Sub

Sub setcornder 
	Utils.SetPanelCornerRadius(Panel1menuB,20dip,True,True,True,True)
'	Utils.SetPanelCornerRadius(Panel1menuB,20dip,True,True,False,False)
	SetPanelsColor(Colors.White,Panel2h)
End Sub
Private Sub B4XPage_Appear
	ApplyTheme
	refreshpoints
	refreshname
End Sub

Sub refreshpoints 
	Dim fileName As String = "f" & Starter.kvs.Get("lang") & ".png"
	Log(fileName) 
	If File.Exists(File.DirAssets, fileName) Then
		Dim b As Bitmap = xui.LoadBitmap(File.DirAssets, fileName)
		If ImageView4lang.IsInitialized Then	Utils.AdjustImageView(ImageView4lang, b)
	End If
End Sub


Sub adjust 
	clvGames.Clear
'	Log("==================adjust=======================")
	Dim GamesList As List=Utils.FillGameList
	Dim TotalGames As Int = GamesList.Size' Build rows based on ITEMS_PER_ROW
	For i = 0 To TotalGames - 1 Step ITEMS_PER_ROW
		Dim RowData As Map
		RowData.Initialize 
		For j = 0 To ITEMS_PER_ROW - 1
			Dim CurrentIndex As Int = i + j
			If CurrentIndex < TotalGames Then 
				RowData.Put("item" & j, GamesList.Get(CurrentIndex))
			End If
		Next
		clvGames.Add(CreateRowPanel(RowData), "")
	Next
End Sub

' ==========================================================
' Initialization & Setup                                   '
' ==========================================================
Private Sub ApplyTheme
'	Sleep(12) 
	If isponed Then
		Utils.SetStatusNavBarColor(0xFFF9F9F9,Colors.White)
		Utils.SetSystemBarsMode("navdark")
		Utils.SetSystemBarsMode("light")
		Else
		Utils.SetStatusNavBarColor(0xffB1D3C2, Colors.White)
		Utils.SetSystemBarsMode("navdark")
		Utils.SetSystemBarsMode("light")
	End If 
End Sub
 

Private Sub CreateRowPanel(DataMap As Map) As B4XView
	Dim pBase As B4XView = xui.CreatePanel("")
	Dim RowHeight As Int = (clvGames.AsView.Height/3)-18dip
	pBase.SetLayoutAnimated(0, 0, 0, clvGames.AsView.Width, RowHeight)
	pBase.LoadLayout("cardGames") 
	' Seus arrays originais
	Dim pnls() As B4XView = Array As B4XView(Panel1line1, Panel3line2, Panel2line3)
	Dim imvs() As B4XView = Array As B4XView(ImageView1, ImageView2, ImageView3)
	Dim verv() As B4XView = Array As B4XView(ImageView41, ImageView51, ImageView61)
	Dim lbs() As B4XView = Array As B4XView(Label1line1, Label3line2, Label2line3)
	Dim subs() As B4XView = Array As B4XView(Label1linesub1, Label2linesub2, Label3linesub3)
	Dim progresss() As B4XView = Array As B4XView(ProgressBar1, ProgressBar2, ProgressBar3)
    
'	Dim AnimationDuration As Int = 0 ' Aumentado levemente para 500ms para um efeito mais perceptível
     
	For i = 0 To ITEMS_PER_ROW - 1
		Dim Key As String = "item" & i
		Dim Currentpnl As B4XView = pnls(i) 
		If DataMap.ContainsKey(Key) Then
			Dim ItemInfo As Map = DataMap.Get(Key)
            ' 1. Preencher os dados (Imagens, textos, cores) ANTES de mover o painel
			Dim currentIMG As B4XView = imvs(i)
			Dim currentLBL As B4XView = lbs(i)
			Dim currentsub As B4XView = subs(i)
			Dim vervv As B4XView = verv(i)
			Dim pnlss As B4XView = pnls(i)
			Dim prog As ProgressBar=progresss(i)
			currentsub.Text=ItemInfo.Get("sub")
			currentLBL.Text = ItemInfo.Get("title")
			Dim BmpName As String = ItemInfo.Get("img")
			currentLBL.TextColor = ItemInfo.Get("text_color")
			currentsub.TextColor = ItemInfo.Get("text_color")
			Currentpnl.Color = ItemInfo.Get("color")
			vervv.Visible=False
			Dim jogosFeitos As Int = Starter.GetTotalPoints(ItemInfo.Get("category"))
			Dim totalJogos As Int = Starter.GetAllgames(ItemInfo.Get("category"))

			Dim percentagem As Double = 0

			If totalJogos > 0 Then
				percentagem = (jogosFeitos / totalJogos) * 100
			End If  
			prog.Progress=percentagem
			Utils.SetNativeColors(prog,Colors.Gray,ItemInfo.Get("text_color"))
			If percentagem>=100 Then
				vervv.Visible=True
				vervv.Left=pnlss.Width-5%x
				LogColor("Category: "&ItemInfo.Get("category")&" Percentagem: "&percentagem,Colors.Magenta) 
			End If 
			Utils.SetPanelCornerRadius(Currentpnl,5dip,True,True,True,True)
'			Utils.SetPanelCornerRadius(Currentpnl,20dip,True,False,False,True)
			Currentpnl.Tag=ItemInfo.Get("category")
			If File.Exists(File.DirAssets, BmpName) Then
				currentIMG.SetBitmap(xui.LoadBitmapResize(File.DirAssets, BmpName, currentIMG.Width, currentIMG.Height, True))
			End If           
			Currentpnl.Visible = True       
		Else
			' Esconder slots não utilizados na última linha
			Currentpnl.Visible = False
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
'	T.Initialize(Root,Engine.Root)
'	Log("Selected Game: " & GameTitle) 
	Select GameTitle
		Case "ALPHABET" ' 1. Abre grelha (Números 1-20)
			T.Initialize(Root,GridPage.Root)
			GridPage.CurrentCategory = "ALPHABET"
			GridPage.openGame 
'			t.Transition(T.AnimationSpotted,800) 
			B4XPages.ShowPage("grelhaLetras")
		Case "NUMBERS" ' Números
			T.Initialize(Root,GridPage.Root)
			GridPage.CurrentCategory = "NUMBERS"
			GridPage.openGame
			B4XPages.ShowPage("grelhaLetras") 
'			t.Transition(T.AnimationSpotted,800)
		Case "FRUITS" ' 3. Frutas (Usando a Engine Universal)
			T.Initialize(Root,Engine.Root)
			Engine.SetupGame("FRUITS", "CHOICE","") ' Ou "CHOICE", como preferir
			Engine.openGame
			B4XPages.ShowPage("GameEngine")
'			t.Transition(T.AnimationSpotted,800)
		Case "SHAPES" ' 4. Formas (Shapes)
			Engine.SetupGame("SHAPES", "CHOICE","")
			Engine.openGame
			T.Initialize(Root,Engine.Root)
'			t.Transition(T.AnimationSpotted,800)
			
			B4XPages.ShowPage("GameEngine") 
		
		Case "ANIMALS" ' 5. Animais
			Engine.SetupGame("ANIMALS", "SPELLING","")
			Engine.openGame
'			T.Initialize(Root,Engine.Root)
'			t.Transition(T.AnimationSpotted,800)
			
			B4XPages.ShowPage("GameEngine") 
		Case "NATIONAL_CULTURE" ' Símbolos Nacionais
			Engine.SetupGame("NATIONAL_CULTURE", "CHOICE","")
			Engine.openGame
'			T.Initialize(Root,Engine.Root)
'			t.Transition(T.AnimationSpotted,800)
			
			B4XPages.ShowPage("GameEngine") 
	 
		Case "PROVINCE" ' Símbolos Nacionais
			Engine.SetupGame("PROVINCE", "MAP","")
			Engine.openGame
			B4XPages.ShowPage("GameEngine") 
'			Nenhuma ação definida para: Matemática
		Case "MATH" ' Símbolos Nacionais
			Engine.SetupGame("MATH", "MATH","")
			Engine.openGame 
			B4XPages.ShowPage("GameEngine")
		Case "Sobre"
			openabout 
		Case "Perfil"
			openprofile
		Case "Inicio" 
		closepopup
		Case Else
			Log("Nenhuma ação definida para: " & GameTitle)
	End Select
End Sub
 
 
Sub openabout
	Dim pnl As B4XView = xui.CreatePanel("")
	pnl.SetLayoutAnimated(0, 0, 0,100%x,100%y)
	pnl.LoadLayout("about")  
		text=File.ReadString(File.DirAssets,"aboutapp1.html")
	text=text.Replace("""lang""", """" & Starter.kvs.Get("lang") & """") 
	text = text.Replace("""mainTitle""", """" & Application.LabelName & """")
	text = text.Replace("""mainSubtitle""", """" & Starter.loc.Localize("mainsubtitle") & """")
	text = text.Replace("""updateDate""", """" & "12/05/2026" & """")
	text = text.Replace("""appVersion""", """" & Application.VersionName & """")
	WebView1.LoadHtml(text) 
	WebView1.ZoomEnabled=False 
	openPopup(pnl)
End Sub


Public Sub RippleEffect (Parent As B4XView, Color As Int, Duration As Int)
	Dim cvs As B4XCanvas
	Dim p As B4XView = xui.CreatePanel("")
	Dim InnerRadius As Int = Max(Parent.Width, Parent.Height) * 1.20
	p.SetLayoutAnimated(0, 0, 0, InnerRadius, InnerRadius)
	cvs.Initialize(p)
	cvs.DrawCircle(cvs.TargetRect.CenterX, cvs.TargetRect.CenterY, cvs.TargetRect.Width / 2, Color, True, 0)
	cvs.Invalidate
	cvs.Release
	Dim bmp As B4XBitmap = cvs.CreateBitmap
	p.RemoveViewFromParent
	Dim iv As ImageView
	iv.Initialize("")
	Dim p As B4XView = iv
	Dim Radius As Int = InnerRadius/2
	Dim x As Int = Parent.Width/2
	Dim y As Int = Parent.Height/2
	p.SetBitmap(bmp)
	Parent.AddView(p, x, y, 0, 0)
	p.SetLayoutAnimated(Duration , x - Radius, y - Radius, Radius * 2, Radius * 2)
	p.SetVisibleAnimated(Duration , False)
	Sleep(Duration )
	p.RemoveViewFromParent
End Sub 
   

Sub openprofile 
	Dim pnl As B4XView = xui.CreatePanel("")
	pnl.SetLayoutAnimated(0, 0, 0,100%x,100%y -Panel1menuB.Height)
	pnl.LoadLayout("perfil")  
	ImageView4lang.Visible=false
	Label2info.tag="edit_profile_title"
	Label4skip.Visible=False
	Label3save.tag="btn_update"
	Utils.AdjustImageView(ImageView2menina,ImageView2menina.GetBitmap)
	Utils.AdjustImageView(ImageView3menino,ImageView3menino.GetBitmap)
	effectinpanel(Null)
	EditText1name.Color=Colors.Transparent
	EditText1name.InputType = Bit.Or(Bit.Or(1, 4096), 524288)
	EditText1name.Text = Starter.kvs.Get("name")
'	Button1savekid.Text="Salvar" 
	If  Starter.kvs.Get("gender") ="menino" Then 
		effectinpanel(Panel5menino) 
	End If
	If  Starter.kvs.Get("gender") ="menina" Then 
		effectinpanel(Panel4menina)
	End If
'	Log(Starter.kvs.Get("gender"))
	gender=Starter.kvs.Get("gender") 
	openPopup(pnl) 
	UpdateNameLabel
End Sub
  

Sub effectinpanel(actual As B4XView)
	Panel5menino.SetColorAndBorder(Colors.Transparent,1.0dip,0xFF237843,5dip)
	Panel4menina.SetColorAndBorder(Colors.Transparent,1.0dip,0xFF237843,5dip)
	gender=""
	If actual.IsInitialized  Then actual.SetColorAndBorder(Colors.Transparent,3dip,0xFF237843,8dip)
End Sub

 

Private Sub save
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
	refreshname
	closepopup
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
	closepopup
	Utils.PlayFeedback(Me,"click.wav")
End Sub
 
'Return True to close, False to cancel
Private Sub B4XPage_CloseRequest As ResumableSub
	'Check if the popup is currently visible
	If isponed Then
		closepopup
		Return False 'Cancel page close, only close the popup
	End If 
	' Mostrar mensagem de confirmação
	Dim messageResult As Object = xui.Msgbox2Async(Starter.loc.Localize("exit_confirm"),Starter.loc.Localize("exit_title"), Starter.loc.Localize("yes"), "", Starter.loc.Localize("no"), Null)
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



Private Sub game_Click
	Dim View As B4XView = Sender 
	Utils.PlayFeedback(Me,"click.wav") 
	SetPanelsColor(Colors.White,View)
	HandleGameSelection(View.Tag)
End Sub

#Region UI Updates

' Updates background colors and styles for a specific set of panels
' Usage: AC_UIHelper.SetPanelsColor(xui.Color_Red, TargetView)
Public Sub SetPanelsColor(TargetColor As Int, MainView As B4XView)
	If MainView.Tag="Inicio" Or MainView.Tag="Perfil" Or MainView.Tag="Sobre" Then  
    ' Initializing the array with the global panel variables
    Dim Panels() As B4XView = Array As B4XView(Panel2h, Panel4h, Panel5h) 
    ' 1. Apply the target color to the group
    For Each p As B4XView In Panels 
        p.Color = TargetColor
		p.GetView(1).TextColor=Colors.gray 
		Dim ivIcon As B4XView = p.GetView(0)
			ivIcon.SetBitmap(Utils.ReplaceColor(ivIcon.GetBitmap,0xFF325631 ,0xFF808080).Resize(ivIcon.Height,ivIcon.Width,True))
    Next 
    MainView.SetColorAndBorder(0xFFD3D2D2, 1dip, xui.Color_Transparent, 5dip) 
    Utils.SetPanelCornerRadius(MainView, 20dip, True, True, True, True) 
'    Utils.SetPanelCornerRadius(MainView, 20dip, True, False, False, True) 
'    Dim lblScore As B4XView = MainView.GetView(1)
'    lblScore.TextColor = Label1score.Color 
	Dim ivIcon As B4XView = MainView.GetView(0) 
		ivIcon.SetBitmap(Utils.ReplaceColor(ivIcon.GetBitmap, 0xFF808080 ,0xFF325631 ).Resize(ivIcon.Height,ivIcon.Width,True))
	End If
End Sub

#End Region

Private Sub ImageView1backAbout_Click
	closepopup
End Sub



Sub openPopup(pnl As B4XView)
	isponed=True
	popup.ShowCustom(pnl, "", "", "")
	ApplyTheme
End Sub

Sub closepopup
	isponed=False
	popup.Close(xui.DialogResponse_Negative)
	SetPanelsColor(Colors.White,Panel2h)
	ApplyTheme
End Sub

Private Sub imgClosePopup_Click
	closepopup
End Sub

Private Sub btnAction_Click
	Dim btn As B4XView = Sender
	Log(btn.Tag)
	save
End Sub

Private Sub lang_Click 
	Try
	 Dim currentLang As String = Label2lang.Text
    
    If currentLang = "PT" Then
        Label2lang.Text = "EN"
    Else If currentLang = "EN" Then
        Label2lang.Text = "FR"
    Else If currentLang = "FR" Then
        Label2lang.Text = "CH"
    Else
        'Se for CH ou qualquer outro valor, volta para o início
        Label2lang.Text = "PT"
    End If 
	Log(Label2lang.Text.ToLowerCase)
	Starter.kvs.put("lang",Label2lang.Text.ToLowerCase) 
	UpdateNameLabel	
	Catch
		Log(LastException)
	End Try
   
End Sub

Sub UpdateNameLabel
	Starter.loc.LocalizeLayout(Root)
	adjust
	refreshname
End Sub


Private Sub Label1score_Click
	lang_Click
End Sub

 ' autor: @Abdullcadre
' Date: 13/05/2026

Private Sub ImageView4lang_Click
	
ImageView4lang=	Sender
	
	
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


 