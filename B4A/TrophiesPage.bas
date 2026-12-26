B4A=true
Group=Default Group
ModulesStructureVersion=1
Type=Class
Version=14.2
@EndOfDesignText@
'Trophies: one sticker for each eight stars and a certificate for each complete game.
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

Private Sub B4XPage_Appear
	Kit.SetRoot(Root)
	Kit.PaintBars
	Dim host As B4XView = Kit.CreatePage(Me, Lang.T("Trophies"))
	Dim w As Int = Root.Width - 32dip
	Dim stickers As List = LearnItems.IdsOf("animals")
	stickers.AddAll(LearnItems.IdsOf("fruits"))
	Dim total As Int = Progress.TotalStars
	Dim owned As Int = Min(stickers.Size, Floor(total / Progress.STARS_PER_STICKER))
	Dim columns As Int = Max(5, Floor(w / 72dip))
	Dim side As Int = (w - 24dip) / columns
	Dim stickersH As Int = 108dip + Ceil(stickers.Size / columns) * side + 12dip

	Dim complete As List
	complete.Initialize
	For Each g As GameInfo In Games.WithLevels
		If Progress.LevelsDone(g.Id, g.Levels) = g.Levels Then complete.Add(g)
	Next
	Dim listH As Int = 60dip + Max(1, complete.Size) * 68dip + 8dip
	Dim content As B4XView = Kit.AddScroll(host, 16dip + listH + 16dip + stickersH + 16dip)
	Kit.SlideIn(content, 56dip, 0, 0)

	Dim c As B4XView = Kit.CreateCard(Theme.Surface, Theme.Line, 16dip)
	content.AddView(c, 16dip, 16dip, w, listH)
	c.AddView(Kit.CreateLabel(Lang.T("Certificates"), 19, Theme.TextMain, True, "CENTER", "LEFT"), 20dip, 14dip, w - 40dip, 34dip)
	If complete.Size = 0 Then
		c.AddView(Kit.CreateIcon(Theme.IC_AWARD, Theme.ROW_GREY, 30dip), 20dip, 72dip, 30dip, 30dip)
		c.AddView(Kit.CreateLabel(Lang.T("Finish every level of a game to get its certificate."), 15, Theme.TextMuted, False, "CENTER", "LEFT"), 66dip, 60dip, w - 84dip, 56dip)
	End If
	For i = 0 To complete.Size - 1
		Dim done As GameInfo = complete.Get(i)
		Dim row As B4XView = Kit.CreateClickable(Me, "Ask_Share", done, Theme.Surface, Theme.SurfaceHover, Theme.CLEAR, 12dip)
		c.AddView(row, 8dip, 60dip + i * 68dip, w - 16dip, 64dip)
		row.AddView(Kit.CreatePicture("g_" & done.Id, 48dip), 12dip, 8dip, 48dip, 48dip)
		row.AddView(Kit.CreateLabel(Lang.T(done.Title), 17, Theme.TextMain, True, "CENTER", "LEFT"), 74dip, 0, w - 150dip, 64dip)
		row.AddView(Kit.CreateIcon(Theme.IC_SHARE, Theme.RowAccent, 22dip), w - 56dip, 21dip, 22dip, 22dip)
	Next

	Dim s As B4XView = Kit.CreateCard(Theme.Surface, Theme.Line, 16dip)
	content.AddView(s, 16dip, 32dip + listH, w, stickersH)
	s.AddView(Kit.CreateLabel(Lang.T("Stickers"), 19, Theme.TextMain, True, "CENTER", "LEFT"), 20dip, 14dip, w - 120dip, 34dip)
	s.AddView(Kit.CreateLabel(owned & " / " & stickers.Size, 16, Theme.TextMuted, True, "CENTER", "RIGHT"), w - 100dip, 14dip, 80dip, 34dip)
	Dim missing As Int = Progress.STARS_PER_STICKER - (total Mod Progress.STARS_PER_STICKER)
	Dim info As String = Lang.F("{1} stars to the next sticker.", missing)
	If missing = 1 Then info = Lang.T("One star to the next sticker.")
	If owned = stickers.Size Then info = Lang.T("You have them all!")
	s.AddView(Kit.CreateLabel(info, 14, Theme.TextMuted, False, "CENTER", "LEFT"), 20dip, 50dip, w - 40dip, 28dip)
	For i = 0 To stickers.Size - 1
		Dim id As String = stickers.Get(i)
		Dim cell As B4XView = Kit.CreatePanel(Theme.CLEAR)
		s.AddView(cell, 12dip + (i Mod columns) * side, 92dip + Floor(i / columns) * side, side, side)
		If i < owned Then
			Kit.AddPicture(cell, id, side - 14dip)
			Kit.PopIn(cell, 120 + i * 18)
		Else
			Dim hidden As B4XView = Kit.CreateCard(Theme.SurfaceSoft, Theme.Line, side / 2)
			cell.AddView(hidden, 8dip, 8dip, side - 16dip, side - 16dip)
			hidden.AddView(Kit.CreateIcon(Theme.IC_LOCK, Theme.ROW_GREY, 18dip), (side - 34dip) / 2, (side - 34dip) / 2, 18dip, 18dip)
		End If
	Next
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

'Landscape page of 1600 x 1130 pixels.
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
	edge.Initialize(0, 0, w, 150)
	cvs.DrawRect(edge, Theme.PRIMARY, True, 0)
	Dim border As B4XRect
	border.Initialize(8, 8, w - 8, h - 8)
	cvs.DrawRect(border, Theme.PRIMARY, False, 16)
	Dim logo As B4XRect
	logo.Initialize(60, 25, 160, 125)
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
	picture.Initialize(w / 2 - 110, 720, w / 2 + 110, 940)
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
