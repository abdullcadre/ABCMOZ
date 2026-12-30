B4A=true
Group=Default Group
ModulesStructureVersion=1
Type=Class
Version=14.2
@EndOfDesignText@
'Challenges: find the only frog that does not jump, or the only ball that does not spin.
'ChallengeScene draws everything; this page has the question, the finger, the help and the result.
Sub Class_Globals
	Private Root As B4XView
	Private xui As XUI
	Private Main1 As B4XMainPage
	Private Kit As UIKit
	Private Shell As GameShell
	Private Stage As B4XView
	Private Bar As B4XView
	Private HelpButton As B4XView
	Private Scene As Object
	Private Clock As Timer
	Private Running As Boolean
	Private Found As Boolean
	Private HelpUsed As Boolean
	Private Elapsed As Int 'milliseconds of movement already shown
	Private LastTick As Long
	Private Const FRAME_MS As Int = 33
	Private Const BAR_H As Int = 72dip
	Private Const SHARE_READY As Boolean = False 'the share buttons stay hidden until there is a video to share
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
	Running = False
	Clock.Enabled = False
	Sounds.Hush
End Sub

Private Sub B4XPage_Background
	Clock.Enabled = False
	Sounds.Hush
End Sub

Private Sub B4XPage_Foreground
	If Running = False Then Return
	LastTick = DateTime.Now
	Clock.Enabled = True
End Sub

Public Sub Start_Level
	Dim g As GameInfo = Main1.CurrentGame
	Dim level As Int = Main1.CurrentLevel
	Found = False
	HelpUsed = False
	Elapsed = 0
	Shell.Start(Root, 0)
	Dim body As B4XView = Shell.Body
	Dim question As String = Lang.T(IIf(g.Id = "frogs", "Which frog is not jumping?", "Which ball is not spinning?"))
	Dim top As Int = Shell.ShowPrompt(question, question)

	Dim size() As String = Regex.Split("x", GridOf(g.Id, level))
	Dim columns As Int = size(0)
	Dim rows As Int = size(1)
	Dim picture As String = IIf(g.Id = "frogs", "frog", "ball")
	Dim seed As Int = Rnd(1, 1000000000)
	Scene = ChallengeScene.Create(g.Id, columns, rows, level, seed, Kit.PictureBitmap(picture, 288), Kit.FontOf(True, 14))
	Stage = xui.CreatePanel("Stage")
	body.AddView(Stage, 8dip, top, body.Width - 16dip, body.Height - top - BAR_H)
	ChallengeScene.ShowIn(Stage, Scene, 16dip)

	Bar = Kit.CreatePanel(Theme.CLEAR)
	body.AddView(Bar, 16dip, body.Height - BAR_H, body.Width - 32dip, BAR_H)
	DrawHelp

	LastTick = DateTime.Now
	Running = True
	Clock.Enabled = True
End Sub

'Columns x rows of each level. Never more than 54, so that each one has space for the finger of a child.
Private Sub GridOf (GameId As String, Level As Int) As String
	Dim grids() As String = Array As String("3x4", "3x5", "4x4", "4x5", "4x6", "5x5", "4x7", "5x6", "5x7", "5x8")
	If GameId = "frogs" Then grids = Array As String("3x4", "4x4", "4x5", "5x5", "5x6", "5x7", "5x8", "6x7", "6x8", "6x9")
	Return grids(Level - 1)
End Sub

Private Sub Clock_Tick
	If Running = False Then Return
	Dim now As Long = DateTime.Now
	'after a stop of the phone the movement goes on from the same place
	Elapsed = Elapsed + Max(0, Min(100, now - LastTick))
	LastTick = now
	ChallengeScene.SetTime(Stage, Scene, Elapsed)
End Sub

#Region Buttons
'While playing: the help, with the star it costs.
Private Sub DrawHelp
	Dim h As Int = 48dip
	Dim w As Int = Min(220dip, Bar.Width)
	Dim left As Int = (Bar.Width - w) / 2
	If SHARE_READY Then
		w = (Bar.Width - 12dip) / 2
		left = 0
		Bar.AddView(Kit.CreateButton(Me, "Open_Share", "", Lang.T("Share"), Theme.IC_SHARE, "outline", w, h), w + 12dip, 12dip, w, h)
	End If
	HelpButton = Kit.CreateButton(Me, "Use_Help", "", Lang.T("Help"), Theme.IC_LIGHTBULB, "soft", w, h)
	Bar.AddView(HelpButton, left, 12dip, w, h)
	HelpButton.AddView(Kit.CreateLabel("-1", 15, Theme.Accent, True, "CENTER", "RIGHT"), w - 76dip, 0, 38dip, h)
	HelpButton.AddView(Kit.CreateIcon(Theme.IC_STAR_FULL, Theme.ROW_GOLD, 18dip), w - 32dip, (h - 18dip) / 2, 18dip, 18dip)
End Sub

'After the answer: the next level only starts when the child wants.
Private Sub DrawNext
	Bar.RemoveAllViews
	Dim h As Int = 52dip
	Dim w As Int = Bar.Width
	If SHARE_READY Then
		w = (Bar.Width - 12dip) / 2
		Bar.AddView(Kit.CreateButton(Me, "Open_Share", "", Lang.T("Challenge friends"), -1, "outline", w, h), w + 12dip, 10dip, w, h)
	End If
	Dim g As GameInfo = Main1.CurrentGame
	Dim text As String = Lang.T("Next challenge")
	If Main1.CurrentLevel = g.Levels Then text = Lang.T("Continue")
	Bar.AddView(Kit.CreateButton(Me, "Next_Challenge", "", text, -1, "primary", w, h), 0, 10dip, w, h)
	Kit.SlideIn(Bar, 0, 24dip, 0)
End Sub

Private Sub Use_Help (Value As Object)
	If HelpUsed Or Found Then Return
	HelpUsed = True
	HelpButton.Alpha = 0.4
	Sounds.Play("flip")
	ChallengeScene.RemoveHalf(Scene)
End Sub

Private Sub Open_Share (Value As Object)
End Sub

Private Sub Next_Challenge (Value As Object)
	Sounds.Play("tap")
	Dim g As GameInfo = Main1.CurrentGame
	If Main1.CurrentLevel < g.Levels Then
		Main1.CurrentLevel = Main1.CurrentLevel + 1
		'delayed, so that the button ends its click before the page is drawn again
		CallSubDelayed(Me, "Start_Level")
	Else
		Sounds.Hush
		B4XPages.ClosePage(Me)
	End If
End Sub
#End Region

#Region Answer
'What counts is the place on the ground, even when the frog is in the air.
Private Sub Stage_Touch (Action As Int, X As Float, Y As Float)
	If Action <> Stage.TOUCH_ACTION_DOWN Or Running = False Or Found Then Return
	Dim number As Int = ChallengeScene.NumberAt(Stage, Scene, X, Y)
	If number = 0 Then Return
	If ChallengeScene.MarkOf(Scene, number) <> 0 Then Return
	If number = ChallengeScene.AnswerOf(Scene) Then
		ShowFound(number)
	Else
		ChallengeScene.SetMark(Scene, number, ChallengeScene.MARK_WRONG)
		Shell.BadAnswer
		Dim g As GameInfo = Main1.CurrentGame
		Shell.ShowNote(Lang.T(IIf(g.Id = "frogs", "This one jumps. Try another!", "This one spins. Try another!")))
	End If
End Sub

'The result takes the place of the question, so that the answer stays in view.
Private Sub ShowFound (Number As Int)
	Found = True
	ChallengeScene.SetMark(Scene, Number, ChallengeScene.MARK_FOUND)
	Dim stars As Int = Shell.StarsFromMistakes
	If HelpUsed Then stars = Max(1, stars - 1)
	Dim medal As Int = Shell.KeepStars(stars)
	Sounds.Play("win")
	Dim w As Int = Shell.Body.Width - 32dip
	Dim h As Int = Shell.PROMPT_H - 8dip
	Dim box As B4XView = Kit.CreateClickable(Me, "Say_Answer", Number, Theme.GoodSoft, Theme.GoodSoft, Theme.GOOD, 14dip)
	Shell.Body.AddView(box, 16dip, 4dip, w, h)
	Kit.AddStars(box, stars, 14dip, (h - 26dip) / 2, 26dip, 3dip)
	box.AddView(Kit.CreateLabel(Lang.T("You found it!"), 19, Theme.TextMain, True, "CENTER", "LEFT"), 112dip, 4dip, w - 124dip, 27dip)
	box.AddView(Kit.CreateLabel(Lang.F("It was number {1}", Number), 15, Theme.TextMain, False, "CENTER", "LEFT"), 112dip, 30dip, w - 124dip, 21dip)
	Kit.PopIn(box, 0)
	If medal > 0 Then Kit.ShowPraise(stars, Lang.F("Medal: {1}", Lang.T(Progress.MedalName(medal))))
	DrawNext
	Say_Answer(Number)
End Sub

Private Sub Say_Answer (Number As Object)
	Sounds.Speak(Lang.T("You found it!") & " " & Lang.F("It was number {1}", Number))
End Sub
#End Region
