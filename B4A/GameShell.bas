B4A=true
Group=Default Group
ModulesStructureVersion=1
Type=Class
Version=14.2
@EndOfDesignText@
'Frame shared by all the games: title, progress, spoken question and the result with stars.
'The page only draws the game inside Body and calls GoodAnswer, BadAnswer and Finish.
Sub Class_Globals
	Private Target As Object
	Private Main1 As B4XMainPage
	Private Kit As UIKit
	Private Root As B4XView
	Public Body As B4XView
	Private Dots As List
	Private Spoken As String
	Private lblPrompt As B4XView
	Public Mistakes As Int
	Private DoneSteps As Int
	Public Const PROMPT_H As Int = 64dip
End Sub

Public Sub Initialize (TargetPage As Object)
	Target = TargetPage
	Main1 = B4XPages.MainPage
	Kit = Main1.Kit
End Sub

'Clears the page and draws the frame. StepCount is the number of dots; with 0 there are none.
Public Sub Start (RootView As B4XView, StepCount As Int)
	Root = RootView
	Mistakes = 0
	DoneSteps = 0
	Spoken = ""
	Kit.SetRoot(Root)
	Kit.PaintBars
	Dim act As Activity = B4XPages.GetNativeParent(Target)
	act.Color = Theme.SideBack
	Dim g As GameInfo = Main1.CurrentGame
	Dim host As B4XView = Kit.CreatePage(Me, Lang.T(g.Title))
	Dim top As Int = 0
	If g.Levels > 0 Then
		Dim tag As B4XView = Kit.CreateCard(Theme.AccentSoft, Theme.AccentSoft, 14dip)
		Root.AddView(tag, Root.Width - 116dip, 14dip, 100dip, 28dip)
		tag.AddView(Kit.CreateLabel(Lang.F("Level {1}", Main1.CurrentLevel), 14, Theme.Accent, True, "CENTER", "CENTER"), 4dip, 0, 92dip, 28dip)
	End If
	Dots.Initialize
	If StepCount > 0 Then
		Dim gap As Int = 6dip
		Dim dw As Int = (Root.Width - 32dip - gap * (StepCount - 1)) / StepCount
		For i = 0 To StepCount - 1
			Dim dot As B4XView = Kit.CreateCard(Theme.Line, Theme.Line, 4dip)
			host.AddView(dot, 16dip + i * (dw + gap), 12dip, dw, 8dip)
			Dots.Add(dot)
		Next
		top = 28dip
	End If
	Body = Kit.CreatePanel(Theme.CLEAR)
	host.AddView(Body, 0, top, host.Width, host.Height - top)
	Kit.SlideIn(Body, 56dip, 0, 0)
End Sub

'Question at the top of Body, with a button that says it again. Returns the height it takes.
Public Sub ShowPrompt (Text As String, ToSpeak As String) As Int
	Spoken = ToSpeak
	Dim w As Int = Body.Width - 32dip
	Dim box As B4XView = Kit.CreateClickable(Me, "Say_Again", "", Theme.Surface, Theme.SurfaceHover, Theme.Line, 14dip)
	Body.AddView(box, 16dip, 4dip, w, PROMPT_H - 8dip)
	box.AddView(Kit.CreateIcon(Theme.IC_VOICE, Theme.RowAccent, 24dip), 16dip, 16dip, 24dip, 24dip)
	lblPrompt = Kit.CreateLabel(Text, 19, Theme.TextMain, True, "CENTER", "LEFT")
	box.AddView(lblPrompt, 54dip, 2dip, w - 66dip, PROMPT_H - 12dip)
	Sounds.Speak(ToSpeak)
	Return PROMPT_H + 4dip
End Sub

Public Sub ChangePrompt (Text As String, ToSpeak As String)
	Spoken = ToSpeak
	lblPrompt.Text = Text
	Sounds.Speak(ToSpeak)
End Sub

Private Sub Say_Again (Value As Object)
	Sounds.Speak(Spoken)
End Sub

'One more step done: paints a dot.
Public Sub StepDone
	If DoneSteps < Dots.Size Then
		Dim dot As B4XView = Dots.Get(DoneSteps)
		dot.SetColorAndBorder(Theme.GOOD, 0, Theme.GOOD, 4dip)
	End If
	DoneSteps = DoneSteps + 1
End Sub

Public Sub GoodAnswer
	Sounds.Play("good")
	StepDone
End Sub

Public Sub BadAnswer
	Mistakes = Mistakes + 1
	Sounds.Play("bad")
End Sub

Public Sub StarsFromMistakes As Int
	If Mistakes = 0 Then Return 3
	If Mistakes <= 2 Then Return 2
	Return 1
End Sub

'Keeps the result and shows it over the game.
Public Sub Finish (Stars As Int)
	Dim g As GameInfo = Main1.CurrentGame
	Dim stickersBefore As Int = Floor(Progress.TotalStars / Progress.STARS_PER_STICKER)
	Progress.SetStars(g.Id, Main1.CurrentLevel, Stars)
	Dim newSticker As Boolean = Floor(Progress.TotalStars / Progress.STARS_PER_STICKER) > stickersBefore And stickersBefore < TrophyCount
	Sounds.Play("win")
	Dim w As Int = Min(360dip, Root.Width - 40dip)
	Dim h As Int = 312dip
	If newSticker Then h = 356dip
	Dim box As B4XView = Kit.OpenDialog(w, h)
	Kit.AddStars(box, Stars, (w - 200dip) / 2, 28dip, 60dip, 10dip)
	Dim praise As String = Lang.T("Well done!")
	If Stars = 3 Then praise = Lang.T("Perfect!")
	If Stars = 1 Then praise = Lang.T("You did it!")
	Dim kid As String = Prefs.GetValue("name", "")
	If kid <> "" Then praise = praise.Replace("!", ", " & kid & "!")
	box.AddView(Kit.CreateLabel(praise, 24, Theme.TextMain, True, "CENTER", "CENTER"), 16dip, 100dip, w - 32dip, 44dip)
	Dim y As Int = 156dip
	If newSticker Then
		box.AddView(Kit.CreateLabel(Lang.T("You have a new sticker in Trophies."), 15, Theme.TextMuted, False, "CENTER", "CENTER"), 16dip, 144dip, w - 32dip, 32dip)
		y = 200dip
	End If
	If Main1.CurrentLevel < g.Levels Then
		box.AddView(Kit.CreateButton(Me, "Next_Level", "", Lang.T("Next level"), -1, "primary", w - 40dip, 56dip), 20dip, y, w - 40dip, 56dip)
	Else
		box.AddView(Kit.CreateButton(Me, "Go_Back", "", Lang.T("Continue"), -1, "primary", w - 40dip, 56dip), 20dip, y, w - 40dip, 56dip)
	End If
	Dim half As Int = (w - 52dip) / 2
	box.AddView(Kit.CreateButton(Me, "Play_Again", "", Lang.T("Again"), Theme.IC_AGAIN, "soft", half, 52dip), 20dip, y + 70dip, half, 52dip)
	box.AddView(Kit.CreateButton(Me, "Go_Back", "", Lang.T("Levels"), Theme.IC_LEVELS, "soft", half, 52dip), 32dip + half, y + 70dip, half, 52dip)
	Sounds.Speak(praise)
End Sub

Private Sub TrophyCount As Int
	Return LearnItems.IdsOf("animals").Size + LearnItems.IdsOf("fruits").Size
End Sub

Private Sub Next_Level (Value As Object)
	Kit.CloseDialog
	Main1.CurrentLevel = Main1.CurrentLevel + 1
	CallSub(Target, "Start_Level")
End Sub

Private Sub Play_Again (Value As Object)
	Kit.CloseDialog
	CallSub(Target, "Start_Level")
End Sub

Private Sub Go_Back (Value As Object)
	Sounds.Hush
	B4XPages.ClosePage(Target)
End Sub
