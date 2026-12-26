B4A=true
Group=Default Group
ModulesStructureVersion=1
Type=Class
Version=14.2
@EndOfDesignText@
'Memory: find the pairs. In the even levels from 4 on, the pair is a picture and its name.
Sub Class_Globals
	Private Root As B4XView
	Private Main1 As B4XMainPage
	Private Kit As UIKit
	Private Shell As GameShell
	Type MemoryCard (Id As String, IsName As Boolean, Face As B4XView, Back As B4XView, Done As Boolean)
	Private Cards As List
	Private FirstOne As Int
	Private Locked As Boolean
	Private PairsLeft As Int
	Private Turns As Int
	Private RoundNumber As Int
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

Public Sub Start_Level
	RoundNumber = RoundNumber + 1
	Dim level As Int = Main1.CurrentLevel
	Dim pairs() As Int = Array As Int(2, 3, 4, 4, 6, 6, 8, 8, 10, 10)
	PairsLeft = pairs(level - 1)
	Turns = 0
	FirstOne = -1
	Locked = False
	Shell.Start(Root, PairsLeft)
	Dim withNames As Boolean = level >= 4 And level Mod 2 = 0
	Dim groups() As String = Array As String("animals", "fruits", "things")
	Dim pool As List
	pool.Initialize
	For Each item As String In LearnItems.IdsOf(groups(level Mod 3))
		'long names do not fit in the small cards
		If withNames = False Or LearnItems.NameOf(item).Length <= 10 Then pool.Add(item)
	Next
	Dim chosen As List = LearnItems.PickSome(pool, PairsLeft, "")
	Dim codes As List
	codes.Initialize
	For Each id As String In chosen
		codes.Add(id & "|0")
		codes.Add(id & IIf(withNames, "|1", "|0"))
	Next
	LearnItems.Shuffle(codes)
	Dim body As B4XView = Shell.Body
	Dim columns As Int = 2
	If codes.Size > 6 Then columns = 3
	If codes.Size = 8 Then columns = 2
	If codes.Size >= 16 Then columns = 4
	If body.Width > body.Height Then columns = Min(codes.Size, columns * 2)
	Dim rows As Int = Ceil(codes.Size / columns)
	Dim gap As Int = 10dip
	Dim w As Int = Min(180dip, (body.Width - 32dip - gap * (columns - 1)) / columns)
	Dim h As Int = Min(w * 1.25, (body.Height - 24dip - gap * (rows - 1)) / rows)
	Dim left As Int = (body.Width - columns * w - gap * (columns - 1)) / 2
	Dim top As Int = (body.Height - rows * h - gap * (rows - 1)) / 2
	Cards.Initialize
	For i = 0 To codes.Size - 1
		Dim code() As String = Regex.Split("\|", codes.Get(i))
		Dim card As MemoryCard
		card.Initialize
		card.Id = code(0)
		card.IsName = (code(1) = "1")
		Dim x As Int = left + (i Mod columns) * (w + gap)
		Dim y As Int = top + Floor(i / columns) * (h + gap)
		card.Face = Kit.CreateCard(Theme.Surface, Theme.Line, 16dip)
		body.AddView(card.Face, x, y, w, h)
		If card.IsName Then
			card.Face.AddView(Kit.CreateLabel(LearnItems.NameOf(card.Id), 19, Theme.TextMain, True, "CENTER", "CENTER"), 4dip, 0, w - 8dip, h)
		Else
			Kit.AddPicture(card.Face, card.Id, Min(w, h) - 16dip)
		End If
		card.Back = Kit.CreateClickable(Me, "Turn_Card", i, Theme.PRIMARY, Theme.PRIMARY_HOVER, Theme.CLEAR, 16dip)
		body.AddView(card.Back, x, y, w, h)
		card.Back.AddView(Kit.CreateLabel("?", 40, Theme.WHITE, True, "CENTER", "CENTER"), 0, 0, w, h)
		card.Face.Visible = False
		Cards.Add(card)
	Next
End Sub

Private Sub ShowCard (Card As MemoryCard, FaceUp As Boolean)
	Card.Face.Visible = FaceUp
	Card.Back.Visible = Not(FaceUp)
End Sub

Private Sub Turn_Card (Value As Object)
	If Locked Then Return
	Dim index As Int = Value
	Dim card As MemoryCard = Cards.Get(index)
	If card.Done Or index = FirstOne Then Return
	Sounds.Play("flip")
	ShowCard(card, True)
	Sounds.Speak(LearnItems.NameOf(card.Id))
	If FirstOne < 0 Then
		FirstOne = index
		Return
	End If
	Turns = Turns + 1
	Dim other As MemoryCard = Cards.Get(FirstOne)
	FirstOne = -1
	Dim mine As Int = RoundNumber
	If other.Id = card.Id Then
		card.Done = True
		other.Done = True
		card.Face.SetColorAndBorder(Theme.GoodSoft, 2dip, Theme.GOOD, 16dip)
		other.Face.SetColorAndBorder(Theme.GoodSoft, 2dip, Theme.GOOD, 16dip)
		Shell.GoodAnswer
		PairsLeft = PairsLeft - 1
		If PairsLeft > 0 Then Return
		Locked = True
		Sleep(900)
		If mine <> RoundNumber Then Return
		Dim pairs As Int = Cards.Size / 2
		Dim stars As Int = 1
		If Turns <= pairs * 2.4 Then stars = 2
		If Turns <= pairs * 1.7 Then stars = 3
		Shell.Finish(stars)
		Return
	End If
	Locked = True
	Sleep(1000)
	If mine <> RoundNumber Then Return
	ShowCard(card, False)
	ShowCard(other, False)
	Locked = False
End Sub
