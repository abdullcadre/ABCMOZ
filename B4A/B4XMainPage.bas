B4A=true
Group=Default Group
ModulesStructureVersion=1
Type=Class
Version=14.2
@EndOfDesignText@
'Home: the activities of the four areas, the side menu and the tabs.
Sub Class_Globals
	Private Root As B4XView
	Public Kit As UIKit
	Public CurrentGame As GameInfo
	Public CurrentLevel As Int = 1
	Private Ready As Boolean
	Private Showing As Boolean
	Private CurrentArea As Int
	Private Content As B4XView
	Private Shade, Side As B4XView
	Private SideOpen As Boolean
	Private PlacesOfScroll(4) As Int
	Private MainScroll As ScrollView
	Private Visits As Int 'times this page was shown since the app opened
	Private Reminded As Boolean

	Private Const TITLE_H As Int = 56dip
	Private Const TABS_H As Int = 64dip
	Private Const SIDE_WIDTH As Int = 280dip

	Private PageLevels As LevelsPage
	Private PageQuiz As QuizPage
	Private PageTrace As TracePage
	Private PageWord As WordPage
	Private PageMap As MapPage
	Private PageMemory As MemoryPage
	Private PagePuzzle As PuzzlePage
	Private PageMaze As MazePage
	Private PageArcade As ArcadePage
	Private PageMusic As MusicPage
	Private PageChallenge As ChallengePage
	Public PageShare As SharePage
	Private PagePaint As PaintPage
	Private PageFireworks As FireworksPage
	Private PageTalk As TalkPage
	Private PageTrophies As TrophiesPage
	Private PageSettings As SettingsPage
	Private PageAbout As AboutPage
End Sub

Public Sub Initialize
	'the pages have their own opening effects, see UIKit
	B4XPages.GetManager.TransitionAnimationDuration = 0
End Sub

Private Sub B4XPage_Created (Root1 As B4XView)
	Root = Root1
	Prefs.Load
	LearnItems.Load
	Games.Load
	Progress.Load
	Sounds.Load
	Kit.Initialize
	CurrentGame.Initialize
	PageLevels.Initialize
	PageQuiz.Initialize
	PageTrace.Initialize
	PageWord.Initialize
	PageMap.Initialize
	PageMemory.Initialize
	PagePuzzle.Initialize
	PageMaze.Initialize
	PageArcade.Initialize
	PageMusic.Initialize
	PageChallenge.Initialize
	PageShare.Initialize
	PagePaint.Initialize
	PageFireworks.Initialize
	PageTalk.Initialize
	PageTrophies.Initialize
	PageSettings.Initialize
	PageAbout.Initialize
	B4XPages.AddPage("levels", PageLevels)
	B4XPages.AddPage("quiz", PageQuiz)
	B4XPages.AddPage("trace", PageTrace)
	B4XPages.AddPage("word", PageWord)
	B4XPages.AddPage("map", PageMap)
	B4XPages.AddPage("memory", PageMemory)
	B4XPages.AddPage("puzzle", PagePuzzle)
	B4XPages.AddPage("maze", PageMaze)
	B4XPages.AddPage("arcade", PageArcade)
	B4XPages.AddPage("music", PageMusic)
	B4XPages.AddPage("challenge", PageChallenge)
	B4XPages.AddPage("share", PageShare)
	B4XPages.AddPage("paint", PagePaint)
	B4XPages.AddPage("fireworks", PageFireworks)
	B4XPages.AddPage("talk", PageTalk)
	B4XPages.AddPage("trophies", PageTrophies)
	B4XPages.AddPage("settings", PageSettings)
	B4XPages.AddPage("about", PageAbout)
	Ready = True
End Sub

Private Sub B4XPage_Appear
	If Ready = False Then Return
	Showing = True
	BuildPage
	AskSomething
End Sub

Private Sub B4XPage_Disappear
	Showing = False
End Sub

Private Sub B4XPage_Resize (Width As Int, Height As Int)
	If Ready And Showing Then BuildPage
End Sub

'The back key closes what is open before leaving the app.
Private Sub B4XPage_CloseRequest As ResumableSub
	If Kit.CloseDialog Then Return False
	If SideOpen Then
		Close_Side("")
		Return False
	End If
	Return True
End Sub

Private Sub BuildPage
	If Root.Width = 0 Or Root.Height = 0 Then Return
	KeepPlace
	Root.RemoveAllViews
	SideOpen = False
	Kit.SetRoot(Root)
	Kit.PaintBars
	Dim act As Activity = B4XPages.GetNativeParent(Me)
	act.Color = Theme.SideBack
	Dim w As Int = Root.Width
	Dim h As Int = Root.Height

	MainScroll.Initialize(h)
	Root.AddView(MainScroll, 0, TITLE_H, w, h - TITLE_H - TABS_H)
	Content = MainScroll.Panel
	Content.Color = Theme.CLEAR

	Dim bar As B4XView = Kit.CreatePanel(Theme.SideBack)
	Root.AddView(bar, 0, 0, w, TITLE_H)
	bar.AddView(Kit.CreatePanel(Theme.Line), 0, TITLE_H - 1dip, w, 1dip)
	bar.AddView(Kit.CreateIconButton(Me, "Open_Side", "", Theme.IC_MENU, Theme.RowText, Lang.T("Menu"), 48dip), 4dip, 4dip, 48dip, 48dip)
	bar.AddView(Kit.CreateImage("abcmoz.png", 30dip), 58dip, 13dip, 30dip, 30dip)
	bar.AddView(Kit.CreateLabel("ABCMOZ", 19, Theme.TextMain, True, "CENTER", "LEFT"), 98dip, 0, w - 210dip, TITLE_H - 1dip)
	Dim stars As B4XView = Kit.CreateClickable(Me, "Go_Section", "trophies", Theme.SurfaceSoft, Theme.SurfaceHover, Theme.CLEAR, 18dip)
	bar.AddView(Kit.Describe(stars, Lang.T("Trophies")), w - 100dip, 10dip, 88dip, 36dip)
	stars.AddView(Kit.CreateIcon(Theme.IC_STAR_FULL, Theme.ROW_GOLD, 20dip), 12dip, 8dip, 20dip, 20dip)
	stars.AddView(Kit.CreateLabel(Progress.TotalStars, 16, Theme.TextMain, True, "CENTER", "LEFT"), 38dip, 0, 46dip, 36dip)

	BuildTabs
	BuildGames
	BuildSide
End Sub

'Asks for the name the first time and, while it is empty, once each time the app is used, on the way back from a page.
'After some levels, asks for a review in the store, at most twice.
Private Sub AskSomething
	Visits = Visits + 1
	If Prefs.GetValue("name", "") = "" Then
		Dim first As Boolean = Prefs.GetValue("name_asked", "") = ""
		If first Or (Visits > 1 And Reminded = False) Then
			Prefs.PutValue("name_asked", "yes")
			If first = False Then Reminded = True
			Kit.AskName(Me, "Name_Done", "")
			Return
		End If
	End If
	If Prefs.GetValue("review", "") = "done" Then Return
	Dim nextTime As Int = Prefs.GetValue("review_at", 8)
	If Progress.LevelsWithStars < nextTime Then Return
	Kit.Ask(Theme.IC_STAR, Lang.T("Rate ABCMOZ"), Lang.T("Your opinion on Google Play helps other families to find the app."), Lang.T("Rate"), Lang.T("Not now"), "", Me, "Review_Answer", "")
End Sub

Private Sub Name_Done (Value As Object)
End Sub

Private Sub Review_Answer (Choice As Object)
	Dim m As Map = Choice
	Dim yes As Boolean = m.Get("yes")
	If yes Or Prefs.GetValue("review_at", "") <> "" Then Prefs.PutValue("review", "done")
	Prefs.PutValue("review_at", Progress.LevelsWithStars + 30)
	If yes Then Kit.OpenLink(Theme.STORE_PAGE)
End Sub

Private Sub KeepPlace
	If MainScroll.IsInitialized Then PlacesOfScroll(CurrentArea) = MainScroll.ScrollPosition
End Sub

Private Sub BuildTabs
	Dim tabs As B4XView = Kit.CreatePanel(Theme.SideBack)
	Root.AddView(tabs, 0, Root.Height - TABS_H, Root.Width, TABS_H)
	tabs.AddView(Kit.CreatePanel(Theme.Line), 0, 0, tabs.Width, 1dip)
	Dim icons() As Int = Array As Int(Theme.IC_LEARN, Theme.IC_PLAY, Theme.IC_SEARCH, Theme.IC_FUN)
	Dim names() As String = Array As String("Learn", "Play", "Challenges", "Have fun")
	Dim tw As Int = tabs.Width / 4
	For i = 0 To 3
		Dim selected As Boolean = (i = CurrentArea)
		Dim row As Int = Theme.ROW_GREY
		Dim color As Int = Theme.TextMuted
		If selected Then
			row = Theme.RowAccent
			color = Theme.Accent
		End If
		Dim hit As B4XView = Kit.CreateClickable(Me, "Choose_Area", i, Theme.CLEAR, Theme.SurfaceHover, Theme.CLEAR, 8dip)
		tabs.AddView(hit, i * tw, 4dip, tw, TABS_H - 6dip)
		hit.AddView(Kit.CreateIcon(icons(i), row, 24dip), (tw - 24dip) / 2, 7dip, 24dip, 24dip)
		hit.AddView(Kit.CreateLabel(Lang.T(names(i)), 13, color, selected, "CENTER", "CENTER"), 2dip, 33dip, tw - 4dip, 20dip)
		If selected Then tabs.AddView(Kit.CreateCard(Theme.PRIMARY, Theme.PRIMARY, 2dip), i * tw + (tw - 32dip) / 2, 0, 32dip, 3dip)
	Next
End Sub

Private Sub Choose_Area (Value As Object)
	Dim area As Int = Value
	KeepPlace
	If area = CurrentArea Then
		MainScroll.ScrollPosition = 0
		Return
	End If
	Sounds.Play("tap")
	Dim fromX As Int = IIf(area > CurrentArea, 56dip, -56dip)
	CurrentArea = area
	MainScroll.ScrollPosition = PlacesOfScroll(area)
	BuildPage
	Kit.SlideIn(Content, fromX, 0, 0)
End Sub

Private Sub BuildGames
	Dim questions() As String = Array As String("What do you want to learn?", "Which game do you want?", "Can you find it?", "Time to have fun")
	Content.AddView(Kit.CreateLabel(Lang.T("Hello!"), 15, Theme.TextMuted, False, "CENTER", "LEFT"), 20dip, 14dip, Root.Width - 40dip, 22dip)
	Content.AddView(Kit.CreateLabel(Lang.T(questions(CurrentArea)), 23, Theme.TextMain, True, "CENTER", "LEFT"), 20dip, 36dip, Root.Width - 40dip, 34dip)

	Dim columns As Int = Max(2, Floor(Root.Width / 180dip))
	Dim gap As Int = 12dip
	Dim cw As Int = (Root.Width - 32dip - gap * (columns - 1)) / columns
	Dim ch As Int = 172dip
	Dim list1 As List = Games.OfArea(CurrentArea)
	For i = 0 To list1.Size - 1
		Dim g As GameInfo = list1.Get(i)
		Dim card As B4XView = Kit.CreateClickable(Me, "Open_Game", g, Theme.Surface, Theme.SurfaceHover, Theme.Line, 16dip)
		Content.AddView(card, 16dip + (i Mod columns) * (cw + gap), 84dip + Floor(i / columns) * (ch + gap), cw, ch)
		If i < 10 Then Kit.PopIn(card, i * 35)
		card.AddView(Kit.CreatePicture("g_" & g.Id, 92dip), (cw - 92dip) / 2, 14dip, 92dip, 92dip)
		card.AddView(Kit.CreateLabel(Lang.T(g.Title), 17, Theme.TextMain, True, "CENTER", "CENTER"), 8dip, 110dip, cw - 16dip, 28dip)
		If g.Levels > 0 Then
			Dim track As Int = cw - 40dip
			Dim done As Int = Progress.LevelsDone(g.Id, g.Levels)
			card.AddView(Kit.CreateCard(Theme.Line, Theme.Line, 3dip), 20dip, 148dip, track, 6dip)
			If done > 0 Then card.AddView(Kit.CreateCard(Theme.GOOD, Theme.GOOD, 3dip), 20dip, 148dip, Max(6dip, track * done / g.Levels), 6dip)
		Else
			card.AddView(Kit.CreateLabel(Lang.T("Free play"), 13, Theme.TextMuted, False, "CENTER", "CENTER"), 8dip, 138dip, cw - 16dip, 20dip)
		End If
	Next
	Content.Height = Max(MainScroll.Height, 84dip + Ceil(list1.Size / columns) * (ch + gap) + 8dip)
	Sleep(0)
	If MainScroll.IsInitialized Then MainScroll.ScrollPosition = PlacesOfScroll(CurrentArea)
End Sub

Private Sub Open_Game (Value As Object)
	Sounds.Play("tap")
	CurrentGame = Value
	CurrentLevel = 1
	If CurrentGame.Levels > 0 Then
		B4XPages.ShowPage("levels")
	Else
		B4XPages.ShowPage(CurrentGame.PageId)
	End If
End Sub

#Region Side menu
Private Sub BuildSide
	Shade = Kit.CreateClickable(Me, "Close_Side", "", Theme.SHADE, Theme.SHADE, Theme.CLEAR, 0)
	Root.AddView(Shade, 0, 0, Root.Width, Root.Height)
	Shade.Visible = False
	Side = Kit.CreateClickable(Me, "Ignore_Side", "", Theme.SideBack, Theme.SideBack, Theme.CLEAR, 0)
	Root.AddView(Side, 0, 0, SIDE_WIDTH, Root.Height)
	Side.Visible = False
	Side.AddView(Kit.CreateImage("abcmoz.png", 40dip), 20dip, 18dip, 40dip, 40dip)
	Side.AddView(Kit.CreateLabel("ABCMOZ", 21, Theme.TextMain, True, "CENTER", "LEFT"), 74dip, 14dip, SIDE_WIDTH - 90dip, 48dip)
	AddSection(0, "home", Lang.T("Home"), Theme.IC_HOME)
	AddSection(1, "trophies", Lang.T("Trophies"), Theme.IC_TROPHY)
	AddSection(2, "settings", Lang.T("Settings"), Theme.IC_SETTINGS)
	AddSection(3, "about", Lang.T("About"), Theme.IC_ABOUT)
End Sub

Private Sub AddSection (Position As Int, Key As String, Title As String, Icon As Int)
	Dim width As Int = SIDE_WIDTH - 24dip
	Dim selected As Boolean = (Position = 0)
	Dim back As Int = Theme.SideBack
	Dim color As Int = Theme.TextMain
	Dim row As Int = Theme.RowText
	If selected Then
		back = Theme.AccentSoft
		color = Theme.Accent
		row = Theme.RowAccent
	End If
	Dim p As B4XView = Kit.CreateClickable(Me, "Go_Section", Key, back, Theme.SurfaceHover, Theme.CLEAR, 8dip)
	Side.AddView(p, 12dip, 84dip + Position * 54dip, width, 50dip)
	p.AddView(Kit.CreateIcon(Icon, row, 22dip), 14dip, 14dip, 22dip, 22dip)
	p.AddView(Kit.CreateLabel(Title, 16, color, selected, "CENTER", "LEFT"), 50dip, 0, width - 64dip, 50dip)
	If selected Then p.AddView(Kit.CreateCard(Theme.PRIMARY, Theme.PRIMARY, 2dip), width - 4dip, 13dip, 4dip, 24dip)
End Sub

Private Sub Open_Side (Value As Object)
	If SideOpen Then Return
	SideOpen = True
	Shade.BringToFront
	Side.BringToFront
	Side.Visible = True
	Shade.Visible = True
	Kit.SlideIn(Shade, 0, 0, 0)
	Kit.SlideIn(Side, -SIDE_WIDTH, 0, 0)
End Sub

Private Sub Close_Side (Value As Object)
	If SideOpen = False Then Return
	SideOpen = False
	Shade.Visible = False
	Side.Visible = False
End Sub

Private Sub Ignore_Side (Value As Object)
End Sub

Private Sub Go_Section (Key As Object)
	Close_Side("")
	If Key = "home" Then Return
	B4XPages.ShowPage(Key)
End Sub
#End Region
