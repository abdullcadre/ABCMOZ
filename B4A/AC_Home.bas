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
End Sub

Public Sub Initialize As Object
	Return Me
End Sub

Private Sub B4XPage_Created (Root1 As B4XView)
	Root = Root1
	Root.LoadLayout("home") 
'	InitializeAudio
	FillGameList
	popup.Initialize(Root)
	popup.BackgroundColor=Colors.Transparent
	popup.OverlayColor=Colors.Transparent
	popup.BorderWidth=0'=Colors.Transparent
	Sleep(120)
'	AC_ImageProcessor1.IsolateProvince("niassa")
End Sub

Private Sub B4XPage_Appear
	ApplyTheme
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
End Sub

Private Sub pnlBlur_Click
 
End Sub

Private Sub ImageView1closepopup_Click
	popup.Close(xui.DialogResponse_Positive)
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