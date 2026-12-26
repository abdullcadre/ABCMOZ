B4A=true
Group=Default Group
ModulesStructureVersion=1
Type=Class
Version=14.2
@EndOfDesignText@
'Timbila, piano and drums, to play freely or following a song, and "repeat the music", where the sequence grows with each level.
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
	Private Song As Int 'number of the song being followed, 0 for free play
	Private SongPlace As Int
	Private SongBar As B4XView
	Private Guide As B4XView
End Sub

Public Sub Initialize As Object
	Return Me
End Sub

Private Sub B4XPage_Created (Root1 As B4XView)
	Root = Root1
	Main1 = B4XPages.MainPage
	Kit = Main1.Kit
	Shell.Initialize(Me)
	'major scale, from do to do, and then the five black keys of the piano
	Rates = Array As Float(1, 1.1225, 1.2599, 1.3348, 1.4983, 1.6818, 1.8877, 2, 1.0595, 1.1892, 1.4142, 1.5874, 1.7818)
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
	Song = 0
	If Mode = "simon" Then Target = 2 + Floor((Main1.CurrentLevel + 1) / 2)
	Shell.Start(Root, Target)
	Dim body As B4XView = Shell.Body
	Select Mode
		Case "marimba"
			DrawTimbila(body)
			DrawSongs(body)
		Case "piano"
			DrawPiano(body)
			DrawSongs(body)
		Case "drums"
			DrawGrid(body, 0)
		Case "simon"
			DrawGrid(body, Shell.ShowPrompt(Lang.T("Listen, then repeat"), Lang.T("Listen, then repeat")))
			Tune.Initialize
			NextTurn(900)
	End Select
End Sub

'Like the real one: wooden bars over a frame, shorter to the right, each with its gourd below.
Private Sub DrawTimbila (Body As B4XView)
	Dim notes() As String = Array As String("Dó", "Ré", "Mi", "Fá", "Sol", "Lá", "Si", "Dó")
	Dim left As Int = 14dip
	Dim width As Int = Min(Body.Width - 28dip, 720dip)
	left = (Body.Width - width) / 2
	Dim top As Int = 74dip
	Dim space As Int = Body.Height - top - 12dip
	Dim gap As Int = 5dip
	Dim bar As Int = (width - gap * 7) / 8
	Dim longest As Int = Min(space * 0.76, bar * 10)
	Dim middle As Int = top + (space - longest - bar * 1.3) / 2 + longest / 2
	'the far rail of the frame, the gourds, the near rail and then the bars
	Body.AddView(Stretched("tim_rail", width + 20dip, 20dip), left - 10dip, middle - longest * 0.22 - 10dip, width + 20dip, 20dip)
	For i = 0 To 7
		Dim round1 As Int = bar * (1.62 - i * 0.075)
		Dim low As Int = middle + longest * (1 - i * 0.055) / 2
		Body.AddView(Kit.CreatePicture("tim_gourd", round1), left + i * (bar + gap) + (bar - round1) / 2, low - round1 * 0.3, round1, round1)
	Next
	Body.AddView(Stretched("tim_rail", width + 20dip, 20dip), left - 10dip, middle + longest * 0.22 - 10dip, width + 20dip, 20dip)
	For i = 0 To 7
		Dim tall As Int = longest * (1 - i * 0.055)
		Dim pad As B4XView = NewPad(i, Theme.CLEAR)
		Body.AddView(pad, left + i * (bar + gap), middle - tall / 2, bar, tall)
		pad.AddView(Stretched("tim_bar", bar, tall), 0, 0, bar, tall)
		pad.AddView(Kit.CreateLabel(notes(i), 16, 0xFFFFF1DC, True, "CENTER", "CENTER"), 0, tall * 0.5 - 16dip, bar, 32dip)
	Next
End Sub

'One octave with white and black keys. The black ones are added later, so they stay on top.
Private Sub DrawPiano (Body As B4XView)
	Dim notes() As String = Array As String("Dó", "Ré", "Mi", "Fá", "Sol", "Lá", "Si", "Dó")
	Dim width As Int = Min(Body.Width - 16dip, 720dip)
	Dim left As Int = (Body.Width - width) / 2
	Dim top As Int = 74dip
	Dim space As Int = Body.Height - top - 16dip
	Dim keyW As Int = (width - 24dip) / 8
	Dim keyH As Int = Min(space * 0.58, keyW * 6.6)
	Dim boxH As Int = keyH / 0.835
	Dim picture As Int = Min(space - boxH - 8dip, width * 0.62)
	Dim boxTop As Int = top + (space - boxH - Max(0, picture)) / 2 + Max(0, picture)
	If picture > 60dip Then Body.AddView(Kit.CreatePicture("g_piano", picture), (Body.Width - picture) / 2, boxTop - picture - 4dip, picture, picture)
	Body.AddView(Stretched("pia_box", width, boxH), left, boxTop, width, boxH)
	Dim x0 As Int = left + (width - keyW * 8) / 2
	Dim keyTop As Int = boxTop + boxH * 0.132
	For i = 0 To 7
		Dim white As B4XView = NewPad(i, Theme.CLEAR)
		Body.AddView(white, x0 + i * keyW, keyTop, keyW, keyH)
		white.AddView(Stretched("pia_white", keyW, keyH), 0, 0, keyW, keyH)
		white.AddView(Kit.CreateLabel(notes(i), 15, 0xFF5F5F6B, True, "CENTER", "CENTER"), 0, keyH - 40dip, keyW, 28dip)
	Next
	Dim places() As Int = Array As Int(1, 2, 4, 5, 6)
	Dim smallW As Int = keyW * 0.64
	Dim smallH As Int = keyH * 0.6
	For i = 0 To 4
		Dim black As B4XView = NewPad(8 + i, Theme.CLEAR)
		Body.AddView(black, x0 + places(i) * keyW - smallW / 2, keyTop, smallW, smallH)
		black.AddView(Stretched("pia_black", smallW, smallH), 0, 0, smallW, smallH)
	Next
End Sub

'Picture that takes the size it is given, without keeping its proportions.
Private Sub Stretched (Name As String, Width As Int, Height As Int) As B4XView
	Return Kit.ShowBitmap(xui.LoadBitmapResize(File.DirAssets, Name & ".png", Width, Height, False))
End Sub

#Region Songs
'Free play, or a song with a red dot over the next note.
Private Sub DrawSongs (Body As B4XView)
	Song = 0
	SongBar = Kit.CreatePanel(Theme.CLEAR)
	Body.AddView(SongBar, 16dip, 8dip, Body.Width - 32dip, 50dip)
	Guide = Kit.CreatePanel(Theme.CLEAR)
	Body.AddView(Guide, 0, 0, 24dip, 24dip)
	Guide.SetColorAndBorder(Theme.PRIMARY, 2dip, Theme.WHITE, 12dip)
	Guide.Enabled = False
	DrawSongBar
	ShowGuide
End Sub

Private Sub DrawSongBar
	SongBar.RemoveAllViews
	Dim options As List
	options.Initialize
	options.Add(Array As String("0", Lang.T("Free"), "-1"))
	options.Add(Array As String("1", Lang.T("Little star"), "-1"))
	options.Add(Array As String("2", Lang.T("Ode to Joy"), "-1"))
	Kit.AddSegments(SongBar, Me, "Choose_Song", options, Song, 0, 0, SongBar.Width, 48dip)
End Sub

Private Sub Choose_Song (Value As Object)
	Song = Value
	SongPlace = 0
	Sounds.Play("tap")
	DrawSongBar
	ShowGuide
	If Song > 0 Then Sounds.Speak(Lang.T("Follow the red dot."))
End Sub

'One digit for each note: 0 is the first bar.
Private Sub NotesOfSong As String
	If Song = 1 Then Return "004455433221104433221443322100445543322110"
	Return "223443210012211223443210012100"
End Sub

Private Sub ShowGuide
	Guide.Visible = (Song > 0)
	If Song = 0 Then Return
	Dim index As Int = NotesOfSong.SubString2(SongPlace, SongPlace + 1)
	Dim pad As B4XView = Pads.Get(index)
	Dim y As Int = pad.Top + pad.Height * 0.76
	If Mode = "marimba" Then y = pad.Top + pad.Height * 0.12
	Guide.SetLayoutAnimated(90, pad.Left + pad.Width / 2 - 12dip, y - 12dip, 24dip, 24dip)
End Sub

Private Sub FollowSong (Index As Int)
	Dim wanted As Int = NotesOfSong.SubString2(SongPlace, SongPlace + 1)
	If Index <> wanted Then Return
	SongPlace = SongPlace + 1
	If SongPlace >= NotesOfSong.Length Then
		SongPlace = 0
		Dim mine As Int = RoundNumber
		Sleep(700)
		If mine <> RoundNumber Then Return
		Sounds.Play("win")
		Kit.ShowToast(Lang.T("Well done!"))
	End If
	ShowGuide
End Sub
#End Region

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
	Else If Mode = "piano" Then
		Sounds.PlayRate("piano", Rates(Index))
	Else
		Sounds.PlayRate("timbila", Rates(Index))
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
	If Song > 0 Then FollowSong(index)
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
