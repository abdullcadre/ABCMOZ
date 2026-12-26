B4A=true
Group=Default Group
ModulesStructureVersion=1
Type=Class
Version=14.2
@EndOfDesignText@
'Free drawing: eight colours, three sizes, eraser and pictures to stamp.
Sub Class_Globals
	Private Root As B4XView
	Private xui As XUI
	Private Main1 As B4XMainPage
	Private Kit As UIKit
	Private Shell As GameShell
	Private Stage As B4XView
	Private cvs As B4XCanvas
	Private CanvasReady As Boolean
	Private Tools As B4XView
	Private ColorIndex As Int
	Private SizeIndex As Int = 1
	Private Erasing As Boolean
	Private Stamp As String
	Private LastX, LastY As Float
	Private Const TOOLS_H As Int = 176dip
End Sub

Public Sub Initialize As Object
	Return Me
End Sub

Private Sub B4XPage_Created (Root1 As B4XView)
	Root = Root1
	Main1 = B4XPages.MainPage
	Kit = Main1.Kit
	Shell.Initialize(Me)
End Sub

Private Sub B4XPage_Appear
	Start_Level
End Sub

Private Sub B4XPage_Disappear
	If CanvasReady Then
		CanvasReady = False
		cvs.Release
	End If
End Sub

Public Sub Start_Level
	Shell.Start(Root, 0)
	Dim body As B4XView = Shell.Body
	Stage = xui.CreatePanel("Stage")
	Stage.Color = 0xFFFFFFFF
	body.AddView(Stage, 0, 0, body.Width, body.Height - TOOLS_H)
	If CanvasReady Then cvs.Release
	cvs.Initialize(Stage)
	CanvasReady = True
	Clean
	Tools = Kit.CreatePanel(Theme.SideBack)
	body.AddView(Tools, 0, body.Height - TOOLS_H, body.Width, TOOLS_H)
	DrawTools
End Sub

Private Sub Clean
	cvs.DrawRect(cvs.TargetRect, 0xFFFFFFFF, True, 0)
	cvs.Invalidate
End Sub

Private Sub DrawTools
	Tools.RemoveAllViews
	Tools.AddView(Kit.CreatePanel(Theme.Line), 0, 0, Tools.Width, 1dip)
	Dim cw As Int = (Tools.Width - 16dip) / 9
	For i = 0 To 8
		Dim color As Int = 0xFF26262B
		If i > 0 Then color = Theme.Bright(i - 1)
		Dim hit As B4XView = Kit.CreateClickable(Me, "Choose_Color", i, Theme.CLEAR, Theme.SurfaceHover, Theme.CLEAR, 12dip)
		Tools.AddView(hit, 8dip + i * cw, 6dip, cw, 52dip)
		Dim side As Int = Min(cw, 52dip) - 8dip
		If i = ColorIndex And Stamp = "" And Erasing = False Then
			side = Min(cw, 52dip) - 1dip
			Dim ring As B4XView = Kit.CreateCard(Theme.SideBack, Theme.TextMain, side / 2)
			hit.AddView(ring, (cw - side) / 2, (52dip - side) / 2, side, side)
			side = side - 8dip
		End If
		hit.AddView(Kit.CreateCard(color, Theme.Line, side / 2), (cw - side) / 2, (52dip - side) / 2, side, side)
	Next
	Dim bw As Int = (Tools.Width - 16dip) / 5
	For i = 0 To 2
		Dim size As Int = 10dip + i * 9dip
		Dim b As B4XView = ToolButton("Choose_Size", i, i = SizeIndex, 8dip + i * bw, bw)
		b.AddView(Kit.CreateCard(Theme.TextMain, Theme.TextMain, size / 2), (bw - 8dip - size) / 2, (46dip - size) / 2, size, size)
	Next
	Dim eraser As B4XView = ToolButton("Choose_Eraser", "", Erasing, 8dip + 3 * bw, bw)
	eraser.AddView(Kit.CreateIcon(Theme.IC_ERASER, IIf(Erasing, Theme.RowAccent, Theme.RowText), 24dip), (bw - 32dip) / 2, 11dip, 24dip, 24dip)
	Kit.Describe(eraser, Lang.T("Eraser"))
	Dim trash As B4XView = ToolButton("Ask_Clean", "", False, 8dip + 4 * bw, bw)
	trash.AddView(Kit.CreateIcon(Theme.IC_TRASH, Theme.RowText, 24dip), (bw - 32dip) / 2, 11dip, 24dip, 24dip)
	Kit.Describe(trash, Lang.T("Clean"))
	Dim stamps() As String = Array As String("star", "sun", "rose", "house", "butterfly", "elephant", "car", "palm")
	Dim sw As Int = (Tools.Width - 16dip) / stamps.Length
	For i = 0 To stamps.Length - 1
		Dim chosen As Boolean = Stamp = stamps(i)
		Dim s As B4XView = Kit.CreateClickable(Me, "Choose_Stamp", stamps(i), IIf(chosen, Theme.AccentSoft, Theme.CLEAR), Theme.SurfaceHover, Theme.CLEAR, 10dip)
		Tools.AddView(s, 8dip + i * sw, 118dip, sw, 52dip)
		Kit.AddPicture(s, stamps(i), Min(sw, 52dip) - 8dip)
	Next
End Sub

Private Sub ToolButton (Action As String, Value As Object, Active As Boolean, Left As Int, Width As Int) As B4XView
	Dim back As Int = Theme.SurfaceSoft
	Dim border As Int = Theme.CLEAR
	If Active Then
		back = Theme.AccentSoft
		border = Theme.Accent
	End If
	Dim b As B4XView = Kit.CreateClickable(Me, Action, Value, back, Theme.SurfaceHover, border, 12dip)
	Tools.AddView(b, Left + 4dip, 64dip, Width - 8dip, 46dip)
	Return b
End Sub

Private Sub Choose_Color (Value As Object)
	ColorIndex = Value
	Stamp = ""
	Erasing = False
	DrawTools
End Sub

Private Sub Choose_Size (Value As Object)
	SizeIndex = Value
	DrawTools
End Sub

Private Sub Choose_Eraser (Value As Object)
	Erasing = True
	Stamp = ""
	DrawTools
End Sub

Private Sub Choose_Stamp (Value As Object)
	Stamp = Value
	Erasing = False
	DrawTools
End Sub

Private Sub Ask_Clean (Value As Object)
	Kit.Ask(Theme.IC_TRASH, Lang.T("Clean"), Lang.T("Do you want to delete the drawing?"), Lang.T("Yes"), Lang.T("No"), "", Me, "Clean_Now", "")
End Sub

Private Sub Clean_Now (Choice As Object)
	Dim m As Map = Choice
	If m.Get("yes") = False Then Return
	Sounds.Play("flip")
	Clean
End Sub

Private Sub Stage_Touch (Action As Int, X As Float, Y As Float)
	If CanvasReady = False Or Action = Stage.TOUCH_ACTION_UP Then Return
	If Stamp <> "" Then
		If Action <> Stage.TOUCH_ACTION_DOWN Then Return
		Dim side As Int = 56dip + SizeIndex * 32dip
		Dim r As B4XRect
		r.Initialize(X - side / 2, Y - side / 2, X + side / 2, Y + side / 2)
		cvs.DrawBitmap(Kit.PictureBitmap(Stamp, 120dip), r)
		cvs.Invalidate
		Sounds.Play("pop")
		Return
	End If
	Dim width As Float = 6dip + SizeIndex * 9dip
	Dim color As Int = 0xFF26262B
	If ColorIndex > 0 Then color = Theme.Bright(ColorIndex - 1)
	If Erasing Then
		color = 0xFFFFFFFF
		width = width * 2
	End If
	If Action = Stage.TOUCH_ACTION_MOVE Then cvs.DrawLine(LastX, LastY, X, Y, color, width)
	cvs.DrawCircle(X, Y, width / 2, color, True, 0)
	LastX = X
	LastY = Y
	cvs.Invalidate
End Sub
