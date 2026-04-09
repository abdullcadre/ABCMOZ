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
End Sub

Public Sub Initialize As Object
	Return Me
End Sub

Private Sub B4XPage_Created (Root1 As B4XView)
	Root = Root1
	Root.LoadLayout("home") 
'	InitializeAudio
	FillGameList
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
            
		Case "Jogo 6" ' Símbolos Nacionais
			Engine.SetupGame("NATIONAL_SYMBOLS", "CHOICE","")
			Engine.openGame
			B4XPages.ShowPage("GameEngine")

		Case Else
			Log("Nenhuma ação definida para: " & GameTitle)
	End Select
End Sub

'Private Sub HandleGameSelection(GameTitle As String)
''	Log("Selected: " & GameTitle)
'	Dim GridPage As AC_LetterGrid = B4XPages.GetPage("grelhaLetras") 
'	Log("Game " & GameTitle)
'	Select GameTitle 
'		Case "Jogo 1"  
'			GridPage.CurrentCategory="ALPHABET" ' Para mostrar os números 1-20
'			GridPage.FillGrid
'			B4XPages.ShowPage("grelhaLetras") 
'		Case "Jogo 2"  
'			GridPage.CurrentCategory="NUMBERS" ' Para mostrar os números 1-20
'			GridPage.FillGrid
'			B4XPages.ShowPage("grelhaLetras") 
'		Case "Jogo 1" 
''			' Obtém a referência da classe de lógica
''			Dim pg As SpellingChallenge = B4XPages.GetPage("SpellingChallenge")
''			pg.SetCategory("ANIMALS") 
''			pg.openGame 
''			B4XPages.ShowPage("SpellingChallenge")
'
'
'			' 1. Pega a instância da página
'			Dim pg1 As test = B4XPages.GetPage("test")
'    
'			' 2. Configura a Categoria e o Modo desejado
'			' Opções de Modo: "KEYBOARD", "TRACE" ou "CHOICE"
'			pg1.SetupGame("NUMBERS", "TRACE")
''			Engine: Iniciar ANIMALS em modo CHOICE
'			' 3. Prepara o jogo (carrega layout e banco)
''			Engine: Iniciar NUMBERS em modo TRACE
'			pg1.openGame
'    
'			' 4. Mostra a página
'			B4XPages.ShowPage("test")
'		Case "Jogo 3" 
'			Dim pg As SpellingChallenge = B4XPages.GetPage("SpellingChallenge")
'			pg.SetCategory("FRUITS")
'			pg.openGame 
'			B4XPages.ShowPage("SpellingChallenge")
'		Case "Jogo 4"
'			Dim pg As SpellingChallenge = B4XPages.GetPage("SpellingChallenge")
'			pg.SetCategory("SHAPES")
'			pg.openGame
'			B4XPages.ShowPage("animals") 
'		Case "Jogo 6"
'			Log("HERE")
''			Dim pg1 As ChoiceChallenge = B4XPages.GetPage("ChoiceChallenge")
''			pg1.SetCategory("NATIONAL_SYMBOLS")
''			pg1.SetCategory("NATIONAL_SYMBOLS")
''			B4XPages.ShowPage("ChoiceChallenge")
'			
'			
'			' Obtém a página pelo nome da classe
'			Dim ChoiceChallengePage As ChoiceChallenge = B4XPages.GetPage("ChoiceChallenge")
'    
'			' Configura a categoria (Ex: Símbolos Nacionais)
'			ChoiceChallengePage.SetCategory("NATIONAL_SYMBOLS") 
'			' Prepara o banco e a UI (conforme o padrão da classe animals)
'			ChoiceChallengePage.openGame 
'			' Exibe a página
'			B4XPages.ShowPage("ChoiceChallenge")
'		Case Else
'			' Logic for other games
'			Log("Game " & GameTitle)
'	End Select
'End Sub


' UI Event Handlers
Private Sub game_Click
	Dim View As B4XView = Sender
	Utils.PlayFeedback(Me,"click.wav")
	HandleGameSelection(View.Tag)
End Sub

Private Sub bottommenu_Click
	Utils.PlayFeedback(Me,"click.wav")
End Sub