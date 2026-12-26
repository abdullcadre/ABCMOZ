B4A=true
Group=Default Group
ModulesStructureVersion=1
Type=StaticCode
Version=14.2
@EndOfDesignText@
'Stars of each level, kept in a file of the app. Level numbers start at 1.
Sub Process_Globals
	Private Const PROGRESS_FILE As String = "progress.map"
	Private Const OLD_DB As String = "oaaaa.db"
	Private Const OLD_SETTINGS As String = "settings.db"
	Public Const MEDALS As Int = 5
	Private Values As Map
End Sub

Public Sub Load
	If Values.IsInitialized Then Return
	Values.Initialize
	If File.Exists(File.DirInternal, PROGRESS_FILE) Then
		Try
			Values = File.ReadMap(File.DirInternal, PROGRESS_FILE)
		Catch
			Log(LastException)
			Values.Initialize
		End Try
	Else
		ImportOldVersion
		SaveAll
	End If
End Sub

Private Sub SaveAll
	File.WriteMap(File.DirInternal, PROGRESS_FILE, Values)
End Sub

Public Sub StarsOf (GameId As String, Level As Int) As Int
	Dim stars As Int = Values.GetDefault(GameId & "." & Level, 0)
	Return stars
End Sub

'Keeps the best result of each level.
Public Sub SetStars (GameId As String, Level As Int, Stars As Int)
	If Stars <= StarsOf(GameId, Level) Then Return
	Values.Put(GameId & "." & Level, Stars)
	SaveAll
End Sub

'A level opens when the one before has a star. Letters and numbers are always open.
Public Sub IsOpen (GameId As String, Level As Int) As Boolean
	If Level = 1 Or GameId = "letters" Or GameId = "numbers" Then Return True
	Return StarsOf(GameId, Level - 1) > 0 Or StarsOf(GameId, Level) > 0
End Sub

Public Sub GameStars (GameId As String, Levels As Int) As Int
	Dim total As Int = 0
	For i = 1 To Levels
		total = total + StarsOf(GameId, i)
	Next
	Return total
End Sub

Public Sub LevelsDone (GameId As String, Levels As Int) As Int
	Dim total As Int = 0
	For i = 1 To Levels
		If StarsOf(GameId, i) > 0 Then total = total + 1
	Next
	Return total
End Sub

Public Sub TotalStars As Int
	Dim total As Int = 0
	For Each v As Object In Values.Values
		Dim stars As Int = v
		total = total + stars
	Next
	Return total
End Sub

Public Sub LevelsWithStars As Int
	Dim total As Int = 0
	For Each v As Object In Values.Values
		Dim stars As Int = v
		If stars > 0 Then total = total + 1
	Next
	Return total
End Sub

'Stars needed for each medal: bronze, silver, gold, platinum and diamond.
Public Sub MedalStars (Medal As Int) As Int
	Dim needed() As Int = Array As Int(15, 60, 150, 350, 700)
	Return needed(Medal - 1)
End Sub

Public Sub MedalName (Medal As Int) As String
	Dim names() As String = Array As String("Bronze", "Silver", "Gold", "Platinum", "Diamond")
	Return names(Medal - 1)
End Sub

Public Sub MedalsWon As Int
	Dim total As Int = TotalStars
	Dim won As Int = 0
	For i = 1 To MEDALS
		If total >= MedalStars(i) Then won = i
	Next
	Return won
End Sub

Public Sub Reset
	Values.Clear
	SaveAll
End Sub

'Versions up to 2.3.0 kept the progress in a database. What was complete there counts here with three stars.
Private Sub ImportOldVersion
	If File.Exists(File.DirInternal, OLD_DB) Then
		Dim db As SQL
		Try
			db.Initialize(File.DirInternal, OLD_DB, False)
			ImportItems(db, "ALPHABET", "letters", 26)
			ImportItems(db, "NUMBERS", "numbers", 21)
			ImportCategory(db, "ANIMALS", "animals")
			ImportCategory(db, "FRUITS", "fruits")
			ImportCategory(db, "SHAPES", "shapes")
			ImportCategory(db, "COLORS", "colors")
			ImportCategory(db, "COUNTING", "counting")
			ImportCategory(db, "MATH", "math")
			ImportCategory(db, "NATIONAL_CULTURE", "culture")
			ImportCategory(db, "PROVINCE", "provinces")
			ImportCategory(db, "MEMORY", "memory")
		Catch
			Log(LastException)
		End Try
		If db.IsInitialized Then db.Close
	End If
	If File.Exists(File.DirInternal, OLD_SETTINGS) Then
		Try
			Dim kvs As KeyValueStore
			kvs.Initialize(File.DirInternal, OLD_SETTINGS)
			Dim oldName As String = kvs.GetDefault("name", "")
			Dim oldLanguage As String = kvs.GetDefault("lang", "")
			kvs.Close
			If oldName <> "" Then Prefs.PutValue("name", oldName)
			If oldLanguage <> "" Then
				Prefs.PutValue("language", oldLanguage)
				Lang.SetLanguage(oldLanguage)
			End If
		Catch
			Log(LastException)
		End Try
	End If
End Sub

'Letters and numbers have one level for each item.
Private Sub ImportItems (db As SQL, Category As String, GameId As String, Levels As Int)
	Dim rs As ResultSet = db.ExecQuery2("SELECT item_name FROM tbl_content WHERE status = 1 AND category = ?", Array As String(Category))
	Do While rs.NextRow
		Dim name As String = rs.GetString("item_name")
		Dim level As Int = 0
		If GameId = "letters" Then
			level = "ABCDEFGHIJKLMNOPQRSTUVWXYZ".IndexOf(name) + 1
		Else If IsNumber(name) Then
			level = name + 1
		End If
		If level >= 1 And level <= Levels Then Values.Put(GameId & "." & level, 3)
	Loop
	rs.Close
End Sub

'The other games open the same part of the ten levels that was complete before.
Private Sub ImportCategory (db As SQL, Category As String, GameId As String)
	Dim total As Int = db.ExecQuerySingleResult2("SELECT count(*) FROM tbl_content WHERE category = ?", Array As String(Category))
	If total = 0 Then Return
	Dim done As Int = db.ExecQuerySingleResult2("SELECT count(*) FROM tbl_content WHERE status = 1 AND category = ?", Array As String(Category))
	For i = 1 To Floor(done * 10 / total)
		Values.Put(GameId & "." & i, 3)
	Next
End Sub
