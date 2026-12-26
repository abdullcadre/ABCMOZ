B4A=true
Group=Default Group
ModulesStructureVersion=1
Type=Class
Version=14.2
@EndOfDesignText@
'Levels of a game, with the stars of each one. A level opens when the one before has a star.
Sub Class_Globals
	Private Root As B4XView
	Private Main1 As B4XMainPage
	Private Kit As UIKit
End Sub

Public Sub Initialize As Object
	Return Me
End Sub

Private Sub B4XPage_Created (Root1 As B4XView)
	Root = Root1
	Main1 = B4XPages.MainPage
	Kit = Main1.Kit
End Sub

Private Sub B4XPage_Appear
	Kit.SetRoot(Root)
	Kit.PaintBars
	Dim act As Activity = B4XPages.GetNativeParent(Me)
	act.Color = Theme.SideBack
	Dim g As GameInfo = Main1.CurrentGame
	Dim host As B4XView = Kit.CreatePage(Me, Lang.T(g.Title))
	Dim columns As Int = Max(3, Floor(Root.Width / 120dip))
	Dim gap As Int = 12dip
	Dim cw As Int = (Root.Width - 32dip - gap * (columns - 1)) / columns
	Dim ch As Int = 104dip
	Dim content As B4XView = Kit.AddScroll(host, 156dip + Ceil(g.Levels / columns) * (ch + gap) + 12dip)

	Dim head As B4XView = Kit.CreateCard(Theme.Surface, Theme.Line, 16dip)
	content.AddView(head, 16dip, 16dip, Root.Width - 32dip, 124dip)
	Kit.SlideIn(head, 56dip, 0, 0)
	head.AddView(Kit.CreatePicture("g_" & g.Id, 92dip), 16dip, 16dip, 92dip, 92dip)
	head.AddView(Kit.CreateLabel(Lang.T("Choose a level"), 19, Theme.TextMain, True, "CENTER", "LEFT"), 124dip, 26dip, head.Width - 136dip, 30dip)
	head.AddView(Kit.CreateIcon(Theme.IC_STAR_FULL, Theme.ROW_GOLD, 22dip), 124dip, 66dip, 22dip, 22dip)
	head.AddView(Kit.CreateLabel(Progress.GameStars(g.Id, g.Levels) & " / " & (g.Levels * 3), 16, Theme.TextMuted, True, "CENTER", "LEFT"), 154dip, 62dip, head.Width - 166dip, 30dip)

	For level = 1 To g.Levels
		Dim x As Int = 16dip + ((level - 1) Mod columns) * (cw + gap)
		Dim y As Int = 156dip + Floor((level - 1) / columns) * (ch + gap)
		Dim stars As Int = Progress.StarsOf(g.Id, level)
		Dim isOpen As Boolean = Progress.IsOpen(g.Id, level)
		Dim back As Int = Theme.Surface
		Dim border As Int = Theme.Line
		If isOpen = False Then back = Theme.SurfaceSoft
		If isOpen And stars = 0 Then border = Theme.PRIMARY
		Dim card As B4XView = Kit.CreateClickable(Me, "Open_Level", level, back, Theme.SurfaceHover, border, 16dip)
		content.AddView(card, x, y, cw, ch)
		If level <= 18 Then Kit.PopIn(card, 60 + level * 22)
		If isOpen Then
			card.AddView(Kit.CreateLabel(LevelName(g.Id, level), 34, Theme.TextMain, True, "CENTER", "CENTER"), 4dip, 8dip, cw - 8dip, 54dip)
			Kit.AddStars(card, stars, (cw - 68dip) / 2, 70dip, 20dip, 4dip)
		Else
			card.AddView(Kit.CreateIcon(Theme.IC_LOCK, Theme.ROW_GREY, 30dip), (cw - 30dip) / 2, 37dip, 30dip, 30dip)
		End If
	Next
End Sub

'Letters and numbers have one level each, so the level shows what is learnt in it.
Private Sub LevelName (GameId As String, Level As Int) As String
	If GameId = "letters" Then Return Chr(64 + Level)
	If GameId = "numbers" Then Return Level - 1
	Return Level
End Sub

Private Sub Open_Level (Value As Object)
	Dim level As Int = Value
	Dim g As GameInfo = Main1.CurrentGame
	If Progress.IsOpen(g.Id, level) = False Then
		Sounds.Play("bad")
		Kit.ShowToast(Lang.T("Finish the level before this one first."))
		Return
	End If
	Sounds.Play("tap")
	Main1.CurrentLevel = level
	B4XPages.ShowPage(g.PageId)
End Sub

Private Sub Go_Back (Value As Object)
	B4XPages.ClosePage(Me)
End Sub
