B4A=true
Group=Default Group
ModulesStructureVersion=1
Type=Class
Version=14.2
@EndOfDesignText@
'Makes the questions of the quiz games. Each game has ten levels and the questions change every time.
'
'Show says what appears above the answers:
'  none, picture (Subject = item), shadow, swatch (Subject = colour), count (Subject = item, Amount),
'  row (Subject = values of the sequence, separated by commas), sum (Subject = text), clock (Amount = minutes)
'AnswerKind says how the answers look: picture, shadow, swatch, text, count (item:amount)
Sub Class_Globals
	Type QuizQuestion (Prompt As String, Spoken As String, Show As String, Subject As String, Amount As Int, _
		AnswerKind As String, Answers As List, Correct As String)
	Private Used As List
End Sub

Public Sub Initialize
	Used.Initialize
End Sub

'Call it when a level starts, so the same question does not appear twice.
Public Sub Restart
	Used.Clear
End Sub

Public Sub Make (GameId As String, Level As Int) As QuizQuestion
	Dim q As QuizQuestion
	Dim key As String
	For attempt = 1 To 12
		q = MakeOne(GameId, Level)
		key = q.Show & q.Subject & q.Amount & "=" & q.Correct
		If Used.IndexOf(key) < 0 Then Exit
	Next
	Used.Add(key)
	LearnItems.Shuffle(q.Answers)
	Return q
End Sub

Private Sub MakeOne (GameId As String, Level As Int) As QuizQuestion
	Select GameId
		Case "colors"
			Return MakeColor(Level)
		Case "initial"
			Return MakeInitial(Level)
		Case "counting"
			Return MakeCounting(Level)
		Case "math"
			Return MakeSum(Level)
		Case "clock"
			Return MakeClock(Level)
		Case "shadows"
			Return MakeShadow(Level)
		Case "odd"
			Return MakeOdd(Level)
		Case "sequence"
			Return MakeSequence(Level)
		Case "compare"
			Return MakeCompare(Level)
	End Select
	Return MakeNaming(GameId, Level)
End Sub

Private Sub NewQuestion (Prompt As String, Show As String, Subject As String, AnswerKind As String, Correct As String) As QuizQuestion
	Dim q As QuizQuestion
	q.Initialize
	q.Prompt = Prompt
	q.Spoken = Prompt
	q.Show = Show
	q.Subject = Subject
	q.AnswerKind = AnswerKind
	q.Correct = Correct
	q.Answers.Initialize
	q.Answers.Add(Correct)
	Return q
End Sub

'Number of answers to choose from.
Private Sub Choices (Level As Int) As Int
	Dim counts() As Int = Array As Int(2, 3, 4, 3, 4, 4, 4, 4, 6, 6)
	Return counts(Level - 1)
End Sub

Private Sub AnyOf (Source As List) As String
	Return Source.Get(Rnd(0, Source.Size))
End Sub

'The first items of the list in the first levels, all of them later.
Private Sub PoolOf (Category As String, Level As Int) As List
	Dim all As List = LearnItems.IdsOf(Category)
	Dim size As Int = Min(all.Size, 6 + (Level - 1) * 3)
	Dim pool As List
	pool.Initialize
	For i = 0 To size - 1
		pool.Add(all.Get(i))
	Next
	Return pool
End Sub

'Levels 1 to 3: name to picture. 4 to 6: picture to name. 7 to 10: riddle to picture.
Private Sub MakeNaming (Category As String, Level As Int) As QuizQuestion
	Dim pool As List = PoolOf(Category, Level)
	Dim id As String = AnyOf(pool)
	Dim q As QuizQuestion
	If Level <= 3 Then
		q = NewQuestion(Lang.F("Find: {1}", LearnItems.NameOf(id)), "none", id, "picture", id)
		q.Spoken = LearnItems.NameOf(id)
	Else If Level <= 6 Then
		q = NewQuestion(Lang.T("What is this?"), "picture", id, "text", LearnItems.NameOf(id))
	Else
		q = NewQuestion(LearnItems.RiddleOf(id), "none", id, "picture", id)
	End If
	For Each other As String In LearnItems.PickSome(pool, Choices(Level) - 1, id)
		If q.AnswerKind = "text" Then q.Answers.Add(LearnItems.NameOf(other)) Else q.Answers.Add(other)
	Next
	Return q
End Sub

Private Sub MakeColor (Level As Int) As QuizQuestion
	Dim pool As List = PoolOf("colors", Level)
	Dim id As String = AnyOf(pool)
	Dim q As QuizQuestion
	If Level <= 3 Then
		q = NewQuestion(Lang.F("Find: {1}", LearnItems.NameOf(id)), "none", id, "swatch", id)
		q.Spoken = LearnItems.NameOf(id)
	Else If Level <= 6 Then
		q = NewQuestion(Lang.T("What colour is this?"), "swatch", id, "text", LearnItems.NameOf(id))
	Else
		Dim things As Map = CreateMap("banana": "yellow", "strawberry": "red", "frog": "green", "pig": "pink", _
			"elephant": "grey", "grapes": "purple", "sheep": "white", "coconut": "brown", "lemon": "yellow", _
			"cherry": "red", "avocado": "green", "apple": "red", "crocodile": "green", "turtle": "green", "egg": "brown")
		Dim names As List
		names.Initialize
		For Each thing As String In things.Keys
			names.Add(thing)
		Next
		Dim picked As String = AnyOf(names)
		id = things.Get(picked)
		q = NewQuestion(Lang.T("What colour is this?"), "picture", picked, "swatch", id)
	End If
	For Each other As String In LearnItems.PickSome(pool, Choices(Level) - 1, id)
		If q.AnswerKind = "text" Then q.Answers.Add(LearnItems.NameOf(other)) Else q.Answers.Add(other)
	Next
	Return q
End Sub

'Levels 1 to 7: first letter. 8 to 10: last letter.
Private Sub MakeInitial (Level As Int) As QuizQuestion
	Dim pool As List = LearnItems.IdsOf("things")
	pool.AddAll(PoolOf("animals", Level))
	pool.AddAll(PoolOf("fruits", Level))
	Dim id As String = AnyOf(pool)
	Dim name As String = LearnItems.NameOf(id)
	Dim letter As String = LearnItems.PlainLetter(name.SubString2(0, 1))
	Dim prompt As String = Lang.T("Which letter does it start with?")
	If Level > 7 Then
		letter = LearnItems.PlainLetter(name.SubString(name.Length - 1))
		prompt = Lang.T("Which letter does it end with?")
	End If
	Dim q As QuizQuestion = NewQuestion(prompt, "picture", id, "text", letter)
	q.Spoken = name & ". " & prompt
	Dim letters As List
	letters.Initialize
	Dim all As String = "ABCDEFGHIJLMNOPQRSTUVXZ"
	For i = 0 To all.Length - 1
		letters.Add(all.SubString2(i, i + 1))
	Next
	For Each other As String In LearnItems.PickSome(letters, Choices(Level) - 1, letter)
		q.Answers.Add(other)
	Next
	Return q
End Sub

Private Sub MakeCounting (Level As Int) As QuizQuestion
	Dim most() As Int = Array As Int(3, 4, 5, 6, 8, 10, 12, 14, 16, 20)
	Dim biggest As Int = most(Level - 1)
	Dim amount As Int = Rnd(Max(1, biggest / 3), biggest + 1)
	Dim pool As List = LearnItems.IdsOf("fruits")
	Dim id As String = AnyOf(LearnItems.PickSome(pool, 12, "mafura"))
	Dim q As QuizQuestion = NewQuestion(Lang.T("How many are there?"), "count", id, "text", amount)
	q.Amount = amount
	AddNumbers(q, amount, Choices(Level), 1)
	Return q
End Sub

'Wrong numbers near the right one.
Private Sub AddNumbers (q As QuizQuestion, Right1 As Int, Count As Int, Smallest As Int)
	Dim near As List
	near.Initialize
	For n = Max(Smallest, Right1 - 4) To Right1 + 4
		If n <> Right1 Then near.Add(n)
	Next
	For Each other As String In LearnItems.PickSome(near, Count - 1, "")
		q.Answers.Add(other)
	Next
End Sub

Private Sub MakeSum (Level As Int) As QuizQuestion
	Dim a, b, result As Int
	Dim sign As String
	Dim kind As Int = Level
	If Level = 10 Then kind = Rnd(3, 10)
	Select kind
		Case 1, 2
			Dim limit As Int = kind * 5
			a = Rnd(1, limit)
			b = Rnd(1, limit - a + 1)
			sign = "+"
		Case 3, 4
			a = Rnd(2, (kind - 2) * 5 + 1)
			b = Rnd(1, a + 1)
			sign = "−"
		Case 5
			sign = "+"
			a = Rnd(5, 13)
			b = Rnd(2, 21 - a)
			If Rnd(0, 2) = 1 Then
				sign = "−"
				a = Rnd(10, 21)
				b = Rnd(2, 11)
			End If
		Case 6
			sign = "×"
			a = Rnd(1, 6)
			b = 2
			If Rnd(0, 2) = 1 Then b = 5
		Case 7
			sign = "×"
			a = Rnd(2, 6)
			b = Rnd(2, 6)
		Case 8
			sign = "×"
			a = Rnd(2, 11)
			b = Rnd(3, 11)
		Case Else
			sign = "÷"
			b = Rnd(2, 6)
			a = b * Rnd(1, 7)
	End Select
	Select sign
		Case "+"
			result = a + b
		Case "−"
			result = a - b
		Case "×"
			result = a * b
		Case Else
			result = a / b
	End Select
	Dim q As QuizQuestion = NewQuestion(Lang.T("What is the result?"), "sum", a & " " & sign & " " & b, "text", result)
	Dim words As Map = CreateMap("+": Lang.T("plus"), "−": Lang.T("minus"), "×": Lang.T("times"), "÷": Lang.T("divided by"))
	q.Spoken = a & " " & words.Get(sign) & " " & b
	AddNumbers(q, result, Max(3, Choices(Level)), 0)
	Return q
End Sub

'Levels 1 to 3: hours. 4 to 6: half hours. 7 and 8: quarters. 9 and 10: five minutes.
Private Sub MakeClock (Level As Int) As QuizQuestion
	Dim part As Int = 60
	If Level > 3 Then part = 30
	If Level > 6 Then part = 15
	If Level > 8 Then part = 5
	Dim minutes As Int = Rnd(60 / part, 720 / part) * part
	Dim q As QuizQuestion = NewQuestion(Lang.T("What time is it?"), "clock", "", "text", TimeText(minutes))
	q.Amount = minutes
	Do While q.Answers.Size < Max(3, Choices(Level))
		Dim other As String = TimeText(Rnd(60 / part, 720 / part) * part)
		If q.Answers.IndexOf(other) < 0 Then q.Answers.Add(other)
	Loop
	Return q
End Sub

Private Sub TimeText (Minutes As Int) As String
	Return Floor(Minutes / 60) & ":" & NumberFormat(Minutes Mod 60, 2, 0)
End Sub

Private Sub MakeShadow (Level As Int) As QuizQuestion
	Dim pool As List = PoolOf("animals", Level)
	For Each thing As String In Array As String("banana", "cherry", "pineapple", "car", "plane", "house", "key", "umbrella", "guitar", "crown", "boat", "palm")
		pool.Add(thing)
	Next
	Dim lion As Int = pool.IndexOf("lion") 'its picture has no clear shape
	If lion >= 0 Then pool.RemoveAt(lion)
	Dim id As String = AnyOf(pool)
	Dim q As QuizQuestion
	If Level Mod 2 = 1 Then
		q = NewQuestion(Lang.T("Whose shadow is this?"), "shadow", id, "picture", id)
	Else
		q = NewQuestion(Lang.T("Which is its shadow?"), "picture", id, "shadow", id)
	End If
	For Each other As String In LearnItems.PickSome(pool, Max(3, Choices(Level)) - 1, id)
		q.Answers.Add(other)
	Next
	Return q
End Sub

Private Sub MakeOdd (Level As Int) As QuizQuestion
	Dim groups() As String = Array As String("animals", "fruits", "things", "shapes")
	Dim a As Int = Rnd(0, groups.Length)
	Dim b As Int = (a + Rnd(1, groups.Length)) Mod groups.Length
	Dim count As Int = 2
	If Level > 2 Then count = 3
	If Level > 5 Then count = 5
	Dim same As List = LearnItems.PickSome(LearnItems.IdsOf(groups(a)), count, "")
	Dim id As String = AnyOf(LearnItems.IdsOf(groups(b)))
	If Level > 7 And Rnd(0, 2) = 1 Then
		'animals that fly or live in the water, among the ones that walk
		same = LearnItems.PickSome(Array("dog", "lion", "zebra", "goat", "horse", "pig", "cow", "rabbit"), count, "")
		id = AnyOf(Array("fish", "butterfly", "bee", "parrot"))
	End If
	Dim q As QuizQuestion = NewQuestion(Lang.T("Which one does not belong?"), "none", id, "picture", id)
	q.Answers.AddAll(same)
	Return q
End Sub

'Levels 1 to 6: pictures. 7 to 10: numbers.
Private Sub MakeSequence (Level As Int) As QuizQuestion
	Dim values As List
	values.Initialize
	If Level <= 6 Then
		Dim patterns() As String = Array As String("ABABAB", "ABABA", "AABAAB", "ABBABB", "ABCABC", "ABACABAC")
		Dim pattern As String = patterns(Level - 1)
		Dim groups() As String = Array As String("shapes", "fruits", "animals")
		Dim group As List = LearnItems.IdsOf(groups(Rnd(0, groups.Length)))
		Dim chosen As List = LearnItems.PickSome(group, 4, "")
		For i = 0 To pattern.Length - 1
			values.Add(chosen.Get("ABC".IndexOf(pattern.CharAt(i))))
		Next
		Dim last As String = values.Get(values.Size - 1)
		Dim q As QuizQuestion = NewQuestion(Lang.T("What comes next?"), "row", RowText(values), "picture", last)
		For Each other As String In LearnItems.PickSome(chosen, 3, last)
			q.Answers.Add(other)
		Next
		Return q
	End If
	Dim steps() As Int = Array As Int(1, 2, 5, 3)
	Dim jump As Int = steps(Level - 7)
	Dim first As Int = Rnd(1, 9) * IIf(jump = 5, 5, 1)
	If Level = 8 And Rnd(0, 2) = 1 Then
		jump = -2
		first = Rnd(10, 21)
	End If
	For i = 0 To 4
		values.Add(first + i * jump)
	Next
	Dim result As Int = first + 4 * jump
	Dim q2 As QuizQuestion = NewQuestion(Lang.T("What comes next?"), "row", RowText(values), "text", result)
	AddNumbers(q2, result, 4, 0)
	Return q2
End Sub

'The last value is the answer, so it is left out.
Private Sub RowText (Values As List) As String
	Dim sb As StringBuilder
	sb.Initialize
	For i = 0 To Values.Size - 2
		If i > 0 Then sb.Append(",")
		sb.Append(Values.Get(i))
	Next
	Return sb.ToString
End Sub

Private Sub MakeCompare (Level As Int) As QuizQuestion
	Dim most() As Int = Array As Int(3, 4, 5, 6, 8, 9, 12, 20, 50, 100)
	Dim biggest As Int = most(Level - 1)
	Dim a As Int = Rnd(2, biggest + 1)
	Dim b As Int = Rnd(1, a)
	If Level > 3 And Level < 8 Then b = Max(1, a - Rnd(1, 4))
	Dim more As Boolean = Level < 3 Or Rnd(0, 2) = 0
	Dim correct As Int = a
	Dim wrong As Int = b
	If more = False Then
		correct = b
		wrong = a
	End If
	If Level > 7 Then
		Dim numberPrompt As String = Lang.T("Which number is bigger?")
		If more = False Then numberPrompt = Lang.T("Which number is smaller?")
		Dim n As QuizQuestion = NewQuestion(numberPrompt, "none", "", "text", correct)
		n.Answers.Add(wrong & "")
		Return n
	End If
	Dim prompt As String = Lang.T("Where are there more?")
	If more = False Then prompt = Lang.T("Where are there fewer?")
	Dim id As String = AnyOf(LearnItems.PickSome(LearnItems.IdsOf("fruits"), 12, "mafura"))
	Dim q As QuizQuestion = NewQuestion(prompt, "none", id, "count", id & ":" & correct)
	q.Answers.Add(id & ":" & wrong)
	Return q
End Sub
