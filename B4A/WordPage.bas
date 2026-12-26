B4A=true
Group=Default Group
ModulesStructureVersion=1
Type=Class
Version=14.2
@EndOfDesignText@
'Make words: tap the letters in the right order.
Sub Class_Globals
	Private Root As B4XView
	Private Main1 As B4XMainPage
	Private Kit As UIKit
	Private Shell As GameShell
	Private Queue As List
	Private Word As String
	Private ItemId As String
	Private Slots As List
	Private NextLetter As Int
	Private WordsDone As Int
	Private Locked As Boolean
	Private RoundNumber As Int
	Private Const WORDS_TO_DO As Int = 4
End Sub

Public Sub Initialize As Object
	Return Me
End Sub

Private Sub B4XPage_Created (Root1 As B4XView)
	Root = Root1
	Main1 = B4XPages.MainPage
	Kit = Main1.Kit
	Shell.Initialize(Me)
End Sub

Private Sub B4XPage_Appear
	Start_Level
End Sub

Private Sub B4XPage_Disappear
	RoundNumber = RoundNumber + 1
	Sounds.Hush
End Sub

'Longer words in the later levels.
Public Sub Start_Level
	RoundNumber = RoundNumber + 1
	WordsDone = 0
	Shell.Start(Root, WORDS_TO_DO)
	Dim level As Int = Main1.CurrentLevel
	Dim shortest As Int = 3 + Floor((level - 1) / 3)
	Dim longest As Int = 3 + Floor(level / 2)
	If level >= 9 Then longest = 9
	Dim all As List = LearnItems.IdsOf("animals")
	all.AddAll(LearnItems.IdsOf("fruits"))
	all.AddAll(LearnItems.IdsOf("things"))
	Queue.Initialize
	'if the language has few words of this size, shorter ones are used too
	Do While Queue.Size < WORDS_TO_DO
		Queue.Clear
		For Each id As String In all
			Dim name As String = LearnItems.NameOf(id)
			If name.Length >= shortest And name.Length <= longest And name.Contains(" ") = False And name.Contains("-") = False Then Queue.Add(id)
		Next
		shortest = shortest - 1
		If shortest < 2 Then longest = longest + 1
	Loop
	LearnItems.Shuffle(Queue)
	ShowWord
End Sub

Private Sub ShowWord
	ItemId = Queue.Get(0)
	Queue.RemoveAt(0)
	Word = LearnItems.NameOf(ItemId).ToUpperCase
	NextLetter = 0
	Locked = False
	Dim body As B4XView = Shell.Body
	body.RemoveAllViews
	Dim top As Int = Shell.ShowPrompt(Lang.T("Tap the letters to write the word"), Word)
	Dim w As Int = body.Width - 32dip
	Dim free As Int = body.Height - top - 16dip

	Dim stage As B4XView = Kit.CreateCard(Theme.Surface, Theme.Line, 20dip)
	body.AddView(stage, 16dip, top + 4dip, w, free * 0.4)
	Kit.AddPicture(stage, ItemId, Min(stage.Height, w) - 24dip)

	Slots.Initialize
	Dim gap As Int = 6dip
	Dim slotW As Int = Min(52dip, (w - gap * (Word.Length - 1)) / Word.Length)
	Dim left As Int = 16dip + (w - Word.Length * slotW - (Word.Length - 1) * gap) / 2
	Dim slotTop As Int = top + free * 0.4 + 20dip
	For i = 0 To Word.Length - 1
		Dim slot As B4XView = Kit.CreateCard(Theme.SurfaceSoft, Theme.Line, 10dip)
		body.AddView(slot, left + i * (slotW + gap), slotTop, slotW, 58dip)
		slot.AddView(Kit.CreateLabel("", 30, Theme.TextMain, True, "CENTER", "CENTER"), 0, 0, slotW, 58dip)
		Slots.Add(slot)
	Next
	MarkSlot

	Dim letters As List
	letters.Initialize
	For i = 0 To Word.Length - 1
		letters.Add(Word.SubString2(i, i + 1))
	Next
	Dim extra As Int = Floor(Main1.CurrentLevel / 3)
	For i = 1 To extra
		letters.Add(Chr(Rnd(65, 91)))
	Next
	LearnItems.Shuffle(letters)
	Dim columns As Int = Min(5, Max(3, Ceil(letters.Size / 2)))
	Dim rows As Int = Ceil(letters.Size / columns)
	Dim tilesTop As Int = slotTop + 58dip + 20dip
	Dim space As Int = body.Height - tilesTop - 16dip
	Dim tile As Int = Min(84dip, Min((w - 10dip * (columns - 1)) / columns, (space - 10dip * (rows - 1)) / rows))
	Dim tilesLeft As Int = 16dip + (w - columns * tile - (columns - 1) * 10dip) / 2
	Dim first As Int = tilesTop + (space - rows * tile - (rows - 1) * 10dip) / 2
	For i = 0 To letters.Size - 1
		Dim b As B4XView = Kit.CreateClickable(Me, "Choose_Letter", i, Theme.AccentSoft, Theme.AccentSoftHover, Theme.CLEAR, 16dip)
		body.AddView(b, tilesLeft + (i Mod columns) * (tile + 10dip), first + Floor(i / columns) * (tile + 10dip), tile, tile)
		b.AddView(Kit.CreateLabel(letters.Get(i), 32, Theme.Accent, True, "CENTER", "CENTER"), 0, 0, tile, tile)
		Dim m As Map = b.Tag
		m.Put("value", b)
	Next
End Sub

'The slot of the next letter has a strong border.
Private Sub MarkSlot
	For i = 0 To Slots.Size - 1
		Dim slot As B4XView = Slots.Get(i)
		If i = NextLetter Then
			slot.SetColorAndBorder(Theme.Surface, 2dip, Theme.PRIMARY, 10dip)
		Else If i < NextLetter Then
			slot.SetColorAndBorder(Theme.GoodSoft, 1dip, Theme.GOOD, 10dip)
		End If
	Next
End Sub

Private Sub Choose_Letter (Value As Object)
	If Locked Then Return
	Dim b As B4XView = Value
	Dim letter As String = b.GetView(0).Text
	If letter <> Word.SubString2(NextLetter, NextLetter + 1) Then
		Shell.BadAnswer
		Return
	End If
	b.Visible = False
	Dim slot As B4XView = Slots.Get(NextLetter)
	slot.GetView(0).Text = letter
	NextLetter = NextLetter + 1
	MarkSlot
	If NextLetter < Word.Length Then
		Sounds.Play("tap")
		Return
	End If
	Locked = True
	Shell.GoodAnswer
	Sounds.Speak(Word)
	Dim mine As Int = RoundNumber
	Sleep(1400)
	If mine <> RoundNumber Then Return
	WordsDone = WordsDone + 1
	If WordsDone < WORDS_TO_DO Then ShowWord Else Shell.Finish(Shell.StarsFromMistakes)
End Sub
