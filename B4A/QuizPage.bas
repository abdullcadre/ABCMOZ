B4A=true
Group=Default Group
ModulesStructureVersion=1
Type=Class
Version=14.2
@EndOfDesignText@
'Plays the questions of QuizMaker: a question above and two to six answers below.
Sub Class_Globals
	Private Root As B4XView
	Private xui As XUI
	Private Main1 As B4XMainPage
	Private Kit As UIKit
	Private Shell As GameShell
	Private Maker As QuizMaker
	Private Question As QuizQuestion
	Private Buttons As List
	Private StepNumber As Int
	Private Locked As Boolean
	Private RoundNumber As Int
	Private Const QUESTIONS As Int = 6
End Sub

Public Sub Initialize As Object
	Return Me
End Sub

Private Sub B4XPage_Created (Root1 As B4XView)
	Root = Root1
	Main1 = B4XPages.MainPage
	Kit = Main1.Kit
	Shell.Initialize(Me)
	Maker.Initialize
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
	StepNumber = 0
	Maker.Restart
	Shell.Start(Root, QUESTIONS)
	ShowQuestion
End Sub

Private Sub ShowQuestion
	Dim g As GameInfo = Main1.CurrentGame
	Question = Maker.Make(g.Id, Main1.CurrentLevel)
	Locked = False
	Dim body As B4XView = Shell.Body
	body.RemoveAllViews
	Dim top As Int = Shell.ShowPrompt(Question.Prompt, Question.Spoken)
	Dim w As Int = body.Width - 32dip
	Dim showH As Int = 0
	If Question.Show <> "none" Then
		showH = (body.Height - top) * 0.42
		If Question.Show = "row" Or Question.Show = "sum" Then showH = (body.Height - top) * 0.3
		Dim stage As B4XView = Kit.CreateCard(Theme.Surface, Theme.Line, 20dip)
		body.AddView(stage, 16dip, top + 4dip, w, showH - 8dip)
		DrawShow(stage)
	End If
	DrawAnswers(body, top + showH, body.Height - top - showH - 16dip)
End Sub

Private Sub DrawShow (Stage As B4XView)
	Dim side As Int = Min(Stage.Height - 24dip, Stage.Width - 48dip)
	Select Question.Show
		Case "picture"
			Kit.AddPicture(Stage, Question.Subject, side)
		Case "shadow"
			AddShadow(Stage, Question.Subject, side)
		Case "swatch"
			Dim dot As B4XView = Kit.CreateCard(LearnItems.ColorOf(Question.Subject), Theme.Line, side / 2)
			Stage.AddView(dot, (Stage.Width - side) / 2, (Stage.Height - side) / 2, side, side)
		Case "count"
			AddMany(Stage, Question.Subject, Question.Amount, 12dip)
		Case "sum"
			Stage.AddView(Kit.CreateLabel(Question.Subject, 54, Theme.TextMain, True, "CENTER", "CENTER"), 8dip, 0, Stage.Width - 16dip, Stage.Height)
		Case "clock"
			DrawClock(Stage, side, Question.Amount)
		Case "row"
			Dim values() As String = Regex.Split(",", Question.Subject)
			Dim cell As Int = Min(76dip, (Stage.Width - 16dip) / (values.Length + 1))
			Dim left As Int = (Stage.Width - cell * (values.Length + 1)) / 2
			Dim y As Int = (Stage.Height - cell) / 2
			For i = 0 To values.Length
				Dim box As B4XView = Kit.CreatePanel(Theme.CLEAR)
				Stage.AddView(box, left + i * cell, y, cell, cell)
				If i = values.Length Then
					Dim gap As B4XView = Kit.CreateCard(Theme.AccentSoft, Theme.Accent, 10dip)
					box.AddView(gap, 3dip, 3dip, cell - 6dip, cell - 6dip)
					gap.AddView(Kit.CreateLabel("?", 26, Theme.Accent, True, "CENTER", "CENTER"), 0, 0, cell - 6dip, cell - 6dip)
				Else If Question.AnswerKind = "text" Then
					box.AddView(Kit.CreateLabel(values(i), 28, Theme.TextMain, True, "CENTER", "CENTER"), 0, 0, cell, cell)
				Else
					Kit.AddPicture(box, values(i), cell - 10dip)
				End If
			Next
	End Select
End Sub

'In the dark theme the shadow needs a light circle behind it.
Private Sub AddShadow (Parent As B4XView, Id As String, Side As Int)
	If Theme.Dark Then
		Dim back As B4XView = Kit.CreateCard(0xFFB1B8C0, 0xFFB1B8C0, 16dip)
		Parent.AddView(back, (Parent.Width - Side) / 2, (Parent.Height - Side) / 2, Side, Side)
	End If
	Kit.AddPicture(Parent, "sh_" & Id, Side * 0.86)
End Sub

'Amount copies of the same picture in rows, as large as the space allows.
Private Sub AddMany (Parent As B4XView, Id As String, Amount As Int, Margin As Int)
	Dim w As Int = Parent.Width - 2 * Margin
	Dim h As Int = Parent.Height - 2 * Margin
	Dim best As Int = 0
	Dim columns As Int = 1
	For c = 1 To Amount
		Dim size As Int = Min(w / c, h / Ceil(Amount / c))
		If size > best Then
			best = size
			columns = c
		End If
	Next
	best = Min(best, 96dip)
	Dim rows As Int = Ceil(Amount / columns)
	Dim top As Int = Margin + (h - rows * best) / 2
	For i = 0 To Amount - 1
		Dim row As Int = Floor(i / columns)
		Dim inRow As Int = Min(columns, Amount - row * columns)
		Dim left As Int = Margin + (w - inRow * best) / 2
		Dim gap As Int = best * 0.06
		Parent.AddView(Kit.CreatePicture(Id, best - 2 * gap), left + (i Mod columns) * best + gap, top + row * best + gap, best - 2 * gap, best - 2 * gap)
	Next
End Sub

Private Sub DrawClock (Stage As B4XView, Side As Int, Minutes As Int)
	Dim face As B4XView = xui.CreatePanel("")
	Stage.AddView(face, (Stage.Width - Side) / 2, (Stage.Height - Side) / 2, Side, Side)
	Dim cvs As B4XCanvas
	cvs.Initialize(face)
	Dim c As Float = Side / 2
	Dim r As Float = Side / 2 - 4dip
	cvs.DrawCircle(c, c, r, 0xFFFFFFFF, True, 0)
	cvs.DrawCircle(c, c, r - 3dip, Theme.PRIMARY, False, 6dip)
	Dim font As B4XFont = Kit.FontOf(True, Max(11, Side / 1dip / 11))
	For n = 1 To 12
		Dim half As Float = cvs.MeasureText("12", font).Height / 2
		cvs.DrawText(n, c + (r - 25dip) * SinD(n * 30), c - (r - 25dip) * CosD(n * 30) + half, font, 0xFF26262B, "CENTER")
	Next
	Dim hourAngle As Float = Minutes / 2
	Dim minuteAngle As Float = (Minutes Mod 60) * 6
	cvs.DrawLine(c, c, c + r * 0.45 * SinD(hourAngle), c - r * 0.45 * CosD(hourAngle), 0xFF26262B, 7dip)
	cvs.DrawLine(c, c, c + r * 0.66 * SinD(minuteAngle), c - r * 0.66 * CosD(minuteAngle), Theme.PRIMARY, 4dip)
	cvs.DrawCircle(c, c, 6dip, 0xFF26262B, True, 0)
	cvs.Invalidate
	cvs.Release
End Sub

Private Sub DrawAnswers (Body As B4XView, Top As Int, Height As Int)
	Buttons.Initialize
	Dim count As Int = Question.Answers.Size
	Dim columns As Int = 2
	Dim isText As Boolean = Question.AnswerKind = "text"
	If count = 3 And (isText = False Or ShortAnswers) Then columns = 3
	If count = 6 Then columns = IIf(isText = False Or ShortAnswers, 3, 2)
	If Question.AnswerKind = "count" Then columns = 1
	If count = 2 And isText = False And Question.AnswerKind <> "count" And Height > Body.Width Then columns = 1
	If isText And count = 3 And ShortAnswers = False Then columns = 1
	Dim rows As Int = Ceil(count / columns)
	Dim gap As Int = 12dip
	Dim w As Int = (Body.Width - 32dip - gap * (columns - 1)) / columns
	Dim h As Int = (Height - 8dip - gap * (rows - 1)) / rows
	If isText Then h = Min(h, 104dip)
	h = Min(h, 260dip)
	Dim first As Int = Top + 8dip + (Height - 8dip - rows * h - gap * (rows - 1)) / 2
	For i = 0 To count - 1
		Dim answer As String = Question.Answers.Get(i)
		Dim b As B4XView = Kit.CreateClickable(Me, "Choose_Answer", i, Theme.Surface, Theme.SurfaceHover, Theme.Line, 20dip)
		Body.AddView(b, 16dip + (i Mod columns) * (w + gap), first + Floor(i / columns) * (h + gap), w, h)
		Dim side As Int = Min(w, h) - 20dip
		Select Question.AnswerKind
			Case "picture"
				Kit.AddPicture(b, answer, side)
				Kit.Describe(b, LearnItems.NameOf(answer))
			Case "shadow"
				AddShadow(b, answer, side)
			Case "swatch"
				Dim dot As B4XView = Kit.CreateCard(LearnItems.ColorOf(answer), Theme.Line, side / 2)
				b.AddView(dot, (w - side) / 2, (h - side) / 2, side, side)
				Kit.Describe(b, LearnItems.NameOf(answer))
			Case "count"
				Dim p As Int = answer.IndexOf(":")
				AddMany(b, answer.SubString2(0, p), answer.SubString(p + 1), 10dip)
			Case Else
				b.AddView(Kit.CreateLabel(answer, IIf(ShortAnswers, 36, 23), Theme.TextMain, True, "CENTER", "CENTER"), 6dip, 0, w - 12dip, h)
		End Select
		Buttons.Add(b)
	Next
End Sub

'Letters, numbers and hours can be larger than words.
Private Sub ShortAnswers As Boolean
	For Each answer As String In Question.Answers
		If answer.Length > 5 Then Return False
	Next
	Dim g As GameInfo = Main1.CurrentGame
	Return Question.Show <> "picture" Or g.Id = "initial"
End Sub

Private Sub Choose_Answer (Value As Object)
	If Locked Then Return
	Dim index As Int = Value
	Dim b As B4XView = Buttons.Get(index)
	Dim answer As String = Question.Answers.Get(index)
	If b.Alpha < 1 Then Return
	If answer <> Question.Correct Then
		Shell.BadAnswer
		b.Alpha = 0.3
		Return
	End If
	Locked = True
	Kit.SetColors(b, Theme.GoodSoft, Theme.GoodSoft, Theme.GOOD)
	Shell.GoodAnswer
	StepNumber = StepNumber + 1
	Dim g As GameInfo = Main1.CurrentGame
	If Question.AnswerKind = "picture" And g.Id <> "sequence" Then Sounds.Speak(LearnItems.NameOf(answer))
	If Question.AnswerKind = "text" Then Sounds.Speak(answer)
	Dim mine As Int = RoundNumber
	Sleep(1000)
	If mine <> RoundNumber Then Return
	If StepNumber < QUESTIONS Then ShowQuestion Else Shell.Finish(Shell.StarsFromMistakes)
End Sub
