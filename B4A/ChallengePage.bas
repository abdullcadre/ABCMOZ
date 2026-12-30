B4A=true
Group=Default Group
ModulesStructureVersion=1
Type=Class
Version=14.2
@EndOfDesignText@
'Challenges: find the only one that is different from all the others.
'ChallengeScene has the games and draws them; this page has the question, the finger, the help and the result.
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
	Private Seed As Int
	Private Clock As Timer
	Private Running As Boolean
	Private Found As Boolean
	Private HelpUsed As Boolean
	Private Elapsed As Int 'milliseconds of movement already shown
	Private LastTick As Long
	Private Const FRAME_MS As Int = 33
	Private Sharing As Boolean 'the share page is open over this one
	Private Const BAR_H As Int = 72dip
	Private Const AGAIN_H As Int = 58dip
	Private WaitNumber As Int 'changes when the next level must not start by itself any more
	Private Const NEXT_MS As Int = 3500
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
	If Sharing Then
		'back from the share page: the same challenge goes on
		Sharing = False
		Kit.SetRoot(Root)
		LastTick = DateTime.Now
		Running = True
		Clock.Enabled = True
		If Found Then WaitForNext
		Return
	End If
	Start_Level
End Sub

Private Sub B4XPage_Disappear
	WaitNumber = WaitNumber + 1
	Running = False
	Clock.Enabled = False
	Sounds.Hush
End Sub

Private Sub B4XPage_Background
	WaitNumber = WaitNumber + 1
	Clock.Enabled = False
	Sounds.Hush
End Sub

Private Sub B4XPage_Foreground
	If Running = False Then Return
	LastTick = DateTime.Now
	Clock.Enabled = True
	If Found Then WaitForNext
End Sub

Public Sub Start_Level
	Dim g As GameInfo = Main1.CurrentGame
	Dim level As Int = Main1.CurrentLevel
	WaitNumber = WaitNumber + 1
	Found = False
	HelpUsed = False
	Elapsed = 0
	Shell.Start(Root, 0)
	Dim body As B4XView = Shell.Body
	Dim question As String = ChallengeScene.QuestionOf(g.Id, level)
	Dim top As Int = Shell.ShowPrompt(question, question)

	Seed = Rnd(1, 1000000000)
	Scene = ChallengeScene.Create(g.Id, level, Seed, Theme.Dark)
	Dim barH As Int = BAR_H
	If ChallengeScene.HoldTime(Scene) > 0 Then barH = BAR_H + AGAIN_H
	Stage = xui.CreatePanel("Stage")
	body.AddView(Stage, 8dip, top, body.Width - 16dip, body.Height - top - barH)
	ChallengeScene.ShowIn(Stage, Scene, 16dip)

	Bar = Kit.CreatePanel(Theme.CLEAR)
	body.AddView(Bar, 16dip, body.Height - barH, body.Width - 32dip, barH)
	DrawHelp

	LastTick = DateTime.Now
	Running = True
	Clock.Enabled = True
End Sub

Private Sub Clock_Tick
	If Running = False Then Return
	Dim now As Long = DateTime.Now
	'after a stop of the phone the movement goes on from the same place
	Elapsed = Elapsed + Max(0, Min(100, now - LastTick))
	LastTick = now
	Dim hold As Int = ChallengeScene.HoldTime(Scene)
	If hold > 0 Then Elapsed = Min(Elapsed, hold)
	ChallengeScene.SetTime(Stage, Scene, Elapsed)
End Sub

#Region Buttons
'While playing: the help, with the star it costs, and the share. The boxes can also be seen again.
Private Sub DrawHelp
	Dim h As Int = 48dip
	Dim w As Int = (Bar.Width - 12dip) / 2
	Dim y As Int = Bar.Height - 60dip
	If ChallengeScene.HoldTime(Scene) > 0 Then
		Bar.AddView(Kit.CreateButton(Me, "See_Again", "", Lang.T("See again"), Theme.IC_AGAIN, "outline", Bar.Width, h), 0, y - AGAIN_H, Bar.Width, h)
	End If
	Bar.AddView(Kit.CreateButton(Me, "Open_Share", "", Lang.T("Share"), Theme.IC_SHARE, "outline", w, h), w + 12dip, y, w, h)
	HelpButton = Kit.CreateButton(Me, "Use_Help", "", Lang.T("Help"), Theme.IC_LIGHTBULB, "soft", w, h)
	Bar.AddView(HelpButton, 0, y, w, h)
	HelpButton.AddView(Kit.CreateLabel("-1", 15, Theme.Accent, True, "CENTER", "RIGHT"), w - 76dip, 0, 38dip, h)
	HelpButton.AddView(Kit.CreateIcon(Theme.IC_STAR_FULL, Theme.ROW_GOLD, 18dip), w - 32dip, (h - 18dip) / 2, 18dip, 18dip)
End Sub

'After the answer: the next level starts by itself, or at once with the button.
Private Sub DrawNext
	Bar.RemoveAllViews
	Dim h As Int = 52dip
	Dim w As Int = (Bar.Width - 12dip) / 2
	Dim y As Int = Bar.Height - 62dip
	Bar.AddView(Kit.CreateButton(Me, "Open_Share", "", Lang.T("Challenge friends"), -1, "outline", w, h), w + 12dip, y, w, h)
	Dim g As GameInfo = Main1.CurrentGame
	Dim text As String = Lang.T("Next challenge")
	If Main1.CurrentLevel = g.Levels Then text = Lang.T("Continue")
	Bar.AddView(Kit.CreateButton(Me, "Next_Challenge", "", text, -1, "primary", w, h), 0, y, w, h)
	Kit.SlideIn(Bar, 0, 24dip, 0)
End Sub

Private Sub Use_Help (Value As Object)
	If HelpUsed Or Found Then Return
	HelpUsed = True
	HelpButton.Alpha = 0.4
	Sounds.Play("flip")
	ChallengeScene.RemoveHalf(Scene)
End Sub

Private Sub See_Again (Value As Object)
	If Found Then Return
	Sounds.Play("tap")
	Elapsed = 0
End Sub

'The video can only show the answer after it was found.
Private Sub Open_Share (Value As Object)
	Sounds.Play("tap")
	WaitNumber = WaitNumber + 1
	Dim g As GameInfo = Main1.CurrentGame
	Sharing = True
	Main1.PageShare.Prepare(g.Id, Main1.CurrentLevel, Seed, Found)
	B4XPages.ShowPage("share")
End Sub

'Time to see the answer. In the last level the page waits for the child.
Private Sub WaitForNext
	Dim g As GameInfo = Main1.CurrentGame
	If Main1.CurrentLevel = g.Levels Then Return
	WaitNumber = WaitNumber + 1
	Dim mine As Int = WaitNumber
	Sleep(NEXT_MS)
	If mine = WaitNumber Then Next_Challenge("")
End Sub

Private Sub Next_Challenge (Value As Object)
	WaitNumber = WaitNumber + 1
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
		Shell.ShowNote(ChallengeScene.WrongTextOf(g.Id))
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
	box.AddView(Kit.CreateLabel(Lang.F("It was number {1}", ChallengeScene.LabelOf(Scene, Number)), 15, Theme.TextMain, False, "CENTER", "LEFT"), 112dip, 30dip, w - 124dip, 21dip)
	Kit.PopIn(box, 0)
	If medal > 0 Then Kit.ShowPraise(stars, Lang.F("Medal: {1}", Lang.T(Progress.MedalName(medal))))
	DrawNext
	Say_Answer(Number)
	WaitForNext
End Sub

Private Sub Say_Answer (Number As Object)
	Sounds.Speak(Lang.T("You found it!") & " " & Lang.F("It was number {1}", ChallengeScene.LabelOf(Scene, Number)))
End Sub
#End Region
