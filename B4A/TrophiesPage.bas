B4A=true
Group=Default Group
ModulesStructureVersion=1
Type=Class
Version=14.2
@EndOfDesignText@
'Trophies: medals for the stars and a certificate for each complete game.
Sub Class_Globals
	Private Root As B4XView
	Private xui As XUI
	Private Main1 As B4XMainPage
	Private Kit As UIKit
	Private Provider As FileProvider
End Sub

Public Sub Initialize As Object
	Return Me
End Sub

Private Sub B4XPage_Created (Root1 As B4XView)
	Root = Root1
	Main1 = B4XPages.MainPage
	Kit = Main1.Kit
	Provider.Initialize
End Sub

'Everything fits in one screen: the stars and the next medal, the five medals, and one square for each game.
Private Sub B4XPage_Appear
	Kit.SetRoot(Root)
	Kit.PaintBars
	Dim act As Activity = B4XPages.GetNativeParent(Me)
	act.Color = Theme.SideBack
	Dim host As B4XView = Kit.CreatePage(Me, Lang.T("Trophies"))
	Dim content As B4XView = Kit.CreatePanel(Theme.CLEAR)
	host.AddView(content, 0, 0, host.Width, host.Height)
	Kit.SlideIn(content, 56dip, 0, 0)
	Dim w As Int = content.Width - 24dip
	Dim gap As Int = 10dip
	Dim starsH As Int = 84dip
	Dim medalsH As Int = Min(content.Height * 0.21, (w - 12dip) / Progress.MEDALS + 54dip)
	DrawNextMedal(content, 12dip, gap, w, starsH)
	DrawMedals(content, 12dip, 2 * gap + starsH, w, medalsH)
	Dim top As Int = 3 * gap + starsH + medalsH
	DrawGames(content, 12dip, top, w, content.Height - top - gap)
End Sub

Private Sub DrawNextMedal (Parent As B4XView, Left As Int, Top As Int, Width As Int, Height As Int)
	Dim c As B4XView = Kit.CreateCard(Theme.Surface, Theme.Line, 16dip)
	Parent.AddView(c, Left, Top, Width, Height)
	Dim total As Int = Progress.TotalStars
	Dim won As Int = Progress.MedalsWon
	c.AddView(Kit.CreateIcon(Theme.IC_STAR_FULL, Theme.ROW_GOLD, 34dip), 16dip, 12dip, 34dip, 34dip)
	c.AddView(Kit.CreateLabel(total, 26, Theme.TextMain, True, "CENTER", "LEFT"), 58dip, 10dip, 76dip, 38dip)
	Dim info As String = Lang.T("You have every medal!")
	Dim part As Float = 1
	If won < Progress.MEDALS Then
		Dim goal As Int = Progress.MedalStars(won + 1)
		info = Lang.F("{1} stars to the next medal", goal - total)
		If goal - total = 1 Then info = Lang.T("One star to the next medal")
		part = total / goal
	End If
	c.AddView(Kit.CreateLabel(info, 15, Theme.TextMuted, False, "CENTER", "RIGHT"), 136dip, 10dip, Width - 152dip, 38dip)
	Dim track As Int = Width - 32dip
	c.AddView(Kit.CreateCard(Theme.Line, Theme.Line, 5dip), 16dip, Height - 26dip, track, 10dip)
	If total > 0 Then c.AddView(Kit.CreateCard(Theme.GOLD, Theme.GOLD, 5dip), 16dip, Height - 26dip, Max(10dip, track * part), 10dip)
End Sub

Private Sub DrawMedals (Parent As B4XView, Left As Int, Top As Int, Width As Int, Height As Int)
	Dim c As B4XView = Kit.CreateCard(Theme.Surface, Theme.Line, 16dip)
	Parent.AddView(c, Left, Top, Width, Height)
	Dim won As Int = Progress.MedalsWon
	Dim cell As Int = (Width - 12dip) / Progress.MEDALS
	Dim side As Int = Max(16dip, Min(cell - 6dip, Height - 50dip))
	For i = 1 To Progress.MEDALS
		Dim x As Int = 6dip + (i - 1) * cell
		Dim name As String = Lang.T(Progress.MedalName(i))
		Dim face As B4XView = Kit.CreatePicture("medal" & i, side)
		c.AddView(Kit.Describe(face, name), x + (cell - side) / 2, 8dip, side, side)
		If i > won Then face.Alpha = 0.22 Else Kit.PopIn(face, 80 + i * 60)
		c.AddView(Kit.CreateLabel(name, 12, IIf(i > won, Theme.TextMuted, Theme.TextMain), True, "CENTER", "CENTER"), x, Height - 40dip, cell, 17dip)
		c.AddView(Kit.CreateIcon(Theme.IC_STAR_FULL, IIf(i > won, Theme.ROW_GREY, Theme.ROW_GOLD), 11dip), x + cell / 2 - 18dip, Height - 20dip, 11dip, 11dip)
		c.AddView(Kit.CreateLabel(Progress.MedalStars(i), 11, Theme.TextMuted, False, "CENTER", "LEFT"), x + cell / 2 - 4dip, Height - 23dip, 32dip, 17dip)
	Next
End Sub

'One square for each game. Complete ones share their certificate.
Private Sub DrawGames (Parent As B4XView, Left As Int, Top As Int, Width As Int, Height As Int)
	Dim c As B4XView = Kit.CreateCard(Theme.Surface, Theme.Line, 16dip)
	Parent.AddView(c, Left, Top, Width, Height)
	Dim list1 As List = Games.WithLevels
	'six or seven in each row, whichever makes the pictures larger
	Dim columns As Int = 6
	If SquareSide(list1.Size, 7, Width, Height) > SquareSide(list1.Size, 6, Width, Height) Then columns = 7
	Dim rows As Int = Ceil(list1.Size / columns)
	Dim complete As Int = 0
	Dim cw As Int = (Width - 16dip) / columns
	Dim ch As Int = (Height - 72dip) / rows
	Dim side As Int = SquareSide(list1.Size, columns, Width, Height)
	For i = 0 To list1.Size - 1
		Dim g As GameInfo = list1.Get(i)
		Dim done As Int = Progress.LevelsDone(g.Id, g.Levels)
		Dim full As Boolean = (done = g.Levels)
		If full Then complete = complete + 1
		Dim p As B4XView = Kit.CreateClickable(Me, IIf(full, "Ask_Share", "Tell_Missing"), g, IIf(full, Theme.GoodSoft, Theme.CLEAR), Theme.SurfaceHover, IIf(full, Theme.GOOD, Theme.CLEAR), 10dip)
		c.AddView(Kit.Describe(p, Lang.T(g.Title)), 8dip + (i Mod columns) * cw + 1dip, 46dip + Floor(i / columns) * ch + 1dip, cw - 2dip, ch - 2dip)
		Dim picture As B4XView = Kit.CreatePicture("g_" & g.Id, side)
		p.AddView(picture, (cw - 2dip - side) / 2, (ch - 12dip - side) / 2, side, side)
		If done = 0 Then picture.Alpha = 0.4
		Dim track As Int = cw - 18dip
		p.AddView(Kit.CreateCard(Theme.Line, Theme.Line, 2dip), 8dip, ch - 9dip, track, 4dip)
		If done > 0 Then p.AddView(Kit.CreateCard(Theme.GOOD, Theme.GOOD, 2dip), 8dip, ch - 9dip, Max(4dip, track * done / g.Levels), 4dip)
	Next
	c.AddView(Kit.CreateLabel(Lang.T("Certificates"), 17, Theme.TextMain, True, "CENTER", "LEFT"), 16dip, 10dip, Width - 120dip, 30dip)
	c.AddView(Kit.CreateLabel(complete & " / " & list1.Size, 16, Theme.TextMuted, True, "CENTER", "RIGHT"), Width - 96dip, 10dip, 80dip, 30dip)
	c.AddView(Kit.CreateLabel(Lang.T("Finish every level of a game to get its certificate."), 11, Theme.TextMuted, False, "CENTER", "CENTER"), 8dip, Height - 25dip, Width - 16dip, 20dip)
End Sub

Private Sub SquareSide (Count As Int, Columns As Int, Width As Int, Height As Int) As Int
	Dim cw As Int = (Width - 16dip) / Columns
	Dim ch As Int = (Height - 72dip) / Ceil(Count / Columns)
	Return Max(16dip, Min(cw - 14dip, ch - 14dip))
End Sub

Private Sub Tell_Missing (Value As Object)
	Dim g As GameInfo = Value
	Dim missing As Int = g.Levels - Progress.LevelsDone(g.Id, g.Levels)
	Kit.ShowToast(Lang.T(g.Title) & ": " & Lang.F("{1} levels left", missing))
End Sub

'The certificate leaves the app, so a grown-up answers first.
Private Sub Ask_Share (Value As Object)
	If Prefs.GetValue("name", "") = "" Then
		Kit.AskName(Me, "Share_Named", Value)
	Else
		Share_Named(Value)
	End If
End Sub

Private Sub Share_Named (Value As Object)
	Kit.AskAdult(Me, "Share_Certificate", Value)
End Sub

Private Sub Share_Certificate (Value As Object)
	Dim g As GameInfo = Value
	Try
		For Each old As String In File.ListFiles(Provider.SharedFolder)
			File.Delete(Provider.SharedFolder, old)
		Next
		Dim name As String = "abcmoz_" & g.Id & "_" & DateTime.Now & ".png"
		Dim out As OutputStream = File.OpenOutput(Provider.SharedFolder, name, False)
		DrawCertificate(g).WriteToStream(out, 100, "PNG")
		out.Close
		Dim in1 As Intent
		in1.Initialize(in1.ACTION_SEND, "")
		in1.SetType("image/png")
		in1.PutExtra("android.intent.extra.STREAM", Provider.GetFileUri(name))
		in1.Flags = 1 'FLAG_GRANT_READ_URI_PERMISSION
		StartActivity(in1)
	Catch
		Log(LastException)
		Kit.ShowToast(Lang.T("There is no app to open this."))
	End Try
End Sub

'Landscape page of 1600 x 1130 pixels, the same in every phone, so the sizes here have no dip.
Private Sub DrawCertificate (g As GameInfo) As B4XBitmap
	Dim w As Int = 1600
	Dim h As Int = 1130
	Dim p As B4XView = xui.CreatePanel("")
	p.SetLayoutAnimated(0, 0, 0, w, h)
	Dim cvs As B4XCanvas
	cvs.Initialize(p)
	Dim area As B4XRect
	area.Initialize(0, 0, w, h)
	cvs.DrawRect(area, 0xFFFFFFFF, True, 0)
	Dim edge As B4XRect
	edge.Initialize(0, 0, w, 150) 'ignore
	cvs.DrawRect(edge, Theme.PRIMARY, True, 0)
	Dim border As B4XRect
	border.Initialize(8, 8, w - 8, h - 8) 'ignore
	cvs.DrawRect(border, Theme.PRIMARY, False, 16)
	Dim logo As B4XRect
	logo.Initialize(60, 25, 160, 125) 'ignore
	cvs.DrawBitmap(xui.LoadBitmapResize(File.DirAssets, "abcmoz.png", 192, 192, True), logo)
	Dim unit As Float = 1 / xui.Scale
	cvs.DrawText("ABCMOZ", 185, 97, Kit.FontOf(True, 64 * unit), 0xFFFFFFFF, "LEFT")
	cvs.DrawText(Lang.T("CERTIFICATE"), w / 2, 320, Kit.FontOf(True, 110 * unit), Theme.PRIMARY, "CENTER")
	cvs.DrawText(Lang.T("This certificate is awarded to"), w / 2, 420, Kit.FontOf(False, 44 * unit), 0xFF5F5F6B, "CENTER")
	Dim kid As String = Prefs.GetValue("name", "")
	If kid <> "" Then cvs.DrawText(kid, w / 2, 550, Kit.FontOf(True, 96 * unit), 0xFF26262B, "CENTER")
	cvs.DrawLine(400, 585, w - 400, 585, 0xFFE3E3EC, 4)
	cvs.DrawText(Lang.F("for finishing every level of {1}", Lang.T(g.Title)), w / 2, 670, Kit.FontOf(False, 44 * unit), 0xFF26262B, "CENTER")
	Dim picture As B4XRect
	picture.Initialize(w / 2 - 110, 720, w / 2 + 110, 940) 'ignore
	cvs.DrawBitmap(Kit.PictureBitmap("g_" & g.Id, 288), picture)
	cvs.DrawText(DateTime.Date(DateTime.Now), 80, h - 70, Kit.FontOf(False, 38 * unit), 0xFF5F5F6B, "LEFT")
	cvs.DrawText("Abdul Cadre  ·  abdullcadre.github.io", w - 80, h - 70, Kit.FontOf(False, 38 * unit), 0xFF5F5F6B, "RIGHT")
	cvs.Invalidate
	Dim result As B4XBitmap = cvs.CreateBitmap
	cvs.Release
	Return result
End Sub

Private Sub Go_Back (Value As Object)
	B4XPages.ClosePage(Me)
End Sub
