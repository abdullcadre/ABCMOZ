B4A=true
Group=Default Group
ModulesStructureVersion=1
Type=Class
Version=13.4
@EndOfDesignText@
' ############################################################
' autor: @Abdullcadre (https://www.b4x.com/android/forum/members/abdull-cadre.115614/)
' Date: 08/04/2026
' Version: 1.3.0
' Description: optimized Word Game with View Animations to mask loading times.
' Uses Alpha animations to provide a smooth transition after content is ready.
' ############################################################

Sub Class_Globals
	' UI Components
	Private Root As B4XView
	Private xui As XUI
	Private SD_Keyboard1 As SD_Keyboard
	Private AC_WordGameView1 As AC_WordGameView  
	' Views from Layout
	Private imgDisplay As B4XView
	Private lblScore As Label 
	' Game Logic
	Private availableIDs As List
	Private currentItemName As String
	Private hiddenInput As EditText
	Private currentCategory As String = "ANIMALS"
End Sub

Public Sub Initialize As Object
	Return Me
End Sub

Public Sub SetCategory(Category As String)
	currentCategory = Category.ToUpperCase
End Sub

Private Sub B4XPage_Created (Root1 As B4XView)
	Root = Root1
	Root.LoadLayout("animal")
	InitializeGameComponents
End Sub

Private Sub B4XPage_Appear
	Utils.SetStatusNavBarColor(0xff4AB5FD, 0xff237843)
	Utils.SetSystemBarsMode("light") 
End Sub

Sub openGame
	Log(currentCategory)
	ResetAvailableItems
	RefreshScoreDisplay(False) 
	' Iniciamos o carregamento com a UI escondida para evitar o "pop-in"
	HideGameUI
	LoadNextItem
End Sub

Private Sub InitializeGameComponents
	SD_Keyboard1.SpecialKeyFont = xui.CreateMaterialIcons(22)
	SD_Keyboard1.GetBase.SetColorAndBorder(0xff237843, 0dip, Colors.Transparent, 8dip)
	hiddenInput.Initialize("HiddenInput")
	Root.AddView(hiddenInput, 0, 0, 10dip, 10dip)
	hiddenInput.Visible = False
End Sub

' ############################################################
' ANIMATION LOGIC (O Segredo da Fluidez)
' ############################################################

Private Sub HideGameUI
	imgDisplay.Alpha = 0
	AC_WordGameView1.mBase.Alpha = 0
	SD_Keyboard1.GetBase.Alpha = 0
End Sub

Private Sub ShowGameUI
	' Faz as views aparecerem suavemente em 400ms
	imgDisplay.SetLayoutAnimated(100, imgDisplay.Left, imgDisplay.Top, imgDisplay.Width, imgDisplay.Height)
	imgDisplay.Alpha = 1
	
	AC_WordGameView1.mBase.SetLayoutAnimated(100, AC_WordGameView1.mBase.Left, AC_WordGameView1.mBase.Top, AC_WordGameView1.mBase.Width, AC_WordGameView1.mBase.Height)
	AC_WordGameView1.mBase.Alpha = 1
	
	SD_Keyboard1.GetBase.SetLayoutAnimated(100, SD_Keyboard1.GetBase.Left, SD_Keyboard1.GetBase.Top, SD_Keyboard1.GetBase.Width, SD_Keyboard1.GetBase.Height)
	SD_Keyboard1.GetBase.Alpha = 1
End Sub

' ############################################################
' GAMEPLAY FLOW (REVISADO)
' ############################################################

Private Sub LoadNextItem
	If availableIDs.Size = 0 Then
		HandleGameCompletion
		Return
	End If

	Dim listIndex As Int = Rnd(0, availableIDs.Size)
	Dim itemID As Int = availableIDs.Get(listIndex)
	
	currentItemName = Starter.sqlCurio.ExecQuerySingleResult2( _
		"SELECT item_name FROM tbl_content WHERE id = ?", Array As String(itemID))
	
	availableIDs.RemoveAt(listIndex)
	UpdateGameUI(currentItemName)
End Sub

Private Sub UpdateGameUI(ItemName As String)
	' 1. Reseta o estado visual
	HideGameUI
	AC_WordGameView1.ClearAll
	
	' 2. Sleep curto para garantir que o banco liberou a query
'	Sleep(50)
	
	' 3. Carrega os dados pesados
	AC_WordGameView1.SetWord(ItemName)
	LoadItemImage(ItemName)
	SetupAlphabetKeyboard(ItemName)
	
	' 4. Espera o final do ciclo da UI e mostra tudo animado
'	Sleep(100)
	ShowGameUI
End Sub

' ############################################################
' DATABASE & UTILS
' ############################################################

Private Sub ResetAvailableItems
	If Not(availableIDs.IsInitialized) Then availableIDs.Initialize
	availableIDs.Clear
	
	Try
		Dim rs As ResultSet = Starter.sqlCurio.ExecQuery2( _
			"SELECT id FROM tbl_content WHERE category = ? AND status = 0", _
			Array As String(currentCategory))
			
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
		Dim completed As Int = Starter.GetTotalPoints(currentCategory)
		If lblScore.IsInitialized Then
			lblScore.Text = completed
			If ShowEffect Then 
				Utils.Celebrate2(Me,Root,lblScore,"win")
			End If
		End If
	Catch
		Log("Error updating score: " & LastException.Message)
	End Try
End Sub

Private Sub LoadItemImage(ItemName As String)
	Log(ItemName)
	Try
		Dim cleanName As String = Utils.NormalizeFileName(ItemName).ToLowerCase
		Dim fileName As String = cleanName & ".png"
		Log(fileName)
		If Not(File.Exists(File.DirAssets, fileName)) Then fileName = "card4.png"
		
		imgDisplay.SetBitmap(xui.LoadBitmapResize(File.DirAssets, fileName, imgDisplay.Width, imgDisplay.Height, True))
	Catch
		Log("Image Error: " & ItemName)
	End Try
End Sub

Private Sub SetupAlphabetKeyboard(Word As String)
	Dim Ck As CustomKey
	Ck.Initialize
	Dim MyLetters As List = Utils.GenerateLetterSalad(Word)
	
	For i = 0 To 15 Step 4
		Dim Row(4) As String
		For j = 0 To 3 : Row(j) = MyLetters.Get(i + j) : Next
			Ck.AddSimpleCharToNewRow(Row)
		Next
		
		SD_Keyboard1.SetKeyboard(hiddenInput, "GameKeyboard", Ck, True, hiddenInput)
		SD_Keyboard1.ShifOn(True)
		SD_Keyboard1.Invalidate
	End Sub

' ############################################################
' EVENTS
' ############################################################

Private Sub SD_Keyboard1_Digit(Key As String)
'	Utils.PlayFeedback(Me,"click.wav")
	Dim CleanKey As String = Key.Trim
	If IsLetter(CleanKey) Then
		AC_WordGameView1.AddChar(CleanKey)
	Else If CleanKey = "" Then
		AC_WordGameView1.Backspace
	End If
	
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
	Starter.sqlCurio.ExecNonQuery2( _
		"UPDATE tbl_content SET status = 1 WHERE item_name = ? AND category = ?", _
		Array As Object(Word, currentCategory))
	Utils.Celebrate2(Me,Root,Null,"win")
'	rain_effect.Celebrate(rain_effect.MODE_EXPLOSION)
	RefreshScoreDisplay(True)
	
	Sleep(2000)
	' Esconde para carregar o próximo sem o usuário ver a troca brusca
	HideGameUI
	LoadNextItem
End Sub

Private Sub ProcessFailure
	Utils.Celebrate2(Me,Root,Null,"loser")
	AC_WordGameView1.Shake
	Sleep(800)
	AC_WordGameView1.ClearAll
End Sub

Sub IsLetter (c As String) As Boolean
	Return Regex.IsMatch("\p{L}", c)
End Sub

Private Sub ImageView1back_Click
	Utils.PlayFeedback(Me,"click.wav")
	B4XPages.ShowPage("home")
	B4XPages.ClosePage(Me)
End Sub

Private Sub HandleGameCompletion
	Starter.ResetCategoryProgress(currentCategory)
	B4XPages.ShowPageAndRemovePreviousPages("vitoryscreen")
	B4XPages.ClosePage(Me)
End Sub


' ############################################################
' HELP LOGIC
' ############################################################

Public Sub Help
	' 1. Verifica se existe uma palavra ativa
	If currentItemName = "" Then Return
	
	' 2. Limpa o que o usuário já digitou para evitar sobreposição errada
	AC_WordGameView1.ClearAll
	
	' 3. Define a regra: palavras com mais de 5 letras revelam 2, senão 1.
	' Você pode ajustar esse número (5) conforme achar melhor.
	Dim lettersToReveal As Int = 1
	If currentItemName.Length > 5 Then
		lettersToReveal = 2
	End If
	
	If currentItemName.Length > 7 Then
		lettersToReveal = 4
	End If
	
	' 4. Insere as letras na View
	' Extraímos a substring do início do nome do item
	Dim hint As String = currentItemName.SubString2(0, lettersToReveal)
	
	' 5. Adicionamos letra por letra na View para manter a consistência da animação/lógica
	For i = 0 To hint.Length - 1
		Dim c As String = hint.CharAt(i)
		AC_WordGameView1.AddChar(c.ToUpperCase)
	Next
	
	' Opcional: Você pode cobrar "moedas" ou limitar o uso aqui
	Log("Help used for: " & currentItemName & " | Revealed: " & hint)
End Sub

Private Sub Button1Help_Click
	Utils.PlayFeedback(Me,"click.wav")
	Help
End Sub