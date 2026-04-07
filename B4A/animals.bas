B4A=true
Group=Default Group
ModulesStructureVersion=1
Type=Class
Version=13.4
@EndOfDesignText@
' ############################################################
' autor: @Abdullcadre (https://www.b4x.com/android/forum/members/abdull-cadre.115614/)
' Date: 07/04/2026
' Version: 1.0.2
' Description: Main logic for the Animal Word Guessing Game with improved flow and scoring.
' ############################################################

Sub Class_Globals
	' UI Components
	Private Root As B4XView
	Private xui As XUI
	Private SD_Keyboard1 As SD_Keyboard
	Private AC_WordGameView1 As AC_WordGameView
	Private rain_effect As rain
	
	' Views from Layout
	Private imgAnimal As B4XView
	Private lblScore As Label
	
	' Game Logic
	Private availableIDs As List
	Private currentAnimalName As String
	Private hiddenInput As EditText
End Sub

Public Sub Initialize As Object
	Return Me
End Sub

Private Sub B4XPage_Created (Root1 As B4XView)
	Root = Root1
	Root.LoadLayout("animal")
	
	InitializeGameComponents
	ResetAvailableAnimals
	
	' Carrega o score inicial sem o efeito de explosão de texto
	RefreshScoreDisplay(False)
	LoadNextAnimal
End Sub

Private Sub InitializeGameComponents
	' Setup effects and keyboard visual
	rain_effect.Initialize(Root)
	
	SD_Keyboard1.SpecialKeyFont = xui.CreateMaterialIcons(22)
	SD_Keyboard1.GetBase.SetColorAndBorder(0xff237843, 0dip, Colors.Transparent, 8dip)
	
	' Setup Invisible Input (Anchor for SD_Keyboard)
	hiddenInput.Initialize("HiddenInput")
	Root.AddView(hiddenInput, 0, 0, 10dip, 10dip)
	hiddenInput.Visible = False
End Sub

' ############################################################
' DATABASE & SCORE LOGIC
' ############################################################

Private Sub ResetAvailableAnimals
	If Not(availableIDs.IsInitialized) Then availableIDs.Initialize
	availableIDs.Clear
	
	Try
		Dim rs As ResultSet = Starter.sqlCurio.ExecQuery("SELECT id FROM animals WHERE vencido = 0")
		Do While rs.NextRow
			availableIDs.Add(rs.GetInt("id"))
		Loop
		rs.Close
	Catch
		Log("Error accessing database: " & LastException.Message)
	End Try
End Sub

Private Sub RefreshScoreDisplay(ShowEffect As Boolean)
	Try
	
	 
		Dim completed As Int = Starter.sqlCurio.ExecQuerySingleResult("SELECT count(*) FROM animals WHERE vencido = 1")
If lblScore.IsInitialized Then lblScore.Text = completed 
		If ShowEffect Then
	If lblScore.IsInitialized Then rain_effect.Celebrate2("+1", lblScore) 
		End If
	Catch
		Log("Error updating score: " & LastException.Message)
	End Try
End Sub

' ############################################################
' GAMEPLAY FLOW
' ############################################################

Private Sub LoadNextAnimal
	' Verifica se o jogo acabou
	If availableIDs.Size = 0 Then
		HandleGameCompletion
		Return
	End If

	' Random selection
	Dim listIndex As Int = Rnd(0, availableIDs.Size)
	Dim animalID As Int = availableIDs.Get(listIndex)
	
	currentAnimalName = Starter.sqlCurio.ExecQuerySingleResult2("SELECT name FROM animals WHERE id = ?", Array As String(animalID))
	availableIDs.RemoveAt(listIndex)
	
	UpdateGameUI(currentAnimalName)
End Sub

Private Sub HandleGameCompletion
	Log("Game Cycle Complete!")
	Starter.sqlCurio.ExecNonQuery("UPDATE animals SET vencido = 0") 
	ResetAvailableAnimals
	LoadNextAnimal 
	B4XPages.ShowPageAndRemovePreviousPages("vitoryscreen")
	B4XPages.ClosePage(Me) 
End Sub

Private Sub UpdateGameUI(AnimalName As String)
	AC_WordGameView1.ClearAll
	AC_WordGameView1.SetWord(AnimalName) 
	LoadAnimalImage(AnimalName)
	SetupAlphabetKeyboard(AnimalName)
End Sub

Private Sub LoadAnimalImage(AnimalName As String)
	Try
		Dim cleanName As String = Utils.NormalizeFileName(AnimalName).ToLowerCase
		Dim fileName As String = cleanName & ".png"
		
		' Check if file exists, else use default
		If Not(File.Exists(File.DirAssets, fileName)) Then
			fileName = "card4.png"
		End If
		
		imgAnimal.SetBitmap(xui.LoadBitmapResize(File.DirAssets, fileName, imgAnimal.Width, imgAnimal.Height, True))
	Catch
		Log("Image Error: " & AnimalName)
	End Try
End Sub

Private Sub SetupAlphabetKeyboard(Word As String)
	Dim Ck As CustomKey
	Ck.Initialize
	
	Dim MyLetters As List = Utils.GenerateLetterSalad(Word)
	
	' Fill 4x4 Grid
	For i = 0 To 15 Step 4
		Dim Row(4) As String
		For j = 0 To 3
			Row(j) = MyLetters.Get(i + j)
		Next
		Ck.AddSimpleCharToNewRow(Row)
	Next
	
	SD_Keyboard1.SetKeyboard(hiddenInput, "GameKeyboard", Ck, True, hiddenInput)
	SD_Keyboard1.ShifOn(True) ' Force Uppercase
	SD_Keyboard1.Invalidate
End Sub

' ############################################################
' EVENTS
' ############################################################

Private Sub SD_Keyboard1_Digit(Key As String)
	Dim CleanKey As String = Key.Trim
	
	If IsLetter(CleanKey) Then
		AC_WordGameView1.AddChar(CleanKey)
	Else If CleanKey = "" Then
		AC_WordGameView1.Backspace
	End If
	
	' UX: Keep Shift Always On
	If Not(SD_Keyboard1.ShiftStatus) Then
		SD_Keyboard1.ShifOn(True)
		SD_Keyboard1.Invalidate
	End If
End Sub

Sub AC_WordGameView1_Finished (FullWord As String, Success As Boolean)
	If Success Then
		ProcessVictory(FullWord)
	Else
		ProcessFailure
	End If
End Sub

Private Sub ProcessVictory(Word As String)
	' 1. Update DB
	Starter.sqlCurio.ExecNonQuery2("UPDATE animals SET vencido = 1 WHERE name = ?", Array As Object(Word))
	
	' 2. Visual Effects
	rain_effect.Celebrate(rain_effect.MODE_EXPLOSION)
	RefreshScoreDisplay(True)
	
	' 3. Wait and Load Next
	Sleep(2000)
	LoadNextAnimal
End Sub

Private Sub ProcessFailure
	AC_WordGameView1.Shake
	Sleep(500)
	AC_WordGameView1.ClearAll
End Sub

' ############################################################
' UTILS & UI
' ############################################################

Sub IsLetter (c As String) As Boolean
	Return Regex.IsMatch("\p{L}", c)
End Sub

Private Sub B4XPage_Appear
	Utils.SetStatusNavBarColor(0xff4AB5FD, 0xff237843)
	Utils.SetSystemBarsMode("light")
	RefreshScoreDisplay(False)
End Sub

Private Sub ImageView1back_Click
	B4XPages.ShowPage("home")
	B4XPages.ClosePage(Me)
End Sub