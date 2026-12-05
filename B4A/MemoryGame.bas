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
' Description: Memory game. Cards are turned face down and the child finds
'              the matching pairs of animals. Four levels with 2, 3, 4 and
'              6 pairs (tbl_content items LEVEL_1..LEVEL_4, category MEMORY).
'              The animal's name is said out loud for every pair found.
' ############################################################

Sub Class_Globals
	Private Root As B4XView
	Private xui As XUI
	Private Shell As GameShell

	Private Const CATEGORY As String = "MEMORY"
	Private Const LEVEL_PREFIX As String = "LEVEL_"
	Private Const ACCENT_COLOR As Int = 0xFF6A1B9A
	Private Const CARD_BACK_COLOR As Int = 0xFF9C6ADE
	Private Const FLIP_MS As Int = 140
	Private Const MISMATCH_DELAY_MS As Int = 800
	Private Const NEXT_LEVEL_DELAY_MS As Int = 1600
	' The card is squeezed to this width (not 0) to fake the flip:
	' SetLayoutAnimated cannot animate from a width of 0.
	Private Const FLIP_MIN_WIDTH As Int = 2

	Private PairsByLevel() As Int
	Private ColumnsByLevel() As Int

	Private pendingLevels As List
	Private currentLevel As String
	Private cards As List
	Private firstCard As B4XView
	Private hasFirstCard As Boolean
	Private isBoardLocked As Boolean
	Private pairsFound As Int
	Private pairsInLevel As Int
End Sub

Public Sub Initialize As Object
	PairsByLevel = Array As Int(2, 3, 4, 6)
	ColumnsByLevel = Array As Int(2, 3, 4, 3)
	cards.Initialize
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
	If Shell.IsBuilt = False Then Shell.Build(Root, ACCENT_COLOR)
	Shell.SetTexts(Starter.loc.Localize("title_memory"), "")
	Shell.HideCompletion
	pendingLevels = Starter.GetPendingItems(CATEGORY, False)
	pendingLevels.Sort(True) ' LEVEL_1, LEVEL_2, ... in order
	RefreshProgress
	ShowNextLevel
End Sub

' ------------------------------------------------------------
' Levels
' ------------------------------------------------------------

Private Sub ShowNextLevel
	If pendingLevels.Size = 0 Then
		Shell.ShowCompletion(CATEGORY)
		Return
	End If
	currentLevel = pendingLevels.Get(0)
	Dim levelNumber As Int = LevelNumberOf(currentLevel)
	Dim levelIndex As Int = Min(levelNumber, PairsByLevel.Length) - 1
	pairsInLevel = PairsByLevel(levelIndex)
	pairsFound = 0
	hasFirstCard = False
	isBoardLocked = False
	Shell.SetQuestion(Starter.loc.LocalizeParams("quest_memory", Array(levelNumber)))
	DealCards(PickAnimals(pairsInLevel), ColumnsByLevel(levelIndex))
End Sub

Private Sub LevelNumberOf (LevelItem As String) As Int
	Dim number As String = LevelItem.Replace(LEVEL_PREFIX, "")
	If IsNumber(number) Then Return number
	Return 1
End Sub

' Random animals that have an image in the assets (Tag of each card = animal item name).
Private Sub PickAnimals (Count As Int) As List
	Dim available As List
	available.Initialize
	For Each animal As String In Utils.ShuffledCopy(Starter.GetCategoryItems("ANIMALS"))
		If File.Exists(File.DirAssets, ImageFileOf(animal)) Then available.Add(animal)
		If available.Size = Count Then Exit
	Next
	Return available
End Sub

Private Sub ImageFileOf (Animal As String) As String
	Return Utils.NormalizeFileName(Animal) & ".png"
End Sub

' Creates two face-down cards per animal, shuffled, in a grid.
Private Sub DealCards (Animals As List, Columns As Int)
	Dim area As B4XView = Shell.Content
	area.RemoveAllViews
	cards.Clear

	Dim deck As List
	deck.Initialize
	deck.AddAll(Animals)
	deck.AddAll(Animals)
	deck = Utils.ShuffledCopy(deck)

	Dim rows As Int = Ceil(deck.Size / Columns)
	Dim gap As Int = 10dip
	Dim cardSize As Int = Min((area.Width - gap * (Columns - 1)) / Columns, (area.Height - gap * (rows - 1)) / rows)
	Dim startLeft As Int = (area.Width - Columns * cardSize - (Columns - 1) * gap) / 2

	For i = 0 To deck.Size - 1
		Dim card As B4XView = CreateCard(deck.Get(i), cardSize)
		Dim left As Int = startLeft + (i Mod Columns) * (cardSize + gap)
		Dim top As Int = Floor(i / Columns) * (cardSize + gap)
		area.AddView(card, left, top, cardSize, cardSize)
		cards.Add(card)
	Next
End Sub

' A card is a clickable panel with two children: 0 = back ("?"), 1 = face (animal image).
Private Sub CreateCard (Animal As String, Size As Int) As B4XView
	Dim card As B4XView = xui.CreatePanel("Card")
	card.Tag = Animal
	card.SetColorAndBorder(CARD_BACK_COLOR, 0, 0, 16dip)

	Dim back As B4XView = Shell.CreateLabel("?", "Fredoka.ttf", 40, xui.Color_White)
	card.AddView(back, 0, 0, Size, Size)

	Dim face As ImageView
	face.Initialize("")
	face.Gravity = Gravity.CENTER
	face.Bitmap = xui.LoadBitmapResize(File.DirAssets, ImageFileOf(Animal), Size * 0.8, Size * 0.8, True)
	card.AddView(face, 0, 0, Size, Size)
	face.Visible = False
	Return card
End Sub

' ------------------------------------------------------------
' Card logic
' ------------------------------------------------------------

Private Sub IsFaceUp (Card As B4XView) As Boolean
	Return Card.GetView(1).Visible
End Sub

Private Sub FlipCard (Card As B4XView, FaceUp As Boolean) As ResumableSub
	Dim left As Int = Card.Left
	Dim width As Int = Card.Width
	Card.SetLayoutAnimated(FLIP_MS, left + (width - FLIP_MIN_WIDTH) / 2, Card.Top, FLIP_MIN_WIDTH, Card.Height)
	Sleep(FLIP_MS)
	Card.GetView(0).Visible = Not(FaceUp)
	Card.GetView(1).Visible = FaceUp
	If FaceUp Then
		Card.SetColorAndBorder(xui.Color_White, 2dip, Shell.COLOR_CARD_BORDER, 16dip)
	Else
		Card.SetColorAndBorder(CARD_BACK_COLOR, 0, 0, 16dip)
	End If
	Card.SetLayoutAnimated(FLIP_MS, left, Card.Top, width, Card.Height)
	Sleep(FLIP_MS)
	Return True
End Sub

Private Sub Card_Click
	If isBoardLocked Then Return
	Dim card As B4XView = Sender
	If IsFaceUp(card) Then Return

	Utils.PlayFeedback(Me, "click.wav")
	isBoardLocked = True
	Wait For (FlipCard(card, True)) Complete (Done As Boolean)

	If hasFirstCard = False Then
		firstCard = card
		hasFirstCard = True
		isBoardLocked = False
		Return
	End If

	hasFirstCard = False
	If firstCard.Tag = card.Tag Then
		HandlePairFound(card.Tag)
	Else
		Utils.PlayFeedback(Me, "loser.wav")
		Sleep(MISMATCH_DELAY_MS)
		FlipCard(firstCard, False)
		Wait For (FlipCard(card, False)) Complete (Done As Boolean)
		isBoardLocked = False
	End If
End Sub

Private Sub HandlePairFound (Animal As String)
	pairsFound = pairsFound + 1
	If pairsFound < pairsInLevel Then
		Utils.PlayFeedback(Me, "click.wav")
		Starter.Speak(Starter.loc.Localize(Animal))
		isBoardLocked = False
		Return
	End If

	Starter.MarkAsWon(currentLevel, CATEGORY)
	pendingLevels.RemoveAt(0)
	RefreshProgress
	Shell.CelebrateSuccess(Starter.loc.Localize(Animal))
	Sleep(NEXT_LEVEL_DELAY_MS)
	ShowNextLevel
End Sub

Private Sub RefreshProgress
	Dim total As Int = Starter.GetAllgames(CATEGORY)
	Shell.SetProgress(total - pendingLevels.Size, total)
End Sub

' ------------------------------------------------------------
' Events
' ------------------------------------------------------------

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
