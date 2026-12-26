B4A=true
Group=Default Group
ModulesStructureVersion=1
Type=Class
Version=14.2
@EndOfDesignText@
'Provinces: first guess the name of the one in red, then find each one on the map.
' provinces.txt has their borders and, first, the land and the lakes around them, simplified from Natural Earth.
Sub Class_Globals
	Private Root As B4XView
	Private xui As XUI
	Private Main1 As B4XMainPage
	Private Kit As UIKit
	Private Shell As GameShell
	Type MapPart (Id As String, X() As Float, Y() As Float)
	Private Parts As List
	Private Stage As B4XView
	Private cvs As B4XCanvas
	Private CanvasReady As Boolean
	Private Queue As List
	Private Wanted As String
	Private Found As List
	Private Zoom As Float
	Private MapLeft As Float
	Private MapTop As Float
	Private StepNumber As Int
	Private Locked As Boolean
	Private NamesPanel As B4XView
	Private Const CITY As String = "maputocidade"
	Private RoundNumber As Int
	Private Const MAP_W As Float = 612
	Private CityLabel As B4XRect 'place of the name of the city, over the sea
	Private Const MAP_H As Float = 1000
End Sub

Public Sub Initialize As Object
	Return Me
End Sub

Private Sub B4XPage_Created (Root1 As B4XView)
	Root = Root1
	Main1 = B4XPages.MainPage
	Kit = Main1.Kit
	Shell.Initialize(Me)
	Parts.Initialize
	For Each row As String In File.ReadList(File.DirAssets, "provinces.txt")
		Dim p As Int = row.IndexOf("|")
		If p < 0 Then Continue
		Dim pairs() As String = Regex.Split(" ", row.SubString(p + 1))
		Dim xs(pairs.Length) As Float
		Dim ys(pairs.Length) As Float
		For i = 0 To pairs.Length - 1
			Dim xy() As String = Regex.Split(",", pairs(i))
			xs(i) = xy(0)
			ys(i) = xy(1)
		Next
		Dim part As MapPart
		part.Initialize
		part.Id = row.SubString2(0, p)
		part.X = xs
		part.Y = ys
		Parts.Add(part)
	Next
End Sub

Private Sub B4XPage_Appear
	Start_Level
End Sub

Private Sub B4XPage_Disappear
	RoundNumber = RoundNumber + 1
	Sounds.Hush
	FreeCanvas
End Sub

Private Sub FreeCanvas
	If CanvasReady Then
		CanvasReady = False
		cvs.Release
	End If
End Sub

'Levels 1 to 4: one province is red, choose its name. 5 to 7: find it by the name. 8 to 10: find it by the capital.
'The names are only written on the map after they are guessed.
Private Sub AsksName As Boolean
	Return Main1.CurrentLevel <= 4
End Sub

Private Sub StepsOf (Level As Int) As Int
	Dim counts() As Int = Array As Int(4, 6, 8, 11, 5, 8, 11, 5, 8, 11)
	Return counts(Level - 1)
End Sub

Public Sub Start_Level
	RoundNumber = RoundNumber + 1
	StepNumber = 0
	Found.Initialize
	Dim count As Int = StepsOf(Main1.CurrentLevel)
	Shell.Start(Root, count)
	Queue = LearnItems.PickSome(LearnItems.IdsOf("provinces"), count, "")
	Dim body As B4XView = Shell.Body
	Dim top As Int = Shell.ShowPrompt("", "")
	Stage = xui.CreatePanel("Stage")
	Stage.Color = AroundColor("sea")
	Dim namesH As Int = 0
	If AsksName Then
		namesH = 132dip
		If Main1.CurrentLevel = 1 Then namesH = 72dip
		NamesPanel = Kit.CreatePanel(Theme.CLEAR)
		body.AddView(NamesPanel, 16dip, body.Height - namesH - 8dip, body.Width - 32dip, namesH)
	End If
	body.AddView(Stage, 0, top, body.Width, body.Height - top - namesH - IIf(namesH > 0, 16dip, 0))
	FreeCanvas
	cvs.Initialize(Stage)
	CanvasReady = True
	Zoom = Min((Stage.Width - 32dip) / MAP_W, (Stage.Height - 24dip) / MAP_H)
	MapLeft = (Stage.Width - MAP_W * Zoom) / 2
	MapTop = (Stage.Height - MAP_H * Zoom) / 2
	Ask
End Sub

Private Sub Ask
	Wanted = Queue.Get(StepNumber)
	Locked = False
	Dim name As String = LearnItems.NameOf(Wanted)
	If AsksName Then
		Shell.ChangePrompt(Lang.T("Which province is this?"), Lang.T("Which province is this?"))
		DrawNames
	Else If Main1.CurrentLevel >= 8 And Wanted = CITY Then
		Shell.ChangePrompt(Lang.T("Which one is the capital of the country?"), Lang.T("Which one is the capital of the country?"))
	Else If Main1.CurrentLevel >= 8 Then
		Dim capital As String = LearnItems.CapitalOf(Wanted)
		Shell.ChangePrompt(Lang.F("Which province has the capital {1}?", capital), Lang.F("Which province has the capital {1}?", capital))
	Else
		Shell.ChangePrompt(Lang.F("Find: {1}", name), name)
	End If
	DrawMap("")
End Sub

'Names to choose from: two in the first level, then four, and six in level 4.
Private Sub DrawNames
	NamesPanel.RemoveAllViews
	Dim counts() As Int = Array As Int(2, 4, 4, 6)
	Dim count As Int = counts(Main1.CurrentLevel - 1)
	Dim ids As List = LearnItems.PickSome(LearnItems.IdsOf("provinces"), count - 1, Wanted)
	ids.Add(Wanted)
	LearnItems.Shuffle(ids)
	Dim columns As Int = 2
	If count = 6 Then columns = 3
	Dim gap As Int = 10dip
	Dim w As Int = (NamesPanel.Width - gap * (columns - 1)) / columns
	Dim h As Int = 60dip
	For i = 0 To count - 1
		Dim b As B4XView = Kit.CreateClickable(Me, "Choose_Name", "", Theme.Surface, Theme.SurfaceHover, Theme.Line, 14dip)
		NamesPanel.AddView(b, (i Mod columns) * (w + gap), 4dip + Floor(i / columns) * (h + 6dip), w, h)
		b.AddView(Kit.CreateLabel(LearnItems.NameOf(ids.Get(i)), 19, Theme.TextMain, True, "CENTER", "CENTER"), 4dip, 0, w - 8dip, h)
		Dim m As Map = b.Tag
		m.Put("value", Array(ids.Get(i), b))
		Kit.PopIn(b, i * 40)
	Next
End Sub

Private Sub Choose_Name (Value As Object)
	If Locked Then Return
	Dim parts1() As Object = Value
	Dim id As String = parts1(0)
	Dim b As B4XView = parts1(1)
	If b.Alpha < 0.5 Then Return
	If id <> Wanted Then
		Shell.BadAnswer
		b.Alpha = 0.3
		Return
	End If
	Kit.SetColors(b, Theme.GoodSoft, Theme.GoodSoft, Theme.GOOD)
	RightProvince(id)
End Sub

Private Sub DrawMap (Wrong As String)
	If CanvasReady = False Then Return
	cvs.ClearRect(cvs.TargetRect)
	Dim border As Int = 0xFF4A4F57
	If Theme.Dark Then border = 0xFF111417
	For Each part As MapPart In Parts
		Dim shape As B4XPath = PathOf(part)
		If part.Id = "land" Or part.Id = "water" Then
			cvs.DrawPath(shape, AroundColor(part.Id), True, 0)
			Continue
		End If
		Dim color As Int = SoftColor(part.Id)
		If Found.IndexOf(part.Id) >= 0 Then color = Theme.GOOD
		If AsksName And part.Id = Wanted And Found.IndexOf(part.Id) < 0 Then color = Theme.PRIMARY
		If part.Id = Wrong Then color = Theme.PRIMARY
		cvs.DrawPath(shape, color, True, 0)
		cvs.DrawPath(shape, border, False, 1.3dip)
	Next
	DrawCityLabel
	Dim font As B4XFont = Kit.FontOf(True, 12)
	Dim last As String = ""
	For Each part As MapPart In Parts
		If part.Id = last Or part.Id = CITY Then Continue 'islands come after the main part
		last = part.Id
		If Found.IndexOf(part.Id) >= 0 Or part.Id = Wrong Then DrawName(part, font)
	Next
	cvs.Invalidate
End Sub

'The city of Maputo is too small to touch, so a line takes it to a label over the sea.
Private Sub DrawCityLabel
	Dim font As B4XFont = Kit.FontOf(True, 12)
	Dim text As String = "?"
	Dim back As Int = Theme.WHITE
	Dim front As Int = 0xFF26262B
	If Found.IndexOf(CITY) >= 0 Then
		text = LearnItems.NameOf(CITY)
		back = Theme.GOOD
		front = Theme.WHITE
	Else If AsksName And Wanted = CITY Then
		back = Theme.PRIMARY
		front = Theme.WHITE
	End If
	Dim x As Float = MapLeft + 138 * Zoom
	Dim y As Float = MapTop + 938 * Zoom
	Dim size As B4XRect = cvs.MeasureText(text, font)
	Dim left As Float = MapLeft + 215 * Zoom
	CityLabel.Initialize(left, y - 12dip, left + Max(34dip, size.Width + 18dip), y + 12dip)
	cvs.DrawLine(x, y, left, y, 0xFF26262B, 1.5dip)
	cvs.DrawCircle(x, y, 3.5dip, back, True, 0)
	cvs.DrawCircle(x, y, 3.5dip, 0xFF26262B, False, 1.2dip)
	Dim round1 As B4XPath
	round1.InitializeRoundedRect(CityLabel, 12dip)
	cvs.DrawPath(round1, back, True, 0)
	cvs.DrawPath(round1, 0xFF4A4F57, False, 1.2dip)
	cvs.DrawText(text, CityLabel.CenterX, y + 4.5dip, font, front, "CENTER")
End Sub

'Sea, lakes and the countries around.
Private Sub AroundColor (Kind As String) As Int
	If Kind = "land" Then
		If Theme.Dark Then Return 0xFF2B2F33
		Return 0xFFEFE8DA
	End If
	If Theme.Dark Then Return 0xFF1E3A4F
	Return 0xFFC4E3F4
End Sub

Private Sub PathOf (Part As MapPart) As B4XPath
	Dim shape As B4XPath
	shape.Initialize(MapLeft + Part.X(0) * Zoom, MapTop + Part.Y(0) * Zoom)
	For i = 1 To Part.X.Length - 1
		shape.LineTo(MapLeft + Part.X(i) * Zoom, MapTop + Part.Y(i) * Zoom)
	Next
	Return shape
End Sub

'Four soft colours, never the same in two provinces that touch. Red and green are kept for the answers.
Private Sub SoftColor (Id As String) As Int
	Dim groups As Map = CreateMap("tete": 0, "cabodelgado": 0, "inhambane": 0, "niassa": 1, "sofala": 1, "maputo": 1, "zambezia": 2, "gaza": 2)
	Dim colors1() As Int = Array As Int(0xFFBFD0F2, 0xFFFFEFA8, 0xFFDCC8EE, 0xFFFFD0AE)
	If Theme.Dark Then colors1 = Array As Int(0xFF8FA6D6, 0xFFD9C46F, 0xFFB096CC, 0xFFE0A67C)
	Dim index As Int = groups.GetDefault(Id, 3)
	Return colors1(index)
End Sub

Private Sub DrawName (Part As MapPart, Font As B4XFont)
	'place of each name on the map, in its own units
	Dim places As Map = CreateMap("maputo": "118,880", "gaza": "142,792", "inhambane": "248,740", "sofala": "264,480", "manica": "182,540", _
		"tete": "130,300", "zambezia": "395,370", "nampula": "515,275", "cabodelgado": "522,120", "niassa": "350,165")
	Dim xy() As String = Regex.Split(",", places.Get(Part.Id))
	Dim x As Float = MapLeft + xy(0) * Zoom
	Dim y As Float = MapTop + xy(1) * Zoom
	Dim name As String = LearnItems.NameOf(Part.Id)
	Dim size As B4XRect = cvs.MeasureText(name, Font)
	x = Max(size.Width / 2 + 9dip, x) 'inside the screen
	Dim back As B4XRect
	back.Initialize(x - size.Width / 2 - 5dip, y - 9dip, x + size.Width / 2 + 5dip, y + 9dip)
	Dim round1 As B4XPath
	round1.InitializeRoundedRect(back, 7dip)
	cvs.DrawPath(round1, 0xE6FFFFFF, True, 0)
	cvs.DrawText(name, x, y + 4.5dip, Font, 0xFF26262B, "CENTER")
End Sub

'Is the point inside the border? Counts how many sides are at its right.
Private Sub IsInside (Part As MapPart, X As Float, Y As Float) As Boolean
	Dim inside As Boolean = False
	Dim j As Int = Part.X.Length - 1
	For i = 0 To Part.X.Length - 1
		If (Part.Y(i) > Y) <> (Part.Y(j) > Y) Then
			Dim cross As Float = Part.X(i) + (Y - Part.Y(i)) * (Part.X(j) - Part.X(i)) / (Part.Y(j) - Part.Y(i))
			If X < cross Then inside = Not(inside)
		End If
		j = i
	Next
	Return inside
End Sub

Private Sub Stage_Touch (Action As Int, X As Float, Y As Float)
	If Action <> Stage.TOUCH_ACTION_DOWN Or Locked Or AsksName Then Return
	Dim mapX As Float = (X - MapLeft) / Zoom
	Dim mapY As Float = (Y - MapTop) / Zoom
	If X > CityLabel.Left - 40dip And X < CityLabel.Right + 16dip And Y > CityLabel.Top - 12dip And Y < CityLabel.Bottom + 12dip Then
		Choose_Province(CITY)
		Return
	End If
	'from the last to the first, because the city is drawn over the province of Maputo
	For i = Parts.Size - 1 To 0 Step -1
		Dim part As MapPart = Parts.Get(i)
		If IsInside(part, mapX, mapY) Then
			Choose_Province(part.Id)
			Return
		End If
	Next
End Sub

Private Sub Choose_Province (Value As Object)
	Dim id As String = Value
	If Found.IndexOf(id) >= 0 Then Return
	Dim mine As Int = RoundNumber
	Locked = True
	If id <> Wanted Then
		Shell.BadAnswer
		DrawMap(id)
		Sleep(900)
		If mine <> RoundNumber Then Return
		Locked = False
		DrawMap("")
		Return
	End If
	RightProvince(id)
End Sub

'From here on, the province is green and has its name on the map.
Private Sub RightProvince (id As String)
	Locked = True
	Dim mine As Int = RoundNumber
	Found.Add(id)
	Shell.GoodAnswer
	DrawMap("")
	Sounds.Speak(LearnItems.NameOf(id))
	StepNumber = StepNumber + 1
	Sleep(1100)
	If mine <> RoundNumber Then Return
	If StepNumber < Queue.Size Then Ask Else Shell.Finish(Shell.StarsFromMistakes)
End Sub
