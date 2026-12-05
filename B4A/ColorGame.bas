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
' Description: Colours game. Shows a colour swatch and the child picks
'              its name from four options. Colours and their hex values
'              come from tbl_content (category COLORS, hex in "description").
' ############################################################

Sub Class_Globals
	Private Root As B4XView
	Private xui As XUI
	Private Shell As GameShell

	Private Const CATEGORY As String = "COLORS"
	Private Const OPTION_COUNT As Int = 4
	Private Const ACCENT_COLOR As Int = 0xFFE65100
	Private Const NEXT_ROUND_DELAY_MS As Int = 1200

	Private pnlSwatch As B4XView
	Private pnlOptions As B4XView
	Private pendingColors As List
	Private currentColor As String
	Private isAnswerLocked As Boolean
End Sub

Public Sub Initialize As Object
	Return Me
End Sub

Private Sub B4XPage_Created (Root1 As B4XView)
	Root = Root1
	Shell.Initialize(Me, "Shell")
End Sub

Private Sub B4XPage_Appear
	Shell.ApplySystemBars
End Sub

' Called by the home page before showing this page.
Public Sub StartSession
	If Shell.IsBuilt = False Then BuildLayout
	Shell.SetTexts(Starter.loc.Localize("title_colors"), Starter.loc.Localize("quest_colors"))
	Shell.HideCompletion
	pendingColors = Starter.GetPendingItems(CATEGORY, True)
	RefreshProgress
	ShowNextRound
End Sub

Private Sub BuildLayout
	Shell.Build(Root, ACCENT_COLOR)
	Dim area As B4XView = Shell.Content
	Dim swatchSize As Int = Min(area.Width * 0.6, area.Height * 0.38)

	pnlSwatch = xui.CreatePanel("")
	area.AddView(pnlSwatch, (area.Width - swatchSize) / 2, 8dip, swatchSize, swatchSize)

	Dim optionsTop As Int = swatchSize + 32dip
	pnlOptions = xui.CreatePanel("")
	area.AddView(pnlOptions, 0, optionsTop, area.Width, area.Height - optionsTop)
End Sub

' ------------------------------------------------------------
' Rounds
' ------------------------------------------------------------

Private Sub ShowNextRound
	If pendingColors.Size = 0 Then
		Shell.ShowCompletion(CATEGORY)
		Return
	End If
	currentColor = pendingColors.Get(0)
	pnlSwatch.SetColorAndBorder(ColorValueOf(currentColor), 3dip, Shell.COLOR_CARD_BORDER, 28dip)
	ShowOptions(BuildOptionList(currentColor))
	isAnswerLocked = False
End Sub

Private Sub ShowOptions (ColorNames As List)
	pnlOptions.RemoveAllViews
	Dim gap As Int = 12dip
	Dim cardHeight As Int = Min(64dip, (pnlOptions.Height - gap * (OPTION_COUNT - 1)) / OPTION_COUNT)
	For i = 0 To ColorNames.Size - 1
		Dim colorName As String = ColorNames.Get(i)
		Dim card As B4XView = xui.CreatePanel("Option")
		pnlOptions.AddView(card, 0, i * (cardHeight + gap), pnlOptions.Width, cardHeight)
		card.Tag = colorName
		Shell.DecorateOption(card, Starter.loc.Localize(colorName).ToUpperCase, 20)
	Next
End Sub

' The correct colour plus random distractors from the same category, shuffled.
Private Sub BuildOptionList (CorrectColor As String) As List
	Dim distractors As List = Utils.ShuffledCopy(Starter.GetCategoryItems(CATEGORY))
	distractors.RemoveAt(distractors.IndexOf(CorrectColor))
	Dim options As List
	options.Initialize
	options.Add(CorrectColor)
	For i = 0 To Min(OPTION_COUNT - 1, distractors.Size) - 1
		options.Add(distractors.Get(i))
	Next
	Return Utils.ShuffledCopy(options)
End Sub

Private Sub ColorValueOf (ColorName As String) As Int
	Return Utils.HexToColor(Starter.GetItemDescription(ColorName, CATEGORY))
End Sub

Private Sub RefreshProgress
	Dim total As Int = Starter.GetAllgames(CATEGORY)
	Shell.SetProgress(total - pendingColors.Size, total)
End Sub

' ------------------------------------------------------------
' Events
' ------------------------------------------------------------

Private Sub Option_Click
	If isAnswerLocked Then Return
	Dim card As B4XView = Sender
	If card.Tag = currentColor Then
		isAnswerLocked = True
		Shell.MarkCorrect(card)
		Starter.MarkAsWon(currentColor, CATEGORY)
		pendingColors.RemoveAt(0)
		RefreshProgress
		Shell.CelebrateSuccess(Starter.loc.Localize(currentColor))
		Sleep(NEXT_ROUND_DELAY_MS)
		ShowNextRound
	Else
		Shell.MarkWrong(card)
		Shell.SignalMistake(card)
	End If
End Sub

Private Sub Shell_BackClicked
	B4XPages.ClosePage(Me)
End Sub

Private Sub Shell_ReplayClicked
	Starter.ResetPoints(CATEGORY)
	StartSession
End Sub

Private Sub Shell_CertificateClicked
	Dim engine As GameEngine = B4XPages.GetPage("GameEngine")
	engine.ShareCertificateFor(CATEGORY, Root)
End Sub
