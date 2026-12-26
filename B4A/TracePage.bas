B4A=true
Group=Default Group
ModulesStructureVersion=1
Type=Class
Version=14.2
@EndOfDesignText@
'Letters and numbers: the finger follows the dots, one stroke at a time.
'strokes.txt has the path of each sign, in a box of 100 x 100.
Sub Class_Globals
	Private Root As B4XView
	Private xui As XUI
	Private Main1 As B4XMainPage
	Private Kit As UIKit
	Private Shell As GameShell
	Private Signs As Map
	Type TracePoint (X As Float, Y As Float)
	Private Strokes As List 'each one is a list of TracePoint
	Private Stage As B4XView
	Private cvs As B4XCanvas
	Private CanvasReady As Boolean
	Private StrokeIndex As Int
	Private PointIndex As Int
	Private Following As Boolean
	Private Finished As Boolean
	Private Slips As Int
	Private Rounds As Int
	Private RoundNumber As Int
	Private Thick As Float
	Private Const ROUNDS_TO_DO As Int = 2
End Sub

Public Sub Initialize As Object
	Return Me
End Sub

Private Sub B4XPage_Created (Root1 As B4XView)
	Root = Root1
	Main1 = B4XPages.MainPage
	Kit = Main1.Kit
	Shell.Initialize(Me)
	Signs.Initialize
	For Each row As String In File.ReadList(File.DirAssets, "strokes.txt")
		Dim p As Int = row.IndexOf("|")
		If p > 0 Then Signs.Put(row.SubString2(0, p), row.SubString(p + 1))
	Next
End Sub

Private Sub B4XPage_Appear
	Start_Level
End Sub

Private Sub B4XPage_Disappear
	RoundNumber = RoundNumber + 1
	Sounds.Hush
	FreeCanvas
End Sub

Private Sub FreeCanvas
	If CanvasReady Then
		CanvasReady = False
		cvs.Release
	End If
End Sub

Private Sub SignText As String
	Dim g As GameInfo = Main1.CurrentGame
	If g.Id = "letters" Then Return Chr(64 + Main1.CurrentLevel)
	Return Main1.CurrentLevel - 1
End Sub

Public Sub Start_Level
	RoundNumber = RoundNumber + 1
	Slips = 0
	Rounds = 0
	Shell.Start(Root, ROUNDS_TO_DO)
	Dim body As B4XView = Shell.Body
	Dim sign As String = SignText
	Dim top As Int = Shell.ShowPrompt(Lang.F("Follow the dots: {1}", sign), sign)
	Dim helperH As Int = 0
	Dim g As GameInfo = Main1.CurrentGame
	If g.Id = "letters" Then
		helperH = 104dip
		ShowWord(body, sign, body.Height - helperH - 8dip, helperH)
	End If
	Dim side As Int = Min(body.Width - 32dip, body.Height - top - helperH - 24dip)
	Stage = xui.CreatePanel("Stage")
	Stage.SetColorAndBorder(Theme.Surface, 1dip, Theme.Line, 20dip)
	Dim high As Int = Min(body.Height - top - helperH - 24dip, side * 1.25)
	body.AddView(Stage, (body.Width - side) / 2, top + (body.Height - top - helperH - 16dip - high) / 2 + 4dip, side, high)
	FreeCanvas
	cvs.Initialize(Stage)
	CanvasReady = True
	ReadStrokes(sign)
	StartDrawing
End Sub

'A word that starts with the letter, in the current language.
Private Sub ShowWord (Body As B4XView, Letter As String, Top As Int, Height As Int)
	For Each category As String In Array As String("animals", "fruits", "things")
		For Each id As String In LearnItems.IdsOf(category)
			Dim name As String = LearnItems.NameOf(id)
			If LearnItems.PlainLetter(name.SubString2(0, 1)) = Letter Then
				Dim card As B4XView = Kit.CreateClickable(Me, "Say_Word", name, Theme.Surface, Theme.SurfaceHover, Theme.Line, 16dip)
				Body.AddView(card, 16dip, Top, Body.Width - 32dip, Height)
				card.AddView(Kit.CreatePicture(id, Height - 20dip), 16dip, 10dip, Height - 20dip, Height - 20dip)
				card.AddView(Kit.CreateLabel(name.ToUpperCase, 30, Theme.TextMain, True, "CENTER", "LEFT"), Height + 12dip, 0, Body.Width - 56dip - Height, Height)
				Return
			End If
		Next
	Next
End Sub

Private Sub Say_Word (Value As Object)
	Sounds.Speak(Value)
End Sub

'Numbers with two digits are drawn side by side.
Private Sub ReadStrokes (Sign As String)
	Strokes.Initialize
	Dim count As Int = Sign.Length
	Dim size As Float = Min(Stage.Width, Stage.Height) * 0.78
	If count = 2 Then size = Min(Stage.Width * 0.62, Stage.Height * 0.78)
	Thick = size * 0.17
	For n = 0 To count - 1
		Dim left As Float = (Stage.Width - size) / 2
		If count = 2 Then left = Stage.Width / 2 - size * 0.92 + n * size * 0.84
		Dim top As Float = (Stage.Height - size) / 2
		Dim digit As String = Sign.SubString2(n, n + 1)
		Dim parts() As String = Regex.Split(";", Signs.Get(digit))
		For Each part As String In parts
			Dim points As List
			points.Initialize
			For Each pair As String In Regex.Split(" ", part)
				Dim xy() As String = Regex.Split(",", pair)
				Dim tp As TracePoint
				tp.Initialize
				tp.X = left + xy(0) * size / 100
				tp.Y = top + xy(1) * size / 100
				points.Add(tp)
			Next
			Strokes.Add(points)
		Next
	Next
End Sub

Private Sub StartDrawing
	StrokeIndex = 0
	PointIndex = 0
	Following = False
	Finished = False
	DrawAll
End Sub

Private Sub DrawAll
	If CanvasReady = False Then Return
	cvs.ClearRect(cvs.TargetRect)
	For i = 0 To Strokes.Size - 1
		Dim points As List = Strokes.Get(i)
		DrawPath1(points, points.Size - 1, Theme.Line, Thick)
	Next
	For i = 0 To Strokes.Size - 1
		Dim done As List = Strokes.Get(i)
		If i < StrokeIndex Then DrawPath1(done, done.Size - 1, Theme.PRIMARY, Thick)
		If i = StrokeIndex And PointIndex > 0 Then DrawPath1(done, PointIndex, Theme.PRIMARY, Thick)
	Next
	If Finished = False Then
		Dim now As List = Strokes.Get(StrokeIndex)
		For i = PointIndex + 2 To now.Size - 1 Step 2
			Dim dot As TracePoint = now.Get(i)
			cvs.DrawCircle(dot.X, dot.Y, Thick * 0.1, Theme.TextMuted, True, 0)
		Next
		Dim here As TracePoint = now.Get(PointIndex)
		cvs.DrawCircle(here.X, here.Y, Thick * 0.62, Theme.GOLD, True, 0)
		cvs.DrawCircle(here.X, here.Y, Thick * 0.62, 0xFFFFFFFF, False, 3dip)
		Dim ahead As TracePoint = now.Get(Min(now.Size - 1, PointIndex + 2))
		DrawArrow(here, ahead)
	End If
	cvs.Invalidate
End Sub

Private Sub DrawPath1 (Points As List, Last As Int, Color As Int, Width As Float)
	Dim a As TracePoint = Points.Get(0)
	cvs.DrawCircle(a.X, a.Y, Width / 2, Color, True, 0)
	For i = 1 To Last
		Dim b As TracePoint = Points.Get(i)
		cvs.DrawLine(a.X, a.Y, b.X, b.Y, Color, Width)
		cvs.DrawCircle(b.X, b.Y, Width / 2, Color, True, 0)
		a = b
	Next
End Sub

'Small arrow inside the yellow circle, in the direction to follow.
Private Sub DrawArrow (Here As TracePoint, Ahead As TracePoint)
	Dim dx As Float = Ahead.X - Here.X
	Dim dy As Float = Ahead.Y - Here.Y
	Dim size As Float = Sqrt(dx * dx + dy * dy)
	If size = 0 Then Return
	dx = dx / size
	dy = dy / size
	Dim r As Float = Thick * 0.34
	Dim tipX As Float = Here.X + dx * r
	Dim tipY As Float = Here.Y + dy * r
	Dim ink As Int = 0xFF26262B
	cvs.DrawLine(Here.X - dx * r, Here.Y - dy * r, tipX, tipY, ink, 3dip)
	cvs.DrawLine(tipX, tipY, tipX - (dx + dy) * r * 0.7, tipY - (dy - dx) * r * 0.7, ink, 3dip)
	cvs.DrawLine(tipX, tipY, tipX - (dx - dy) * r * 0.7, tipY - (dy + dx) * r * 0.7, ink, 3dip)
End Sub

Private Sub DistanceTo (P As TracePoint, X As Float, Y As Float) As Float
	Return Sqrt((P.X - X) * (P.X - X) + (P.Y - Y) * (P.Y - Y))
End Sub

Private Sub Stage_Touch (Action As Int, X As Float, Y As Float)
	If Finished Then Return
	Dim points As List = Strokes.Get(StrokeIndex)
	Select Action
		Case Stage.TOUCH_ACTION_DOWN
			Following = DistanceTo(points.Get(PointIndex), X, Y) < Thick * 1.3
		Case Stage.TOUCH_ACTION_MOVE
			If Following = False Then Return
			Dim moved As Boolean = False
			Dim limit As Int = Min(points.Size - 1, PointIndex + 6)
			For i = limit To PointIndex + 1 Step -1
				If DistanceTo(points.Get(i), X, Y) < Thick * 0.7 Then
					PointIndex = i
					moved = True
					Exit
				End If
			Next
			If PointIndex >= points.Size - 1 Then
				StrokeDone
			Else If moved Then
				DrawAll
			Else If DistanceTo(points.Get(PointIndex), X, Y) > Thick * 2 Then
				Following = False
				Slips = Slips + 1
				Sounds.Play("flip")
			End If
		Case Stage.TOUCH_ACTION_UP
			Following = False
	End Select
End Sub

Private Sub StrokeDone
	Following = False
	StrokeIndex = StrokeIndex + 1
	PointIndex = 0
	If StrokeIndex < Strokes.Size Then
		Sounds.Play("tap")
		DrawAll
		Return
	End If
	Finished = True
	DrawAll
	Shell.GoodAnswer
	Sounds.Speak(SignText)
	Rounds = Rounds + 1
	Dim mine As Int = RoundNumber
	Sleep(1000)
	If mine <> RoundNumber Then Return
	If Rounds < ROUNDS_TO_DO Then
		StartDrawing
	Else
		Dim stars As Int = 3
		If Slips > 3 Then stars = 2
		If Slips > 8 Then stars = 1
		Shell.Finish(stars)
	End If
End Sub
