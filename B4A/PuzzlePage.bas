B4A=true
Group=Default Group
ModulesStructureVersion=1
Type=Class
Version=14.2
@EndOfDesignText@
'Puzzle: tap two pieces to change their places until the picture is complete.
Sub Class_Globals
	Private Root As B4XView
	Private xui As XUI
	Private Main1 As B4XMainPage
	Private Kit As UIKit
	Private Shell As GameShell
	Private Pieces As List 'views, in the order of the places
	Private Order As List 'number of the piece that is in each place
	Private Selected As Int
	Private Moves As Int
	Private Needed As Int
	Private Locked As Boolean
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
	Dim columnsOf() As Int = Array As Int(2, 2, 3, 3, 3, 4, 4, 4, 5, 5)
	Dim rowsOf() As Int = Array As Int(2, 3, 2, 3, 4, 3, 4, 5, 4, 5)
	Dim columns As Int = columnsOf(level - 1)
	Dim rows As Int = rowsOf(level - 1)
	Selected = -1
	Moves = 0
	Locked = False
	Shell.Start(Root, 0)
	Dim body As B4XView = Shell.Body
	Dim top As Int = Shell.ShowPrompt(Lang.T("Tap two pieces to change their places"), Lang.T("Tap two pieces to change their places"))
	Dim small As Int = 104dip
	Dim side As Int = Min(body.Width - 32dip, body.Height - top - small - 40dip)
	Dim scene As B4XBitmap = xui.LoadBitmapResize(File.DirAssets, "scene" & level & ".jpg", side, side, False)
	Dim left As Int = (body.Width - side) / 2
	Dim boardTop As Int = top + 8dip
	Order.Initialize
	For i = 0 To columns * rows - 1
		Order.Add(i)
	Next
	'at least half of the pieces must be out of place
	Do While PlacesWrong < Order.Size / 2 + 1
		LearnItems.Shuffle(Order)
	Loop
	Needed = SwapsToSolve
	Pieces.Initialize
	Dim w As Int = side / columns
	Dim h As Int = side / rows
	For place = 0 To Order.Size - 1
		Dim piece As Int = Order.Get(place)
		Dim p As B4XView = Kit.CreateClickable(Me, "Choose_Piece", place, Theme.Line, Theme.Line, Theme.CLEAR, 0)
		body.AddView(p, left + (place Mod columns) * w, boardTop + Floor(place / columns) * h, w, h)
		Dim part As B4XBitmap = scene.Crop((piece Mod columns) * w, Floor(piece / columns) * h, w, h)
		p.AddView(Kit.ShowBitmap(part), 1dip, 1dip, w - 2dip, h - 2dip)
		Pieces.Add(p)
	Next
	'the finished picture, smaller, as a model
	Dim model As B4XView = Kit.CreateCard(Theme.Surface, Theme.Line, 12dip)
	Dim modelTop As Int = boardTop + side + (body.Height - boardTop - side - small) / 2
	body.AddView(model, (body.Width - small) / 2, modelTop, small, small)
	model.AddView(Kit.ShowBitmap(scene.Resize(small - 8dip, small - 8dip, True)), 4dip, 4dip, small - 8dip, small - 8dip)
End Sub

Private Sub PlacesWrong As Int
	Dim count As Int = 0
	For i = 0 To Order.Size - 1
		Dim piece As Int = Order.Get(i)
		If piece <> i Then count = count + 1
	Next
	Return count
End Sub

'Fewest changes that solve this order: pieces minus closed circles.
Private Sub SwapsToSolve As Int
	Dim seen(Order.Size) As Boolean
	Dim circles As Int = 0
	For i = 0 To Order.Size - 1
		If seen(i) = False Then
			circles = circles + 1
			Dim j As Int = i
			Do While seen(j) = False
				seen(j) = True
				j = Order.Get(j)
			Loop
		End If
	Next
	Return Order.Size - circles
End Sub

Private Sub Choose_Piece (Value As Object)
	If Locked Then Return
	Dim place As Int = Value
	Dim p As B4XView = Pieces.Get(place)
	Sounds.Play("tap")
	If Selected < 0 Then
		Selected = place
		Mark(p, True)
		Return
	End If
	Dim q As B4XView = Pieces.Get(Selected)
	Mark(q, False)
	If Selected = place Then
		Selected = -1
		Return
	End If
	Dim pictureP As B4XView = p.GetView(0)
	Dim pictureQ As B4XView = q.GetView(0)
	pictureP.RemoveViewFromParent
	pictureQ.RemoveViewFromParent
	p.AddView(pictureQ, 1dip, 1dip, p.Width - 2dip, p.Height - 2dip)
	q.AddView(pictureP, 1dip, 1dip, q.Width - 2dip, q.Height - 2dip)
	Dim a As Int = Order.Get(place)
	Dim b As Int = Order.Get(Selected)
	Order.Set(place, b)
	Order.Set(Selected, a)
	Selected = -1
	Moves = Moves + 1
	If PlacesWrong > 0 Then Return
	Locked = True
	Sounds.Play("good")
	Dim mine As Int = RoundNumber
	Sleep(1200)
	If mine <> RoundNumber Then Return
	Dim stars As Int = 1
	If Moves <= Needed * 2 + 1 Then stars = 2
	If Moves <= Needed * 1.3 + 1 Then stars = 3
	Shell.Finish(stars)
End Sub

'The chosen piece gets a strong border.
Private Sub Mark (Piece As B4XView, IsOn As Boolean)
	Dim edge As Int = 1dip
	Dim color As Int = Theme.Line
	If IsOn Then
		edge = 5dip
		color = Theme.PRIMARY
	End If
	Kit.SetColors(Piece, color, color, Theme.CLEAR)
	Piece.GetView(0).SetLayoutAnimated(0, edge, edge, Piece.Width - 2 * edge, Piece.Height - 2 * edge)
End Sub
