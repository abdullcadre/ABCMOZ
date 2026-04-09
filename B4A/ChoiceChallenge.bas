B4A=true
Group=Default Group
ModulesStructureVersion=1
Type=Class
Version=13.4
@EndOfDesignText@
' ############################################################
' autor: @Abdullcadre (https://www.b4x.com/android/forum/members/abdull-cadre.115614/)
' Date: 08/04/2026
' Version: 1.5.0
' Description: Choice-based Quiz Page with Category support and Alpha animations.
' ############################################################

Sub Class_Globals
	Private Root As B4XView
	Private xui As XUI
    
	' Layout Views
	Private imgDisplay As B4XView
	Private lblScore As Label
	Private AC_ChoiceInput1 As AC_ChoiceInput
    
	' Game Logic
	Private availableIDs As List
	Private currentItemName As String
	Private currentCategory As String = "SIMBOLOS"
End Sub

Public Sub Initialize As Object
	Return Me
End Sub

' Chamado externamente para definir a categoria (ex: SHAPES, SIMBOLOS)
Public Sub SetCategory(Category As String)
	currentCategory = Category.ToUpperCase
End Sub

' Método principal chamado antes de ShowPage para preparar o jogo
Public Sub openGame
	Log("Opening Choice Game: " & currentCategory)
	ResetAvailableItems
	RefreshScoreDisplay(False)
    
	' Esconde a UI para evitar "pop-in" visual
	HideGameUI
    
	' Carrega o primeiro desafio
	LoadNextChallenge
End Sub

Private Sub B4XPage_Created (Root1 As B4XView)
	Root = Root1
	Root.LoadLayout("choice")
'	AC_ChoiceInput1.SetChallenge("MOEDA")
End Sub

' ############################################################
' GAMEPLAY FLOW
' ############################################################

Private Sub LoadNextChallenge
	If availableIDs.Size = 0 Then
		HandleGameCompletion
		Return
	End If

	Dim listIndex As Int = Rnd(0, availableIDs.Size)
	Dim itemID As Int = availableIDs.Get(listIndex)
    
	currentItemName = Starter.sqlCurio.ExecQuerySingleResult2( _
        "SELECT item_name FROM tbl_content WHERE id = ?", Array As String(itemID))
    
	availableIDs.RemoveAt(listIndex)
	UpdateUI(currentItemName)
End Sub

Private Sub UpdateUI(ItemName As String)
	Log(ItemName)
	' Configura os dados com a UI ainda invisível
	LoadItemImage(ItemName)
	AC_ChoiceInput1.SetChallenge(ItemName)
    
	' Mostra tudo suavemente
	ShowGameUI
End Sub

' ############################################################
' ANIMATIONS (Mantendo o seu padrão Alpha)
' ############################################################

Private Sub HideGameUI
	imgDisplay.Alpha = 0
	AC_ChoiceInput1.mBase.Alpha = 0
End Sub

Private Sub ShowGameUI
	imgDisplay.SetLayoutAnimated(300, imgDisplay.Left, imgDisplay.Top, imgDisplay.Width, imgDisplay.Height)
	imgDisplay.Alpha = 1
    
	AC_ChoiceInput1.mBase.SetLayoutAnimated(300, AC_ChoiceInput1.mBase.Left, AC_ChoiceInput1.mBase.Top, AC_ChoiceInput1.mBase.Width, AC_ChoiceInput1.mBase.Height)
	AC_ChoiceInput1.mBase.Alpha = 1
End Sub

' ############################################################
' EVENTS & LOGIC
' ############################################################

' Evento vindo da Custom View
Private Sub AC_ChoiceInput1_OptionSelected (Value As String, IsCorrect As Boolean)
	If IsCorrect Then
		ProcessVictory(Value)
	Else
		ProcessFailure
	End If
End Sub

Private Sub ProcessVictory(Word As String)
	Starter.sqlCurio.ExecNonQuery2( _
        "UPDATE tbl_content SET status = 1 WHERE item_name = ? AND category = ?", _
        Array As Object(Word, currentCategory))
    
	Utils.Celebrate2(Me, Root, Null, "win")
	RefreshScoreDisplay(True)
    
	Sleep(1500)
	HideGameUI
	LoadNextChallenge
End Sub

Private Sub ProcessFailure
	Utils.Celebrate2(Me, Root, Null, "loser")
	' Opcional: AC_ChoiceInput1.Shake (se implementado na classe da view)
	Log("Wrong choice!")
End Sub

' ############################################################
' DATABASE & UTILS
' ############################################################

Private Sub ResetAvailableItems
	If Not(availableIDs.IsInitialized) Then availableIDs.Initialize
	availableIDs.Clear
    
	Dim rs As ResultSet = Starter.sqlCurio.ExecQuery2( _
        "SELECT id FROM tbl_content WHERE category = ? AND status = 0", _
        Array As String(currentCategory))
        
	Do While rs.NextRow
		availableIDs.Add(rs.GetInt("id"))
	Loop
	rs.Close
End Sub

Private Sub RefreshScoreDisplay(ShowEffect As Boolean)
	Dim completed As Int = Starter.GetTotalPoints(currentCategory)
	lblScore.Text = completed
	If ShowEffect Then Utils.Celebrate2(Me, Root, lblScore, "win")
End Sub

Private Sub LoadItemImage(ItemName As String)
	Try
		Dim cleanName As String = Utils.NormalizeFileName(ItemName).ToLowerCase
		Dim fileName As String = cleanName & ".png"
		If Not(File.Exists(File.DirAssets, fileName)) Then fileName = "default_symbol.png"
		imgDisplay.SetBitmap(xui.LoadBitmapResize(File.DirAssets, fileName, imgDisplay.Width, imgDisplay.Height, True))
	Catch
		Log("Image Error: " & ItemName)
	End Try
End Sub

Private Sub HandleGameCompletion
	B4XPages.ShowPage("vitoryscreen")
End Sub

Private Sub ImageView1back_Click
	Utils.PlayFeedback(Me,"click.wav")
	B4XPages.ShowPage("home")
	B4XPages.ClosePage(Me)
End Sub