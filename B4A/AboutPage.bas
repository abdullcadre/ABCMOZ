B4A=true
Group=Default Group
ModulesStructureVersion=1
Type=Class
Version=14.2
@EndOfDesignText@
'About: the app and its author, in the same layout as LoteDoc.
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
	Dim host As B4XView = Kit.CreatePage(Me, Lang.T("About"))
	Dim content As B4XView = Kit.AddScroll(host, 720dip)
	Kit.SlideIn(content, 56dip, 0, 0)
	Dim w As Int = Root.Width - 32dip

	Dim c As B4XView = Kit.CreateCard(Theme.Surface, Theme.Line, 14dip)
	content.AddView(c, 16dip, 16dip, w, 84dip + 5 * 64dip)
	c.AddView(Kit.CreateImage("abcmoz.png", 44dip), 22dip, 20dip, 44dip, 44dip)
	c.AddView(Kit.CreateLabel("ABCMOZ", 22, Theme.TextMain, True, "CENTER", "LEFT"), 82dip, 0, w - 100dip, 84dip)

	Dim site As String = Theme.SITE_PAGE
	Dim privacy As String = Theme.PRIVACY_PAGE
	If Lang.Code = "pt" Or Lang.Code = "ch" Then
		site = Theme.SITE_PAGE_PT
		privacy = Theme.PRIVACY_PAGE_PT
	End If
	DrawLine(c, 84dip, w)
	Dim version As B4XView = Kit.CreateClickable(Me, "Ask_Link", site, Theme.Surface, Theme.SurfaceSoft, Theme.CLEAR, 0)
	c.AddView(version, 1dip, 85dip, w - 2dip, 62dip)
	version.AddView(Kit.CreateIcon(Theme.IC_OK, Theme.RowAccent, 22dip), 32dip, 20dip, 22dip, 22dip)
	version.AddView(Kit.CreateLabel(Lang.F("Version {1}", Theme.APP_VERSION), 15, Theme.TextMain, False, "CENTER", "LEFT"), 81dip, 0, w - 140dip, 62dip)

	DrawLink(c, 148dip, w, Lang.T("Developer's portfolio"), Theme.AUTHOR_SITE, Theme.IC_EXTERNAL, False)
	DrawLink(c, 212dip, w, "LinkedIn", Theme.AUTHOR_LINKEDIN, Theme.IC_EXTERNAL, False)
	DrawLink(c, 276dip, w, Lang.T("Privacy policy"), privacy, Theme.IC_EXTERNAL, False)
	DrawLink(c, 340dip, w, Lang.T("Report a problem"), "mailto:" & Theme.AUTHOR_EMAIL & "?subject=ABCMOZ%20" & Theme.APP_VERSION, Theme.IC_MAIL, True)

	Dim n As B4XView = Kit.CreateCard(Theme.Surface, Theme.Line, 14dip)
	content.AddView(n, 16dip, 436dip, w, 252dip)
	n.AddView(Kit.CreateLabel("ABCMOZ", 15, Theme.TextMain, True, "CENTER", "LEFT"), 22dip, 14dip, w - 44dip, 24dip)
	n.AddView(Kit.CreateLabel(Lang.F("Developed by {1}, 2026.", Theme.AUTHOR_NAME) & CRLF & Theme.AUTHOR_EMAIL, 14, Theme.TextMuted, False, "CENTER", "LEFT"), 22dip, 38dip, w - 44dip, 46dip)
	n.AddView(Kit.CreateLabel(Lang.T("Works without internet, with no ads. The name, the progress and the voice stay on this device."), 14, Theme.TextMuted, False, "CENTER", "LEFT"), 22dip, 88dip, w - 44dip, 62dip)
	n.AddView(Kit.CreateLabel(Lang.T("Icons: Lucide (ISC). Pictures: Fluent Emoji (MIT). Letters: Fredoka (OFL). Map: Natural Earth."), 14, Theme.TextMuted, False, "CENTER", "LEFT"), 22dip, 158dip, w - 44dip, 78dip)
End Sub

Private Sub DrawLine (Parent As B4XView, Top As Int, Width As Int)
	Parent.AddView(Kit.CreatePanel(Theme.Line), 1dip, Top, Width - 2dip, 1dip)
End Sub

'The whole line is clickable. Last: follows the round corners of the card.
Private Sub DrawLink (Parent As B4XView, Top As Int, Width As Int, Text As String, Url As String, Icon As Int, Last As Boolean)
	DrawLine(Parent, Top, Width)
	Dim radius As Int = 0
	If Last Then radius = 13dip
	Dim p As B4XView = Kit.CreateClickable(Me, "Ask_Link", Url, Theme.Surface, Theme.SurfaceSoft, Theme.CLEAR, radius)
	Parent.AddView(p, 1dip, Top + 1dip, Width - 2dip, 62dip)
	p.AddView(Kit.CreateLabel(Text, 15, Theme.TextMain, False, "CENTER", "LEFT"), 21dip, 0, Width - 90dip, 62dip)
	p.AddView(Kit.CreateIcon(Icon, Theme.ROW_GREY, 20dip), Width - 44dip, 21dip, 20dip, 20dip)
End Sub

'Links leave the app, so a grown-up answers first.
Private Sub Ask_Link (Url As Object)
	Kit.AskAdult(Me, "Open_Link", Url)
End Sub

Private Sub Open_Link (Url As Object)
	Kit.OpenLink(Url)
End Sub

Private Sub Go_Back (Value As Object)
	B4XPages.ClosePage(Me)
End Sub
