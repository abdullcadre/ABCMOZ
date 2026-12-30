B4A=true
Group=Default Group
ModulesStructureVersion=1
Type=StaticCode
Version=14.2
@EndOfDesignText@
'The list of activities. Each one says in which area it is, how many levels it has and which page plays it.
Sub Process_Globals
	Type GameInfo (Id As String, Area As Int, Title As String, Levels As Int, PageId As String)
	Public Const AREA_LEARN As Int = 0
	Public Const AREA_PLAY As Int = 1
	Public Const AREA_CHALLENGE As Int = 2
	Public Const AREA_FUN As Int = 3
	Private All As List
End Sub

'To add an activity, add a line here and its picture, g_id.png, in Files. The quiz page also needs its questions in QuizMaker.
Public Sub Load
	If All.IsInitialized Then Return
	All.Initialize
	Add("letters", AREA_LEARN, "Letters", 26, "trace")
	Add("numbers", AREA_LEARN, "Numbers", 21, "trace")
	Add("initial", AREA_LEARN, "First letter", 10, "quiz")
	Add("words", AREA_LEARN, "Make words", 10, "word")
	Add("counting", AREA_LEARN, "Counting", 10, "quiz")
	Add("math", AREA_LEARN, "Sums", 10, "quiz")
	Add("animals", AREA_LEARN, "Animals", 10, "quiz")
	Add("fruits", AREA_LEARN, "Fruits", 10, "quiz")
	Add("shapes", AREA_LEARN, "Shapes", 10, "quiz")
	Add("colors", AREA_LEARN, "Colours", 10, "quiz")
	Add("clock", AREA_LEARN, "Clock", 10, "quiz")
	Add("culture", AREA_LEARN, "Culture", 10, "quiz")
	Add("provinces", AREA_LEARN, "Provinces", 10, "map")
	Add("memory", AREA_PLAY, "Memory", 10, "memory")
	Add("puzzle", AREA_PLAY, "Puzzle", 10, "puzzle")
	Add("maze", AREA_PLAY, "Maze", 10, "maze")
	Add("catch", AREA_PLAY, "Catch the fruit", 10, "arcade")
	Add("letterballoons", AREA_PLAY, "Letter balloons", 10, "arcade")
	Add("whack", AREA_PLAY, "Catch the mouse", 10, "arcade")
	Add("shadows", AREA_PLAY, "Shadows", 10, "quiz")
	Add("odd", AREA_PLAY, "Odd one out", 10, "quiz")
	Add("sequence", AREA_PLAY, "What comes next?", 10, "quiz")
	Add("compare", AREA_PLAY, "More or less", 10, "quiz")
	Add("simon", AREA_PLAY, "Repeat the music", 10, "music")
	Add("frogs", AREA_CHALLENGE, "Who is not jumping?", 10, "challenge")
	Add("balls", AREA_CHALLENGE, "Which ball is still?", 10, "challenge")
	Add("stars", AREA_CHALLENGE, "Which spins left?", 10, "challenge")
	Add("butterflies", AREA_CHALLENGE, "Who is not flying?", 10, "challenge")
	Add("fish", AREA_CHALLENGE, "Who goes the other way?", 10, "challenge")
	Add("strange", AREA_CHALLENGE, "Which is different?", 10, "challenge")
	Add("missing", AREA_CHALLENGE, "Who vanished?", 10, "challenge")
	Add("gifts", AREA_CHALLENGE, "Where is the ball?", 10, "challenge")
	Add("illusions", AREA_CHALLENGE, "Optical illusion", 10, "challenge")
	Add("patterns", AREA_CHALLENGE, "Which number is missing?", 10, "challenge")
	Add("balloons", AREA_FUN, "Pop the balloons", 0, "arcade")
	Add("talk", AREA_FUN, "Talking parrot", 0, "talk")
	Add("bubbles", AREA_FUN, "Bubbles", 0, "arcade")
	Add("marimba", AREA_FUN, "Timbila", 0, "music")
	Add("piano", AREA_FUN, "Piano", 0, "music")
	Add("drums", AREA_FUN, "Drums", 0, "music")
	Add("paint", AREA_FUN, "Paint", 0, "paint")
	Add("fireworks", AREA_FUN, "Fireworks", 0, "fireworks")
End Sub

Private Sub Add (Id As String, Area As Int, Title As String, Levels As Int, PageId As String)
	Dim g As GameInfo
	g.Initialize
	g.Id = Id
	g.Area = Area
	g.Title = Title
	g.Levels = Levels
	g.PageId = PageId
	All.Add(g)
End Sub

Public Sub OfArea (Area As Int) As List
	Dim result As List
	result.Initialize
	For Each g As GameInfo In All
		If g.Area = Area Then result.Add(g)
	Next
	Return result
End Sub

Public Sub WithLevels As List
	Dim result As List
	result.Initialize
	For Each g As GameInfo In All
		If g.Levels > 0 Then result.Add(g)
	Next
	Return result
End Sub
