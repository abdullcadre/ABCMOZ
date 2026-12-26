B4A=true
Group=Default Group
ModulesStructureVersion=1
Type=Class
Version=14.2
@EndOfDesignText@
'Provinces: one of them blinks in red, choose its name or its capital.
' provinces.txt has their borders, simplified from Natural Earth.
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
	Private Blink As Timer
	Private BlinkOn As Boolean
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
	Blink.Initialize("Blink", 450)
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
	Blink.Enabled = False
	Sounds.Hush
	FreeCanvas
End Sub

Private Sub FreeCanvas
	If CanvasReady Then
		CanvasReady = False
		cvs.Release
	End If
End Sub

'Levels 1 to 5 ask for the name of the province, 6 to 10 for its capital.
Private Sub AsksName As Boolean
	Return Main1.CurrentLevel <= 5
End Sub

'Right answers stay written on the map, except in the last level of each half.
Private Sub KeepsAnswers As Boolean
	Return Main1.CurrentLevel <> 5 And Main1.CurrentLevel <> 10
End Sub

Private Sub StepsOf (Level As Int) As Int
	Dim counts() As Int = Array As Int(4, 6, 8, 11, 11, 4, 6, 8, 10, 10)
	Return counts(Level - 1)
End Sub

'The city of Maputo is not asked with the capitals.
Private Sub Choices As List
	Dim ids As List
	ids.Initialize
	For Each id As String In LearnItems.IdsOf("provinces")
		If AsksName Or id <> CITY Then ids.Add(id)
	Next
	Return ids
End Sub

Private Sub AnswerOf (Id As String) As String
	If AsksName Then Return LearnItems.NameOf(Id)
	Return LearnItems.CapitalOf(Id)
End Sub

Public Sub Start_Level
	RoundNumber = RoundNumber + 1
	StepNumber = 0
	Found.Initialize
	Dim count As Int = StepsOf(Main1.CurrentLevel)
	Shell.Start(Root, count)
	Queue = LearnItems.PickSome(Choices, count, "")
	Dim body As B4XView = Shell.Body
	Dim top As Int = Shell.ShowPrompt("", "")
	Stage = xui.CreatePanel("")
	Dim namesH As Int = 132dip
	NamesPanel = Kit.CreatePanel(Theme.CLEAR)
	body.AddView(NamesPanel, 16dip, body.Height - namesH - 8dip, body.Width - 32dip, namesH)
	body.AddView(Stage, 0, top, body.Width, body.Height - top - namesH - 16dip)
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
	Dim question As String = Lang.T("Which province is this?")
	If AsksName = False Then question = Lang.T("What is the capital of this province?")
	Shell.ChangePrompt(question, question)
	DrawNames
	BlinkOn = True
	Blink.Enabled = False
	Blink.Enabled = True
	DrawMap
End Sub

Private Sub Blink_Tick
	BlinkOn = Not(BlinkOn)
	DrawMap
End Sub

'Four answers to choose from.
Private Sub DrawNames
	NamesPanel.RemoveAllViews
	Dim count As Int = 4
	Dim ids As List = LearnItems.PickSome(Choices, count - 1, Wanted)
	ids.Add(Wanted)
	LearnItems.Shuffle(ids)
	Dim columns As Int = 2
	Dim gap As Int = 10dip
	Dim w As Int = (NamesPanel.Width - gap * (columns - 1)) / columns
	Dim h As Int = 60dip
	For i = 0 To count - 1
		Dim b As B4XView = Kit.CreateClickable(Me, "Choose_Name", "", Theme.Surface, Theme.SurfaceHover, Theme.Line, 14dip)
		NamesPanel.AddView(b, (i Mod columns) * (w + gap), 4dip + Floor(i / columns) * (h + 6dip), w, h)
		b.AddView(Kit.CreateLabel(AnswerOf(ids.Get(i)), 19, Theme.TextMain, True, "CENTER", "CENTER"), 4dip, 0, w - 8dip, h)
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

'Only the asked province is red, and it blinks. Right answers are green.
Private Sub DrawMap
	If CanvasReady = False Then Return
	cvs.ClearRect(cvs.TargetRect)
	Dim border As Int = 0xFF4A4F57
	If Theme.Dark Then border = 0xFF111417
	For Each part As MapPart In Parts
		Dim shape As B4XPath = PathOf(part)
		Dim color As Int = SoftColor(part.Id)
		If Found.IndexOf(part.Id) >= 0 Then
			color = Theme.GOOD
		Else If part.Id = Wanted And BlinkOn Then
			color = Theme.PRIMARY
		End If
		cvs.DrawPath(shape, color, True, 0)
		cvs.DrawPath(shape, border, False, 1.3dip)
	Next
	Dim font As B4XFont = Kit.FontOf(True, Max(9, Min(13, MAP_H * Zoom / 1dip / 36))) 'smaller in a small map
	Dim last As String = ""
	For Each part As MapPart In Parts
		If part.Id = last Then Continue 'islands come after the main part
		last = part.Id
		If Found.IndexOf(part.Id) >= 0 And (KeepsAnswers Or part.Id = Wanted) Then DrawName(part, font)
	Next
	cvs.Invalidate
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
	Dim places As Map = CreateMap("maputo": "115,885", "maputocidade": "250,945", "gaza": "142,792", "inhambane": "248,740", "sofala": "264,480", "manica": "182,540", _
		"tete": "130,300", "zambezia": "395,370", "nampula": "515,275", "cabodelgado": "522,120", "niassa": "350,165")
	Dim xy() As String = Regex.Split(",", places.Get(Part.Id))
	Dim x As Float = MapLeft + xy(0) * Zoom
	Dim y As Float = MapTop + xy(1) * Zoom
	Dim name As String = AnswerOf(Part.Id)
	Dim half As Float = Font.Size * 0.72 * 1dip
	Dim size As B4XRect = cvs.MeasureText(name, Font)
	x = Max(size.Width / 2 + 9dip, x) 'inside the screen
	Dim back As B4XRect
	back.Initialize(x - size.Width / 2 - 5dip, y - half, x + size.Width / 2 + 5dip, y + half)
	Dim round1 As B4XPath
	round1.InitializeRoundedRect(back, 7dip)
	cvs.DrawPath(round1, 0xE6FFFFFF, True, 0)
	cvs.DrawText(name, x, y + half / 2, Font, 0xFF26262B, "CENTER")
End Sub

'From here on, the province is green.
Private Sub RightProvince (id As String)
	Locked = True
	Dim mine As Int = RoundNumber
	Found.Add(id)
	Blink.Enabled = False
	Shell.GoodAnswer
	DrawMap
	Sounds.Speak(AnswerOf(id))
	StepNumber = StepNumber + 1
	Sleep(1100)
	If mine <> RoundNumber Then Return
	If StepNumber < Queue.Size Then Ask Else Shell.Finish(Shell.StarsFromMistakes)
End Sub
