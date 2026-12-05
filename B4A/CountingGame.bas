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
' Description: Counting game. Shows 1 to 9 copies of a fruit; the child
'              counts them and picks the right number. Tapping a fruit
'              marks it and says the running count out loud, so the child
'              can count one by one. Levels are tbl_content items "1".."9"
'              (category COUNTING).
' ############################################################

Sub Class_Globals
	Private Root As B4XView
	Private xui As XUI
	Private Shell As GameShell

	Private Const CATEGORY As String = "COUNTING"
	Private Const OPTION_COUNT As Int = 4
	Private Const MAX_NUMBER As Int = 9
	Private Const OBJECT_COLUMNS As Int = 3
	Private Const ACCENT_COLOR As Int = 0xFF0D47A1
	Private Const NEXT_ROUND_DELAY_MS As Int = 1200
	Private Const COUNTED_ALPHA As Float = 0.35

	Private pnlObjects As B4XView
	Private pnlOptions As B4XView
	Private pendingNumbers As List
	Private targetNumber As Int
	Private tappedCount As Int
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
	Shell.SetTexts(Starter.loc.Localize("title_counting"), Starter.loc.Localize("quest_counting"))
	Shell.HideCompletion
	pendingNumbers = Starter.GetPendingItems(CATEGORY, True)
	RefreshProgress
	ShowNextRound
End Sub

Private Sub BuildLayout
	Shell.Build(Root, ACCENT_COLOR)
	Dim area As B4XView = Shell.Content
	Dim objectsHeight As Int = area.Height * 0.58

	pnlObjects = xui.CreatePanel("")
	area.AddView(pnlObjects, 0, 0, area.Width, objectsHeight)
	pnlObjects.SetColorAndBorder(Shell.COLOR_CARD, 0, 0, 20dip)

	Dim optionsTop As Int = objectsHeight + 20dip
	pnlOptions = xui.CreatePanel("")
	area.AddView(pnlOptions, 0, optionsTop, area.Width, area.Height - optionsTop)
End Sub

' ------------------------------------------------------------
' Rounds
' ------------------------------------------------------------

Private Sub ShowNextRound
	If pendingNumbers.Size = 0 Then
		Shell.ShowCompletion(CATEGORY)
		Return
	End If
	targetNumber = pendingNumbers.Get(0)
	tappedCount = 0
	ShowObjects(targetNumber, RandomFruitImage)
	ShowOptions(BuildOptionList(targetNumber))
	isAnswerLocked = False
End Sub

' Lays the objects out in a centred grid of up to 3 columns.
Private Sub ShowObjects (Count As Int, ImageFile As String)
	pnlObjects.RemoveAllViews
	Dim rows As Int = Ceil(Count / OBJECT_COLUMNS)
	Dim columns As Int = Min(Count, OBJECT_COLUMNS)
	Dim padding As Int = 12dip
	Dim cellSize As Int = Min((pnlObjects.Width - 2 * padding) / OBJECT_COLUMNS, (pnlObjects.Height - 2 * padding) / 3)
	Dim startLeft As Int = (pnlObjects.Width - columns * cellSize) / 2
	Dim startTop As Int = (pnlObjects.Height - rows * cellSize) / 2
	Dim bmp As B4XBitmap = xui.LoadBitmapResize(File.DirAssets, ImageFile, cellSize * 0.85, cellSize * 0.85, True)

	For i = 0 To Count - 1
		Dim cell As B4XView = xui.CreatePanel("Object")
		Dim left As Int = startLeft + (i Mod OBJECT_COLUMNS) * cellSize
		Dim top As Int = startTop + Floor(i / OBJECT_COLUMNS) * cellSize
		pnlObjects.AddView(cell, left, top, cellSize, cellSize)
		cell.Tag = False ' not counted yet
		Dim fruitImage As ImageView
		fruitImage.Initialize("")
		fruitImage.Gravity = Gravity.CENTER
		fruitImage.Bitmap = bmp
		cell.AddView(fruitImage, 0, 0, cellSize, cellSize)
	Next
End Sub

Private Sub ShowOptions (Numbers As List)
	pnlOptions.RemoveAllViews
	Dim gap As Int = 12dip
	Dim cardWidth As Int = (pnlOptions.Width - gap) / 2
	Dim cardHeight As Int = Min(80dip, (pnlOptions.Height - gap) / 2)
	For i = 0 To Numbers.Size - 1
		Dim card As B4XView = xui.CreatePanel("Option")
		pnlOptions.AddView(card, (i Mod 2) * (cardWidth + gap), Floor(i / 2) * (cardHeight + gap), cardWidth, cardHeight)
		card.Tag = Numbers.Get(i)
		Shell.DecorateOption(card, Numbers.Get(i), 34)
	Next
End Sub

' The correct number plus distinct random numbers between 1 and MAX_NUMBER, shuffled.
Private Sub BuildOptionList (Correct As Int) As List
	Dim numbers As List
	numbers.Initialize
	numbers.Add(Correct)
	Do While numbers.Size < OPTION_COUNT
		Dim candidate As Int = Rnd(1, MAX_NUMBER + 1)
		If numbers.IndexOf(candidate) = -1 Then numbers.Add(candidate)
	Loop
	Return Utils.ShuffledCopy(numbers)
End Sub

' Picks a random fruit that has an image in the assets.
Private Sub RandomFruitImage As String
	Dim images As List
	images.Initialize
	For Each fruit As String In Starter.GetCategoryItems("FRUITS")
		Dim fileName As String = Utils.NormalizeFileName(fruit) & ".png"
		If File.Exists(File.DirAssets, fileName) Then images.Add(fileName)
	Next
	If images.Size = 0 Then Return "banana.png"
	Return images.Get(Rnd(0, images.Size))
End Sub

Private Sub RefreshProgress
	Dim total As Int = Starter.GetAllgames(CATEGORY)
	Shell.SetProgress(total - pendingNumbers.Size, total)
End Sub

' ------------------------------------------------------------
' Events
' ------------------------------------------------------------

' Counting aid: each fruit can be tapped once; the app says the running count.
Private Sub Object_Click
	Dim cell As B4XView = Sender
	If cell.Tag = True Then Return
	cell.Tag = True
	cell.SetAlphaAnimated(200, COUNTED_ALPHA)
	tappedCount = tappedCount + 1
	Utils.PlayFeedback(Me, "click.wav")
	Starter.Speak(tappedCount)
End Sub

Private Sub Option_Click
	If isAnswerLocked Then Return
	Dim card As B4XView = Sender
	If card.Tag = targetNumber Then
		isAnswerLocked = True
		Shell.MarkCorrect(card)
		Starter.MarkAsWon(targetNumber, CATEGORY)
		pendingNumbers.RemoveAt(0)
		RefreshProgress
		Shell.CelebrateSuccess(targetNumber)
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
