B4A=true
Group=Default Group
ModulesStructureVersion=1
Type=StaticCode
Version=14.2
@EndOfDesignText@
'Named LearnItems because the B4XCollections library already uses the name Items.
'What the app teaches: names and riddles of each item in the four languages (content.txt) and its picture.
Sub Process_Globals
	Type LearnItem (Id As String, Category As String, Extra As String, Names() As String, Riddles() As String)
	Private ById As Map
	Private ByCategory As Map
	Private Const LANGUAGES As String = "pt,en,fr,ch"
End Sub

'content.txt: id|category|extra|name pt|en|fr|ch|riddle pt|en|fr|ch
Public Sub Load
	If ById.IsInitialized Then Return
	ById.Initialize
	ByCategory.Initialize
	Dim rows As List = File.ReadList(File.DirAssets, "content.txt")
	For Each row As String In rows
		Dim p() As String = Regex.Split("\|", row & "|.")
		If p.Length < 11 Then Continue
		Dim it As LearnItem
		it.Initialize
		it.Id = p(0)
		it.Category = p(1)
		it.Extra = p(2)
		it.Names = Array As String(p(3), p(4), p(5), p(6))
		it.Riddles = Array As String(p(7), p(8), p(9), p(10))
		ById.Put(it.Id, it)
		If ByCategory.ContainsKey(it.Category) = False Then
			Dim fresh As List
			fresh.Initialize
			ByCategory.Put(it.Category, fresh)
		End If
		Dim group As List = ByCategory.Get(it.Category)
		group.Add(it.Id)
	Next
End Sub

Private Sub LanguageIndex As Int
	Dim codes() As String = Regex.Split(",", LANGUAGES)
	For i = 0 To codes.Length - 1
		If codes(i) = Lang.Code Then Return i
	Next
	Return 0
End Sub

'Ids of a category, in the order of the file. It is a copy, so it can be changed.
Public Sub IdsOf (Category As String) As List
	Dim result As List
	result.Initialize
	Dim group As List = ByCategory.Get(Category)
	result.AddAll(group)
	Return result
End Sub

'Name in the current language. Without a translation, the Portuguese one is used.
Public Sub NameOf (Id As String) As String
	Dim it As LearnItem = ById.Get(Id)
	Dim name As String = it.Names(LanguageIndex)
	If name = "" Then name = it.Names(0)
	Return name
End Sub

Public Sub RiddleOf (Id As String) As String
	Dim it As LearnItem = ById.Get(Id)
	Dim riddle As String = it.Riddles(LanguageIndex)
	If riddle = "" Then riddle = it.Riddles(0)
	Return riddle
End Sub

'Colour of an item of the category "colors".
Public Sub ColorOf (Id As String) As Int
	Dim it As LearnItem = ById.Get(Id)
	Return Bit.Or(0xFF000000, Bit.ParseInt(it.Extra, 16))
End Sub

'Capital of a province.
Public Sub CapitalOf (Id As String) As String
	Dim it As LearnItem = ById.Get(Id)
	Return it.Extra
End Sub

'Capital letter without accent, to ask for the first letter of a word.
Public Sub PlainLetter (Letter As String) As String
	Dim up As String = Letter.ToUpperCase
	Dim marked As String = "ÁÀÂÃÉÈÊËÍÎÏÓÔÕÚÙÛÇŒ"
	Dim plain As String = "AAAAEEEEIIIOOOUUUCO"
	Dim p As Int = marked.IndexOf(up)
	If p < 0 Then Return up
	Return plain.SubString2(p, p + 1)
End Sub

Public Sub Shuffle (Source As List)
	For i = Source.Size - 1 To 1 Step -1
		Dim j As Int = Rnd(0, i + 1)
		Dim a As Object = Source.Get(i)
		Dim b As Object = Source.Get(j)
		Source.Set(i, b)
		Source.Set(j, a)
	Next
End Sub

'Count items of Source chosen at random, never the one in Except.
Public Sub PickSome (Source As List, Count As Int, Except As String) As List
	Dim pool As List
	pool.Initialize
	For Each id As String In Source
		If id <> Except Then pool.Add(id)
	Next
	Shuffle(pool)
	Dim result As List
	result.Initialize
	For i = 0 To Min(Count, pool.Size) - 1
		result.Add(pool.Get(i))
	Next
	Return result
End Sub
