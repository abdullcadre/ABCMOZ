B4A=true
Group=Default Group
ModulesStructureVersion=1
Type=Class
Version=14.2
@EndOfDesignText@
'Games with moving pictures: letter balloons, catch the fruit and catch the mouse have levels;
'pop the balloons and bubbles are free. Each picture is a panel that answers to its own finger.
Sub Class_Globals
	Private Root As B4XView
	Private xui As XUI
	Private Main1 As B4XMainPage
	Private Kit As UIKit
	Private Shell As GameShell
	Type Sprite (Face As B4XView, X As Float, Y As Float, Size As Int, Tall As Int, SpeedX As Float, SpeedY As Float, Value As String, Life As Int, Popped As Boolean)
	Private Sprites As List
	Private Stage As B4XView
	Private Clock As Timer
	Private Running As Boolean
	Private Mode As String
	Private Level As Int
	Private Wait1 As Int 'frames until the next picture
	Private Frame As Int
	Private Hits As Int
	Private Goal As Int
	Private Wanted As String
	Private Basket As B4XView
	Private BasketX As Float
	Private lblCount As B4XView
	Private Holes As List
	Private RoundNumber As Int
	Private Const FRAME_MS As Int = 33
End Sub

Public Sub Initialize As Object
	Return Me
End Sub

Private Sub B4XPage_Created (Root1 As B4XView)
	Root = Root1
	Main1 = B4XPages.MainPage
	Kit = Main1.Kit
	Shell.Initialize(Me)
	Clock.Initialize("Clock", FRAME_MS)
End Sub

Private Sub B4XPage_Appear
	Start_Level
End Sub

Private Sub B4XPage_Disappear
	RoundNumber = RoundNumber + 1
	Running = False
	Clock.Enabled = False
	Sounds.Hush
End Sub

Private Sub B4XPage_Background
	Clock.Enabled = False
End Sub

Private Sub B4XPage_Foreground
	If Running Then Clock.Enabled = True
End Sub

Public Sub Start_Level
	RoundNumber = RoundNumber + 1
	Dim g As GameInfo = Main1.CurrentGame
	Mode = g.Id
	Level = Main1.CurrentLevel
	Hits = 0
	Frame = 0
	Wait1 = 0
	Goal = 0
	If g.Levels > 0 Then Goal = 8
	Sprites.Initialize
	Shell.Start(Root, Goal)
	Dim body As B4XView = Shell.Body
	Dim top As Int = 0
	Select Mode
		Case "letterballoons"
			top = Shell.ShowPrompt("", "")
			NewLetter
		Case "catch"
			top = Shell.ShowPrompt("", "")
			NewFruit
		Case "whack"
			Dim text As String = Lang.T("Tap the mouse")
			If Level > 3 Then text = Lang.T("Tap the mouse, not the cat")
			top = Shell.ShowPrompt(text, text)
	End Select
	Stage = xui.CreatePanel("Stage")
	body.AddView(Stage, 0, top, body.Width, body.Height - top)
	Stage.Color = SkyColor
	Dim jo As JavaObject = Stage
	jo.RunMethod("setClipChildren", Array(True))
	If Mode = "catch" Then
		Dim size As Int = 104dip
		Basket = Kit.CreatePicture("basket", size)
		BasketX = Stage.Width / 2
		Stage.AddView(Basket, BasketX - size / 2, Stage.Height - size - 8dip, size, size)
	End If
	If Mode = "whack" Then DrawHoles
	If Goal = 0 Then
		lblCount = Kit.CreateLabel("0", 26, IIf(Theme.Dark, Theme.WHITE, 0xFF26262B), True, "CENTER", "RIGHT")
		Stage.AddView(lblCount, Stage.Width - 136dip, 8dip, 120dip, 40dip)
	End If
	Running = True
	Clock.Enabled = True
End Sub

Private Sub SkyColor As Int
	If Mode = "whack" Then
		If Theme.Dark Then Return 0xFF23331F
		Return 0xFFCDE8B5
	End If
	If Theme.Dark Then Return 0xFF1B2A3A
	Return 0xFFDDF1FF
End Sub

Private Sub NewLetter
	Dim before As String = Wanted
	Do While Wanted = before
		If Level Mod 3 = 0 Then
			Wanted = Rnd(0, 10)
		Else
			Wanted = Chr(Rnd(65, 91))
		End If
	Loop
	Shell.ChangePrompt(Lang.F("Pop: {1}", Wanted), Wanted)
End Sub

'The first three levels accept any fruit.
Private Sub NewFruit
	Wanted = ""
	If Level > 3 Then
		Wanted = LearnItems.PickSome(LearnItems.IdsOf("fruits"), 8, "mafura").Get(0)
		Shell.ChangePrompt(Lang.F("Catch only: {1}", LearnItems.NameOf(Wanted)), LearnItems.NameOf(Wanted))
	Else
		Shell.ChangePrompt(Lang.T("Move the basket and catch the fruit"), Lang.T("Move the basket and catch the fruit"))
	End If
End Sub

#Region Movement
Private Sub Clock_Tick
	If Running = False Then Return
	Frame = Frame + 1
	Wait1 = Wait1 - 1
	If Wait1 <= 0 Then
		Select Mode
			Case "catch"
				AddFruit
			Case "whack"
				AddMouse
			Case "bubbles"
				AddBubble
			Case Else
				AddBalloon
		End Select
	End If
	For i = Sprites.Size - 1 To 0 Step -1
		Dim s As Sprite = Sprites.Get(i)
		MoveSprite(s)
		If Running = False Then Return
		If s.Life <= 0 Then
			s.Face.RemoveViewFromParent
			Sprites.RemoveAt(i)
		End If
	Next
End Sub

Private Sub MoveSprite (s As Sprite)
	If Mode = "whack" Or s.Popped Then
		s.Life = s.Life - 1
		Return
	End If
	s.Y = s.Y + s.SpeedY
	s.X = s.X + s.SpeedX
	If Mode <> "catch" Then s.X = s.X + SinD(Frame * 4 + s.Size) * 0.6dip
	s.Face.SetLayoutAnimated(0, s.X, s.Y, s.Size, s.Tall)
	If s.SpeedY < 0 And s.Y < -s.Tall Then s.Life = 0
	If Mode = "catch" Then
		Dim line As Float = Stage.Height - 90dip
		Dim reach As Int = 58dip
		If Wanted <> "" And s.Value <> Wanted Then reach = 40dip
		If s.Y + s.Size > line And s.Y < line And Abs(s.X + s.Size / 2 - BasketX) < reach Then
			CaughtFruit(s)
		Else If s.Y > Stage.Height Then
			s.Life = 0
		End If
	End If
End Sub

Private Sub NewSprite (Size As Int, Tall As Int, X As Float, Y As Float, Value As String) As Sprite
	Dim s As Sprite
	s.Initialize
	s.Size = Size
	s.Tall = Tall
	s.X = X
	s.Y = Y
	s.Value = Value
	s.Life = 1
	s.Face = xui.CreatePanel("Face")
	s.Face.Color = Theme.CLEAR
	s.Face.Tag = s
	Stage.AddView(s.Face, X, Y, Size, Tall)
	Sprites.Add(s)
	Return s
End Sub

Private Sub AddBalloon
	Dim size As Int = Rnd(84dip, 116dip)
	If Mode = "letterballoons" Then size = 96dip
	Dim tall As Int = size * 1.3
	Dim s As Sprite = NewSprite(size, tall, Rnd(4dip, Max(5dip, Stage.Width - size - 4dip)), Stage.Height, "")
	Dim name As String = "balloon" & Rnd(1, 7)
	s.Face.AddView(Kit.ShowBitmap(BalloonBitmap(name, size)), 0, 0, size, tall)
	s.SpeedY = -(1.8dip + Rnd(0, 12) * 0.1dip)
	Wait1 = 17
	If Mode = "letterballoons" Then
		s.SpeedY = -(1.5dip + Level * 0.16dip)
		Wait1 = 30 - Level
		If Rnd(0, 100) < 38 Then
			s.Value = Wanted
		Else If Level Mod 3 = 0 Then
			s.Value = Rnd(0, 10)
		Else
			s.Value = Chr(Rnd(65, 91))
		End If
		s.Face.AddView(Kit.CreateLabel(s.Value, 38, Theme.WHITE, True, "CENTER", "CENTER"), 0, 0, size, size * 0.96)
	End If
End Sub

Private Sub BalloonBitmap (Name As String, Size As Int) As B4XBitmap
	Return xui.LoadBitmapResize(File.DirAssets, Name & ".png", Size, Size * 1.3, True)
End Sub

'Soap bubbles with an animal or a fruit inside, which says its name.
Private Sub AddBubble
	Dim size As Int = Rnd(92dip, 132dip)
	Dim group As List = LearnItems.IdsOf("animals")
	If Rnd(0, 3) = 0 Then group = LearnItems.IdsOf("things")
	Dim id As String = group.Get(Rnd(0, group.Size))
	Dim s As Sprite = NewSprite(size, size, Rnd(4dip, Max(5dip, Stage.Width - size - 4dip)), Stage.Height, id)
	Kit.AddPicture(s.Face, id, size * 0.5)
	s.Face.AddView(Kit.CreatePicture("soap", 132dip), 0, 0, size, size)
	s.SpeedY = -(1.2dip + Rnd(0, 10) * 0.1dip)
	Wait1 = 26
End Sub

Private Sub AddFruit
	Dim fruits As List = LearnItems.IdsOf("fruits")
	Dim id As String = fruits.Get(Rnd(0, 12))
	If Wanted <> "" And Rnd(0, 100) < 45 Then id = Wanted
	If id = "mafura" Then id = "mango"
	Dim size As Int = 64dip
	Dim s As Sprite = NewSprite(size, size, Rnd(8dip, Stage.Width - size - 8dip), -size, id)
	Kit.AddPicture(s.Face, id, size)
	s.SpeedY = 2.4dip + Level * 0.35dip
	Wait1 = 34 - Level
	Basket.BringToFront
End Sub

Private Sub CaughtFruit (s As Sprite)
	s.Life = 0
	If Wanted = "" Or s.Value = Wanted Then
		Sounds.Play("pop")
		OneMoreHit
	Else
		Shell.BadAnswer
	End If
End Sub
#End Region

#Region Catch the mouse
Private Sub DrawHoles
	Holes.Initialize
	Dim columns As Int = 3
	Dim rows As Int = 3
	If Level < 3 Then columns = 2
	Dim w As Int = Stage.Width / columns
	Dim h As Int = Stage.Height / rows
	Dim side As Int = Min(w, h) * 0.86
	For i = 0 To columns * rows - 1
		Dim hole As B4XView = xui.CreatePanel("")
		Stage.AddView(hole, (i Mod columns) * w + (w - side) / 2, Floor(i / columns) * h + (h - side) / 2, side, side)
		hole.Color = Theme.CLEAR
		hole.AddView(Kit.CreatePicture("hole", side), 0, 0, side, side)
		Holes.Add(hole)
	Next
End Sub

Private Sub AddMouse
	Dim index As Int = Rnd(0, Holes.Size)
	Wait1 = Max(12, 34 - Level * 2)
	For Each other As Sprite In Sprites
		If other.SpeedX = index Then Return 'that hole is busy
	Next
	Dim hole As B4XView = Holes.Get(index)
	Dim size As Int = hole.Width * 0.72
	Dim id As String = "mouse"
	If Level > 3 And Rnd(0, 100) < 15 + Level * 2 Then id = "cat"
	Dim s As Sprite = NewSprite(size, size, hole.Left + (hole.Width - size) / 2, hole.Top + hole.Height * 0.02, id)
	s.SpeedX = index
	s.Life = Max(22, 62 - Level * 4)
	Kit.AddPicture(s.Face, id, size)
End Sub
#End Region

#Region Fingers
Private Sub Face_Touch (Action As Int, X As Float, Y As Float)
	Dim face As B4XView = Sender
	If Action <> face.TOUCH_ACTION_DOWN Or Running = False Then Return
	Dim s As Sprite = face.Tag
	If s.Popped Then Return
	Select Mode
		Case "letterballoons"
			If s.Value = Wanted Then
				PopSprite(s)
				OneMoreHit
				If Running And Hits Mod 2 = 0 Then NewLetter
			Else
				Shell.BadAnswer
				face.Alpha = 0.45
			End If
		Case "whack"
			If s.Value = "mouse" Then
				PopSprite(s)
				OneMoreHit
			Else
				Shell.BadAnswer
				s.Popped = True
				s.Life = 3
			End If
		Case "bubbles"
			PopSprite(s)
			Sounds.Speak(LearnItems.NameOf(s.Value))
			CountFree
		Case "balloons"
			PopSprite(s)
			CountFree
			If Hits Mod 10 = 0 Then Sounds.Play("star")
	End Select
End Sub

Private Sub PopSprite (s As Sprite)
	Sounds.PlayRate("pop", 0.8 + Rnd(0, 7) * 0.1)
	s.Popped = True
	s.Life = 5
	s.Face.RemoveAllViews
	Dim side As Int = s.Size * 0.6
	s.Face.AddView(Kit.CreatePicture("star", 96dip), (s.Size - side) / 2, (s.Size - side) / 2, side, side)
End Sub

Private Sub CountFree
	Hits = Hits + 1
	lblCount.Text = Hits
	lblCount.BringToFront
End Sub

Private Sub Stage_Touch (Action As Int, X As Float, Y As Float)
	If Mode <> "catch" Or Running = False Then Return
	BasketX = Max(52dip, Min(Stage.Width - 52dip, X))
	Basket.Left = BasketX - 52dip
End Sub

Private Sub OneMoreHit
	Hits = Hits + 1
	Shell.StepDone
	If Hits < Goal Then Return
	Running = False
	Clock.Enabled = False
	Dim mine As Int = RoundNumber
	Sleep(500)
	If mine <> RoundNumber Then Return
	Dim stars As Int = Shell.StarsFromMistakes
	If Mode = "catch" Then
		'some fruit falls in the basket by itself, so a few mistakes are normal
		stars = 1
		If Shell.Mistakes <= 5 Then stars = 2
		If Shell.Mistakes <= 2 Then stars = 3
	End If
	Shell.Finish(stars)
End Sub
#End Region
