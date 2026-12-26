B4A=true
Group=Default Group
ModulesStructureVersion=1
Type=Class
Version=14.2
@EndOfDesignText@
'Maze: take the mouse to the cheese with the finger. A new maze every time.
Sub Class_Globals
	Private Root As B4XView
	Private xui As XUI
	Private Main1 As B4XMainPage
	Private Kit As UIKit
	Private Shell As GameShell
	Private Stage As B4XView
	Private Mouse As B4XView
	Private cvs As B4XCanvas
	Private CanvasReady As Boolean
	Private Columns, Rows As Int
	Private Cell As Float
	Private MazeLeft, MazeTop As Float
	Private WallRight(,) As Boolean
	Private WallDown(,) As Boolean
	Private MouseX, MouseY As Int
	Private Steps As Int
	Private Shortest As Int
	Private Locked As Boolean
	Private RoundNumber As Int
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

Public Sub Start_Level
	RoundNumber = RoundNumber + 1
	Locked = False
	Steps = 0
	MouseX = 0
	MouseY = 0
	Shell.Start(Root, 0)
	Dim body As B4XView = Shell.Body
	Dim top As Int = Shell.ShowPrompt(Lang.T("Take the mouse to the cheese"), Lang.T("Take the mouse to the cheese"))
	Stage = xui.CreatePanel("Stage")
	Stage.SetColorAndBorder(Theme.Surface, 1dip, Theme.Line, 20dip)
	body.AddView(Stage, 16dip, top + 4dip, body.Width - 32dip, body.Height - top - 20dip)
	Columns = 3 + Floor((Main1.CurrentLevel + 1) * 0.8)
	Cell = (Stage.Width - 28dip) / Columns
	Rows = Max(3, Min(Floor((Stage.Height - 28dip) / Cell), Columns + 4))
	MazeLeft = (Stage.Width - Columns * Cell) / 2
	MazeTop = (Stage.Height - Rows * Cell) / 2
	Carve
	Shortest = PathLength
	FreeCanvas
	cvs.Initialize(Stage)
	CanvasReady = True
	DrawWalls
	Dim side As Int = Cell * 0.76
	Stage.AddView(Kit.CreatePicture("cheese", side), CellLeft(Columns - 1, side), CellTop(Rows - 1, side), side, side)
	Mouse = Kit.CreatePicture("mouse", side)
	Stage.AddView(Mouse, CellLeft(0, side), CellTop(0, side), side, side)
End Sub

Private Sub CellLeft (X As Int, Side As Int) As Int
	Return MazeLeft + X * Cell + (Cell - Side) / 2
End Sub

Private Sub CellTop (Y As Int, Side As Int) As Int
	Return MazeTop + Y * Cell + (Cell - Side) / 2
End Sub

'Opens a way through every cell, going back when there is no way out.
Private Sub Carve
	Dim right1(Columns, Rows) As Boolean
	Dim down1(Columns, Rows) As Boolean
	Dim seen(Columns, Rows) As Boolean
	For x = 0 To Columns - 1
		For y = 0 To Rows - 1
			right1(x, y) = True
			down1(x, y) = True
		Next
	Next
	Dim stack As List
	stack.Initialize
	stack.Add(0)
	seen(0, 0) = True
	Do While stack.Size > 0
		Dim here As Int = stack.Get(stack.Size - 1)
		Dim cx As Int = here Mod Columns
		Dim cy As Int = Floor(here / Columns)
		Dim ways As List
		ways.Initialize
		If cx > 0 Then
			If seen(cx - 1, cy) = False Then ways.Add(0)
		End If
		If cx < Columns - 1 Then
			If seen(cx + 1, cy) = False Then ways.Add(1)
		End If
		If cy > 0 Then
			If seen(cx, cy - 1) = False Then ways.Add(2)
		End If
		If cy < Rows - 1 Then
			If seen(cx, cy + 1) = False Then ways.Add(3)
		End If
		If ways.Size = 0 Then
			stack.RemoveAt(stack.Size - 1)
		Else
			Dim way As Int = ways.Get(Rnd(0, ways.Size))
			Dim nx As Int = cx
			Dim ny As Int = cy
			Select way
				Case 0
					nx = cx - 1
					right1(nx, cy) = False
				Case 1
					nx = cx + 1
					right1(cx, cy) = False
				Case 2
					ny = cy - 1
					down1(cx, ny) = False
				Case 3
					ny = cy + 1
					down1(cx, cy) = False
			End Select
			seen(nx, ny) = True
			stack.Add(ny * Columns + nx)
		End If
	Loop
	WallRight = right1
	WallDown = down1
End Sub

Private Sub CanGo (X As Int, Y As Int, NewX As Int, NewY As Int) As Boolean
	If NewX < 0 Or NewY < 0 Or NewX >= Columns Or NewY >= Rows Then Return False
	If NewX = X + 1 And NewY = Y Then Return WallRight(X, Y) = False
	If NewX = X - 1 And NewY = Y Then Return WallRight(NewX, Y) = False
	If NewY = Y + 1 And NewX = X Then Return WallDown(X, Y) = False
	If NewY = Y - 1 And NewX = X Then Return WallDown(X, NewY) = False
	Return False
End Sub

'Steps of the shortest way, to give the stars.
Private Sub PathLength As Int
	Dim far(Columns, Rows) As Int
	Dim line1 As List
	line1.Initialize
	line1.Add(0)
	far(0, 0) = 1
	Dim n As Int = 0
	Do While n < line1.Size
		Dim here As Int = line1.Get(n)
		n = n + 1
		Dim cx As Int = here Mod Columns
		Dim cy As Int = Floor(here / Columns)
		For way = 0 To 3
			Dim nx As Int = cx
			Dim ny As Int = cy
			If way = 0 Then nx = cx - 1
			If way = 1 Then nx = cx + 1
			If way = 2 Then ny = cy - 1
			If way = 3 Then ny = cy + 1
			If CanGo(cx, cy, nx, ny) Then
				If far(nx, ny) = 0 Then
					far(nx, ny) = far(cx, cy) + 1
					line1.Add(ny * Columns + nx)
				End If
			End If
		Next
	Loop
	Return far(Columns - 1, Rows - 1) - 1
End Sub

Private Sub DrawWalls
	Dim thick As Float = Max(3dip, Cell * 0.1)
	Dim color As Int = Theme.Accent
	Dim right1 As Float = MazeLeft + Columns * Cell
	Dim bottom As Float = MazeTop + Rows * Cell
	DrawWall(MazeLeft, MazeTop, right1, MazeTop, color, thick)
	DrawWall(MazeLeft, MazeTop, MazeLeft, bottom, color, thick)
	For x = 0 To Columns - 1
		For y = 0 To Rows - 1
			Dim a As Float = MazeLeft + (x + 1) * Cell
			Dim b As Float = MazeTop + (y + 1) * Cell
			If WallRight(x, y) Then DrawWall(a, b - Cell, a, b, color, thick)
			If WallDown(x, y) Then DrawWall(a - Cell, b, a, b, color, thick)
		Next
	Next
	cvs.Invalidate
End Sub

Private Sub DrawWall (X1 As Float, Y1 As Float, X2 As Float, Y2 As Float, Color As Int, Thick As Float)
	cvs.DrawLine(X1, Y1, X2, Y2, Color, Thick)
	cvs.DrawCircle(X1, Y1, Thick / 2, Color, True, 0)
	cvs.DrawCircle(X2, Y2, Thick / 2, Color, True, 0)
End Sub

Private Sub Stage_Touch (Action As Int, X As Float, Y As Float)
	If Locked Or Action = Stage.TOUCH_ACTION_UP Then Return
	'the mouse walks towards the finger, one cell at a time, while there is no wall
	For i = 1 To 4
		Dim dx As Float = X - (MazeLeft + (MouseX + 0.5) * Cell)
		Dim dy As Float = Y - (MazeTop + (MouseY + 0.5) * Cell)
		If Abs(dx) < Cell * 0.55 And Abs(dy) < Cell * 0.55 Then Return
		If Abs(dx) > Cell * 2.5 Or Abs(dy) > Cell * 2.5 Then Return
		Dim sideX As Int = MouseX + IIf(dx > 0, 1, -1)
		Dim sideY As Int = MouseY + IIf(dy > 0, 1, -1)
		If Abs(dx) >= Abs(dy) And CanGo(MouseX, MouseY, sideX, MouseY) Then
			MouseX = sideX
		Else If Abs(dy) > Cell * 0.55 And CanGo(MouseX, MouseY, MouseX, sideY) Then
			MouseY = sideY
		Else If Abs(dx) > Cell * 0.55 And CanGo(MouseX, MouseY, sideX, MouseY) Then
			MouseX = sideX
		Else
			Return
		End If
		Steps = Steps + 1
		cvs.DrawCircle(MazeLeft + (MouseX + 0.5) * Cell, MazeTop + (MouseY + 0.5) * Cell, Cell * 0.07, Theme.GOLD, True, 0)
		cvs.Invalidate
		Dim side As Int = Mouse.Width
		Mouse.SetLayoutAnimated(0, CellLeft(MouseX, side), CellTop(MouseY, side), side, side)
		If MouseX = Columns - 1 And MouseY = Rows - 1 Then
			Arrived
			Return
		End If
	Next
End Sub

Private Sub Arrived
	Locked = True
	Sounds.Play("good")
	Dim mine As Int = RoundNumber
	Sleep(700)
	If mine <> RoundNumber Then Return
	Dim stars As Int = 1
	If Steps <= Shortest * 1.8 + 2 Then stars = 2
	If Steps <= Shortest * 1.25 + 2 Then stars = 3
	Shell.Finish(stars)
End Sub
