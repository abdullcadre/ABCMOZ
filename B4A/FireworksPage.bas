B4A=true
Group=Default Group
ModulesStructureVersion=1
Type=Class
Version=14.2
@EndOfDesignText@
'Fireworks: each touch sends one up. They also go up by themselves when nobody touches.
Sub Class_Globals
	Private Root As B4XView
	Private xui As XUI
	Private Main1 As B4XMainPage
	Private Kit As UIKit
	Private Shell As GameShell
	Type Spark (X As Float, Y As Float, SpeedX As Float, SpeedY As Float, Color As Int, Life As Int, Aim As Float)
	Private Sparks As List
	Private Stage As B4XView
	Private cvs As B4XCanvas
	Private CanvasReady As Boolean
	Private Clock As Timer
	Private Quiet As Int 'frames since the last touch
	Private Const MAX_SPARKS As Int = 260
End Sub

Public Sub Initialize As Object
	Return Me
End Sub

Private Sub B4XPage_Created (Root1 As B4XView)
	Root = Root1
	Main1 = B4XPages.MainPage
	Kit = Main1.Kit
	Shell.Initialize(Me)
	Clock.Initialize("Clock", 33)
End Sub

Private Sub B4XPage_Appear
	Start_Level
End Sub

Private Sub B4XPage_Disappear
	Clock.Enabled = False
	If CanvasReady Then
		CanvasReady = False
		cvs.Release
	End If
End Sub

Private Sub B4XPage_Background
	Clock.Enabled = False
End Sub

Private Sub B4XPage_Foreground
	If CanvasReady Then Clock.Enabled = True
End Sub

Public Sub Start_Level
	Shell.Start(Root, 0)
	Sparks.Initialize
	Quiet = 40
	Dim body As B4XView = Shell.Body
	body.Color = 0xFF0E1330
	Stage = xui.CreatePanel("Stage")
	body.AddView(Stage, 0, 0, body.Width, body.Height)
	If CanvasReady Then cvs.Release
	cvs.Initialize(Stage)
	CanvasReady = True
	Clock.Enabled = True
End Sub

Private Sub Stage_Touch (Action As Int, X As Float, Y As Float)
	If Action = Stage.TOUCH_ACTION_DOWN Then Launch(X, Y)
End Sub

'Aim is the height where the rocket opens; ordinary sparks have Aim = -1.
Private Sub Launch (X As Float, Y As Float)
	Quiet = 0
	If Sparks.Size > MAX_SPARKS Then Return
	Dim s As Spark
	s.Initialize
	s.X = X
	s.Y = Stage.Height
	s.Aim = Min(Y, Stage.Height * 0.8)
	s.SpeedY = -(Stage.Height - s.Aim) / 16
	s.Life = 40
	s.Color = Theme.Bright(Rnd(0, 8))
	Sparks.Add(s)
	Sounds.Play("whistle")
End Sub

Private Sub Explode (From As Spark)
	Sounds.PlayRate("boom", 0.8 + Rnd(0, 5) * 0.1)
	Dim count As Int = 38
	Dim second As Int = Theme.Bright(Rnd(0, 8))
	For i = 0 To count - 1
		Dim s As Spark
		s.Initialize
		s.X = From.X
		s.Y = From.Y
		Dim force As Float = 2.4dip + Rnd(0, 50) * 0.09dip
		s.SpeedX = CosD(i * 360 / count) * force
		s.SpeedY = SinD(i * 360 / count) * force
		s.Color = From.Color
		If i Mod 2 = 0 Then s.Color = second
		s.Life = Rnd(22, 38)
		s.Aim = -1
		Sparks.Add(s)
	Next
End Sub

Private Sub Clock_Tick
	If CanvasReady = False Then Return
	Quiet = Quiet + 1
	If Quiet > 45 Then Launch(Rnd(40dip, Stage.Width - 40dip), Rnd(60dip, Stage.Height / 2))
	cvs.ClearRect(cvs.TargetRect)
	For i = Sparks.Size - 1 To 0 Step -1
		Dim s As Spark = Sparks.Get(i)
		Dim oldX As Float = s.X
		Dim oldY As Float = s.Y
		s.X = s.X + s.SpeedX
		s.Y = s.Y + s.SpeedY
		s.Life = s.Life - 1
		If s.Aim >= 0 Then
			cvs.DrawLine(oldX, oldY - s.SpeedY, s.X, s.Y, s.Color, 4dip)
			If s.Y <= s.Aim Or s.Life <= 0 Then
				Sparks.RemoveAt(i)
				Explode(s)
			End If
		Else
			s.SpeedY = s.SpeedY + 0.12dip
			s.SpeedX = s.SpeedX * 0.97
			cvs.DrawLine(oldX - s.SpeedX * 1.6, oldY - s.SpeedY * 1.6, s.X, s.Y, s.Color, Max(1.5dip, s.Life * 0.2dip))
			If s.Life <= 0 Then Sparks.RemoveAt(i)
		End If
	Next
	cvs.Invalidate
End Sub
