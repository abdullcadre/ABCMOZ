B4A=true
Group=Default Group
ModulesStructureVersion=1
Type=Class
Version=13.4
@EndOfDesignText@
' ############################################################
' Author: @Abdullcadre (https://www.b4x.com/android/forum/members/abdull-cadre.115614/)
' Date: 05/12/2026
' Version: 1.0.0
' Description: Reusable screen frame for code-built mini-games.
'              Builds the header (back button, title, question), the progress
'              bar and the content area, and provides shared feedback
'              (success, mistake) and the completion overlay.
'              Games only draw their own content inside "Content".
' ############################################################

#Event: BackClicked
#Event: ReplayClicked
#Event: CertificateClicked

Sub Class_Globals
	Private xui As XUI
	Private mCallBack As Object
	Private mEventName As String
	Private mRoot As B4XView
	Private mAccentColor As Int

	Public Content As B4XView

	Private lblTitle As B4XView
	Private lblQuestion As B4XView
	Private lblProgress As B4XView
	Private pnlProgressTrack As B4XView
	Private pnlProgressFill As B4XView
	Private pnlCompletion As B4XView
	Private effects As AC_VisualEffects
	Private mIsBuilt As Boolean

	Public Const COLOR_BACKGROUND As Int = 0xFFFFFFFF
	Public Const COLOR_CARD As Int = 0xFFF4F6F8
	Public Const COLOR_CARD_BORDER As Int = 0xFFDADFE5
	Public Const COLOR_TEXT As Int = 0xFF2B356E
	Public Const COLOR_MUTED As Int = 0xFF6B7280
	Public Const COLOR_CORRECT As Int = 0xFFC8E6C9
	Public Const COLOR_WRONG As Int = 0xFFFFCDD2

	Private Const FONT_TITLE As String = "Fredoka.ttf"
	Private Const FONT_BODY As String = "Livvic-SemiBold.ttf"
	Private Const SUCCESS_EFFECT_MS As Int = 1500
	' SetLayoutAnimated scales from the current size, so a view must never be
	' animated from a width of 0 (it would divide by zero and crash with NaN).
	Private Const MIN_ANIMATED_SIZE As Int = 2
End Sub

Public Sub Initialize (Callback As Object, EventName As String)
	mCallBack = Callback
	mEventName = EventName
End Sub

Public Sub getIsBuilt As Boolean
	Return mIsBuilt
End Sub

' Builds the frame inside Root. Call it once, when Root already has its final size.
Public Sub Build (Root As B4XView, AccentColor As Int)
	mRoot = Root
	mAccentColor = AccentColor
	mRoot.Color = COLOR_BACKGROUND

	Dim margin As Int = 16dip
	Dim width As Int = mRoot.Width

	Dim btnBack As ImageView
	btnBack.Initialize("Back")
	Dim backView As B4XView = btnBack
	mRoot.AddView(backView, margin, margin, 40dip, 40dip)
	backView.SetBitmap(xui.LoadBitmapResize(File.DirAssets, "icons8_back_arrow_96px.png", 40dip, 40dip, True))

	lblTitle = CreateLabel("", FONT_TITLE, 22, mAccentColor)
	mRoot.AddView(lblTitle, 64dip, margin, width - 128dip, 40dip)

	lblQuestion = CreateLabel("", FONT_BODY, 15, COLOR_MUTED)
	mRoot.AddView(lblQuestion, margin, 60dip, width - 2 * margin, 44dip)

	pnlProgressTrack = xui.CreatePanel("")
	mRoot.AddView(pnlProgressTrack, margin, 112dip, width - 2 * margin - 56dip, 10dip)
	pnlProgressTrack.SetColorAndBorder(COLOR_CARD, 0, 0, 5dip)
	pnlProgressFill = xui.CreatePanel("")
	pnlProgressTrack.AddView(pnlProgressFill, 0, 0, MIN_ANIMATED_SIZE, 10dip)
	pnlProgressFill.SetColorAndBorder(mAccentColor, 0, 0, 5dip)

	lblProgress = CreateLabel("", FONT_BODY, 13, COLOR_MUTED)
	mRoot.AddView(lblProgress, width - margin - 52dip, 104dip, 52dip, 26dip)

	Dim contentTop As Int = 140dip
	Content = xui.CreatePanel("")
	mRoot.AddView(Content, margin, contentTop, width - 2 * margin, mRoot.Height - contentTop - margin)

	effects.Initialize(mRoot)
	mIsBuilt = True
End Sub

' ------------------------------------------------------------
' Header
' ------------------------------------------------------------

Public Sub SetTexts (Title As String, Question As String)
	lblTitle.Text = Title
	lblQuestion.Text = Question
End Sub

Public Sub SetQuestion (Question As String)
	lblQuestion.Text = Question
End Sub

Public Sub SetProgress (Done As Int, Total As Int)
	lblProgress.Text = Done & "/" & Total
	Dim ratio As Float = 0
	If Total > 0 Then ratio = Min(1, Done / Total)
	Dim fillWidth As Int = Max(MIN_ANIMATED_SIZE, pnlProgressTrack.Width * ratio)
	pnlProgressFill.SetLayoutAnimated(250, 0, 0, fillWidth, pnlProgressTrack.Height)
	pnlProgressFill.Visible = Done > 0
End Sub

Public Sub ApplySystemBars
	Utils.ApplySystemBarsAuto(COLOR_BACKGROUND, COLOR_BACKGROUND)
End Sub

' ------------------------------------------------------------
' Building blocks for game content
' ------------------------------------------------------------

' Label without click events (the game owns the clickable parent panel).
Public Sub CreateLabel (Text As String, FontFile As String, Size As Float, TextColor As Int) As B4XView
	Dim lbl As Label
	lbl.Initialize("")
	Dim labelView As B4XView = lbl
	labelView.Font = xui.CreateFont(Typeface.LoadFromAssets(FontFile), Size)
	labelView.TextColor = TextColor
	labelView.SetTextAlignment("CENTER", "CENTER")
	labelView.Text = Text
	Return labelView
End Sub

' Styles a panel created by the game (so its events go to the game) as an answer card.
Public Sub DecorateOption (Card As B4XView, Text As String, TextSize As Float)
	Card.SetColorAndBorder(COLOR_CARD, 2dip, COLOR_CARD_BORDER, 14dip)
	Dim lbl As B4XView = CreateLabel(Text, FONT_TITLE, TextSize, COLOR_TEXT)
	Card.AddView(lbl, 0, 0, Card.Width, Card.Height)
End Sub

Public Sub MarkCorrect (Card As B4XView)
	Card.SetColorAndBorder(COLOR_CORRECT, 2dip, 0xFF43A047, 14dip)
End Sub

Public Sub MarkWrong (Card As B4XView)
	Card.SetColorAndBorder(COLOR_WRONG, 2dip, 0xFFE53935, 14dip)
End Sub

' ------------------------------------------------------------
' Feedback
' ------------------------------------------------------------

Public Sub CelebrateSuccess (SpokenText As String)
	Utils.PlayFeedback(Me, "win.wav")
	effects.DurationMs = SUCCESS_EFFECT_MS
	effects.Celebrate(effects.MODE_EXPLOSION)
	Starter.Speak(SpokenText)
End Sub

Public Sub SignalMistake (Target As B4XView)
	Utils.PlayFeedback(Me, "loser.wav")
	Shake(Target)
End Sub

Private Sub Shake (Target As B4XView)
	Dim originalLeft As Int = Target.Left
	Dim offsets() As Int = Array As Int(10dip, -10dip, 6dip, -6dip, 0)
	For Each offset As Int In offsets
		Target.SetLayoutAnimated(60, originalLeft + offset, Target.Top, Target.Width, Target.Height)
		Sleep(60)
	Next
End Sub

' ------------------------------------------------------------
' Completion overlay
' ------------------------------------------------------------

' Shows the "well done" overlay and saves the certificate for the category.
Public Sub ShowCompletion (Category As String)
	HideCompletion
	Starter.AwardCertificateIfComplete(Category)

	pnlCompletion = xui.CreatePanel("Overlay") ' consumes clicks so the game below is blocked
	mRoot.AddView(pnlCompletion, 0, 0, mRoot.Width, mRoot.Height)
	pnlCompletion.Color = 0xF2FFFFFF

	Dim width As Int = mRoot.Width
	Dim imageName As String = IIf(Starter.kvs.GetDefault("lang", "pt") = "pt", "parabens.png", "parabens2.png")
	Dim imageSize As Int = Min(width * 0.6, 220dip)
	Dim congratsImage As ImageView
	congratsImage.Initialize("")
	Dim completionImage As B4XView = congratsImage
	pnlCompletion.AddView(completionImage, (width - imageSize) / 2, 60dip, imageSize, imageSize * 0.8)
	completionImage.SetBitmap(xui.LoadBitmapResize(File.DirAssets, imageName, imageSize, imageSize * 0.8, True))

	Dim message As Label
	message.Initialize("")
	message.Gravity = Gravity.CENTER
	message.Text = Utils.parabens(Utils.GetTextoCategoria(Category))
	pnlCompletion.AddView(message, 24dip, 60dip + imageSize * 0.8 + 16dip, width - 48dip, 180dip)

	Dim buttonTop As Int = mRoot.Height - 160dip
	AddCompletionButton("Replay", Starter.loc.Localize("btn_play_again"), mAccentColor, buttonTop)
	AddCompletionButton("Certificate", Starter.loc.Localize("btn_view_certificate"), 0xFF43A047, buttonTop + 64dip)
	Starter.Speak(Starter.loc.Localize("congrats_user").Replace("{NAME}", Starter.kvs.GetDefault("name", "")))
End Sub

Public Sub HideCompletion
	If pnlCompletion.IsInitialized Then pnlCompletion.RemoveViewFromParent
End Sub

Private Sub AddCompletionButton (EventName As String, Text As String, Color As Int, Top As Int)
	Dim buttonPanel As B4XView = xui.CreatePanel(EventName)
	pnlCompletion.AddView(buttonPanel, 32dip, Top, mRoot.Width - 64dip, 52dip)
	buttonPanel.SetColorAndBorder(Color, 0, 0, 26dip)
	Dim lbl As B4XView = CreateLabel(Text, FONT_TITLE, 17, xui.Color_White)
	buttonPanel.AddView(lbl, 0, 0, buttonPanel.Width, buttonPanel.Height)
End Sub

' ------------------------------------------------------------
' Events
' ------------------------------------------------------------

Private Sub Back_Click
	Utils.PlayFeedback(Me, "click.wav")
	FireEvent("BackClicked")
End Sub

Private Sub Replay_Click
	Utils.PlayFeedback(Me, "click.wav")
	FireEvent("ReplayClicked")
End Sub

Private Sub Certificate_Click
	FireEvent("CertificateClicked")
End Sub

Private Sub Overlay_Click
	' Intentionally empty: blocks touches on the game while the overlay is visible.
End Sub

Private Sub FireEvent (Name As String)
	Dim subName As String = mEventName & "_" & Name
	If xui.SubExists(mCallBack, subName, 0) Then CallSub(mCallBack, subName)
End Sub
