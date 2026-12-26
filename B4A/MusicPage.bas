B4A=true
Group=Default Group
ModulesStructureVersion=1
Type=Class
Version=14.2
@EndOfDesignText@
'Timbila and drums, to play freely, and "repeat the music", where the sequence grows with each level.
Sub Class_Globals
	Private Root As B4XView
	Private Main1 As B4XMainPage
	Private Kit As UIKit
	Private Shell As GameShell
	Private xui As XUI
	Private Mode As String
	Private Pads As List
	Private Rates() As Float
	Private Tune As List
	Private Position As Int
	Private Target As Int
	Private Listening As Boolean 'the child is playing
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
	'major scale, from do to do
	Rates = Array As Float(1, 1.1225, 1.2599, 1.3348, 1.4983, 1.6818, 1.8877, 2)
End Sub

Private Sub B4XPage_Appear
	Start_Level
End Sub

Private Sub B4XPage_Disappear
	RoundNumber = RoundNumber + 1
	Sounds.Hush
End Sub

Public Sub Start_Level
	RoundNumber = RoundNumber + 1
	Dim g As GameInfo = Main1.CurrentGame
	Mode = g.Id
	Pads.Initialize
	Listening = True
	Target = 0
	If Mode = "simon" Then Target = 2 + Floor((Main1.CurrentLevel + 1) / 2)
	Shell.Start(Root, Target)
	Dim body As B4XView = Shell.Body
	Select Mode
		Case "marimba"
			DrawMarimba(body)
		Case "drums"
			DrawGrid(body, 0)
		Case "simon"
			DrawGrid(body, Shell.ShowPrompt(Lang.T("Listen, then repeat"), Lang.T("Listen, then repeat")))
			Tune.Initialize
			NextTurn(900)
	End Select
End Sub

'Wooden bars, longer on the left, with the notes written on them.
Private Sub DrawMarimba (Body As B4XView)
	Dim notes() As String = Array As String("Dó", "Ré", "Mi", "Fá", "Sol", "Lá", "Si", "Dó")
	Dim wide As Boolean = Body.Width > Body.Height
	Dim count As Int = Rates.Length
	Dim length As Int = Body.Height - 32dip
	If wide Then length = Body.Width - 32dip
	Dim bar As Int = (length - 8dip * (count - 1)) / count
	For i = 0 To count - 1
		Dim shrink As Float = 1 - i * 0.055
		Dim pad As B4XView = NewPad(i, Theme.Bright(i))
		If wide Then
			Dim tall As Int = (Body.Height - 32dip) * shrink
			Body.AddView(pad, 16dip + i * (bar + 8dip), (Body.Height - tall) / 2, bar, tall)
		Else
			Dim across As Int = (Body.Width - 32dip) * shrink
			Body.AddView(pad, (Body.Width - across) / 2, 16dip + i * (bar + 8dip), across, bar)
		End If
		pad.AddView(Kit.CreateLabel(notes(i), 24, IIf(i = 2, 0xFF26262B, Theme.WHITE), True, "CENTER", "CENTER"), 0, 0, pad.Width, pad.Height)
	Next
End Sub

'Four large pads: drums, or the colours of the memory game.
Private Sub DrawGrid (Body As B4XView, Top As Int)
	Dim colors1() As Int = Array As Int(0, 5, 3, 2)
	Dim pictures() As String = Array As String("batuque", "g_drums", "g_drums", "batuque")
	Dim space As Int = Body.Height - Top - 24dip
	Dim w As Int = (Body.Width - 44dip) / 2
	Dim h As Int = Min((space - 12dip) / 2, w * 1.35)
	Dim first As Int = Top + 8dip + (space - 2 * h - 12dip) / 2
	For i = 0 To 3
		Dim pad As B4XView = NewPad(i, Theme.Bright(colors1(i)))
		Body.AddView(pad, 16dip + (i Mod 2) * (w + 12dip), first + Floor(i / 2) * (h + 12dip), w, h)
		If Mode = "drums" Then Kit.AddPicture(pad, pictures(i), Min(w, h) * (0.78 - i * 0.12)) 'smaller drums sound higher
	Next
End Sub

Private Sub NewPad (Index As Int, Color As Int) As B4XView
	Dim pad As B4XView = xui.CreatePanel("Pad")
	pad.SetColorAndBorder(Color, 0, Color, 18dip)
	pad.Tag = Index
	Pads.Add(pad)
	Return pad
End Sub

Private Sub PlayPad (Index As Int)
	If Mode = "drums" Then
		Sounds.Play("drum" & (Index + 1))
	Else If Mode = "simon" Then
		Sounds.PlayRate("wood", Rates(Index * 2))
	Else
		Sounds.PlayRate("wood", Rates(Index))
	End If
End Sub

'Each pad answers to its own finger, so several can be played at once.
Private Sub Pad_Touch (Action As Int, X As Float, Y As Float)
	Dim pad As B4XView = Sender
	If Action = pad.TOUCH_ACTION_UP Then
		pad.Alpha = 1
		Return
	End If
	If Action <> pad.TOUCH_ACTION_DOWN Or Listening = False Then Return
	pad.Alpha = 0.55
	Dim index As Int = pad.Tag
	PlayPad(index)
	If Mode = "simon" Then Answer(index)
End Sub

Private Sub Answer (Index As Int)
	Dim right1 As Int = Tune.Get(Position)
	If Index <> right1 Then
		Listening = False
		Shell.BadAnswer
		Repeat1(900)
		Return
	End If
	Position = Position + 1
	If Position < Tune.Size Then Return
	Listening = False
	Shell.StepDone
	If Tune.Size < Target + 1 Then
		NextTurn(900)
	Else
		Dim mine As Int = RoundNumber
		Sleep(700)
		If mine <> RoundNumber Then Return
		Shell.Finish(Shell.StarsFromMistakes)
	End If
End Sub

'One more note at the end of the tune.
Private Sub NextTurn (Delay As Int)
	If Tune.Size = 0 Then Tune.Add(Rnd(0, 4))
	Tune.Add(Rnd(0, 4))
	Repeat1(Delay)
End Sub

Private Sub Repeat1 (Delay As Int)
	Listening = False
	Dim mine As Int = RoundNumber
	Dim pace As Int = Max(260, 560 - Main1.CurrentLevel * 28)
	Sleep(Delay)
	For i = 0 To Tune.Size - 1
		If mine <> RoundNumber Then Return
		Dim index As Int = Tune.Get(i)
		Dim pad As B4XView = Pads.Get(index)
		pad.Alpha = 0.35
		PlayPad(index)
		Sleep(pace)
		pad.Alpha = 1
		Sleep(120)
	Next
	If mine <> RoundNumber Then Return
	Position = 0
	Listening = True
End Sub

'Leaving the app stops the tune; coming back starts the level again.
Private Sub B4XPage_Background
	RoundNumber = RoundNumber + 1
	Listening = True
End Sub

Private Sub B4XPage_Foreground
	If Mode = "simon" And Pads.Size > 0 Then Start_Level
End Sub
