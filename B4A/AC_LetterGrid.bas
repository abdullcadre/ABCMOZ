B4A=true
Group=Default Group
ModulesStructureVersion=1
Type=Class
Version=13.4
@EndOfDesignText@
' ==========================================================
' autor: @Abdullcadre (https://www.b4x.com/android/forum/members/abdull-cadre.115614/)
' Date: 28/03/2026
' Version: 1.2.0
' Description: Manages the alphabet grid, handling SQLite persistence 
'              for unlocked letters and navigation to games.
' ==========================================================

Sub Class_Globals
	Private Root As B4XView 'ignore
	Private xui As XUI 'ignore
    
	' UI Components
	Private clvAlphabet As CustomListView
     
	' Card Layout Views (card_letter.bal)
	Private Label1, Label2, Label3, Label4, Label5 As B4XView
    
	' Database & Media
	Private sqlAlphabet As SQL
	Private GameSound As MediaPlayer
    
	' Constants
	Private Const ITEMS_PER_ROW As Int = 5
	Private Const DB_NAME As String = "curio_learning1.db"
End Sub

Public Sub Initialize As Object
	Return Me
End Sub

Private Sub B4XPage_Created (Root1 As B4XView)
	Root = Root1
	Root.LoadLayout("letrasGrelha")
    
	InitializeResources
	InitDatabase
	FillAlphabetGrid
End Sub

Private Sub B4XPage_Appear
	ApplyTheme
End Sub

' ==========================================================
' Initialization & Database
' ==========================================================

Private Sub InitializeResources
	GameSound.Initialize2("GameSound")
End Sub

Private Sub ApplyTheme
	Utils.SetStatusNavBarColor(0xff4AB5FD, 0xff237843)
	Utils.SetSystemBarsMode("light")
	Utils.SetSystemBarsMode("lightnav")
End Sub

Public Sub InitDatabase
    #if DEBUG
	' File.Delete(xui.DefaultFolder, DB_NAME) ' Uncomment to reset during tests
    #end if
 
	If sqlAlphabet.IsInitialized = False Then
		sqlAlphabet.Initialize(File.DirInternal, DB_NAME, True)
	End If
    
	sqlAlphabet.ExecNonQuery("CREATE TABLE IF NOT EXISTS tbl_alphabet (letter TEXT PRIMARY KEY, status INTEGER)")
    
	Dim count As Int = sqlAlphabet.ExecQuerySingleResult("SELECT count(*) FROM tbl_alphabet")
	If count = 0 Then PopulateDefaultAlphabet
End Sub

Private Sub PopulateDefaultAlphabet
	Dim Alphabet As String = "ABCDEFGHIJKLMNOPQRSTUVWXYZ"
	sqlAlphabet.BeginTransaction
	Try
		For i = 0 To Alphabet.Length - 1
			Dim letter As String = Alphabet.CharAt(i)
			' Status: 0 = Unlocked, 1 = Locked (Only 'A' starts unlocked)
			Dim initialStatus As Int = IIf(letter = "A", 0, 1)
			sqlAlphabet.ExecNonQuery2("INSERT INTO tbl_alphabet VALUES (?, ?)", Array As Object(letter, initialStatus))
		Next
		sqlAlphabet.TransactionSuccessful
	Catch
		Log("DB Error: " & LastException)
	End Try
	sqlAlphabet.EndTransaction
End Sub

' ==========================================================
' Grid Logic
' ==========================================================

Sub FillAlphabetGrid
	clvAlphabet.Clear
    
	Dim rs As ResultSet = sqlAlphabet.ExecQuery("SELECT * FROM tbl_alphabet ORDER BY letter ASC")
	Dim allItems As List : allItems.Initialize
	
	Do While rs.NextRow
		allItems.Add(CreateMap("letter": rs.GetString("letter"), "locked": (rs.GetInt("status") = 1)))
	Loop
	rs.Close

	For i = 0 To allItems.Size - 1 Step ITEMS_PER_ROW
		Dim RowData As Map : RowData.Initialize
		
		For j = 0 To ITEMS_PER_ROW - 1
			Dim idx As Int = i + j
			If idx < allItems.Size Then
				RowData.Put("item" & j, allItems.Get(idx))
			End If
		Next
		clvAlphabet.Add(CreateAlphabetRow(RowData), "")
	Next
End Sub

Private Sub CreateAlphabetRow(DataMap As Map) As B4XView
	Dim pBase As B4XView = xui.CreatePanel("")
	Dim RowHeight As Int = 58dip
    Dim size As Int=55dip
	pBase.SetLayoutAnimated(0, 0, 0, clvAlphabet.AsView.Width, RowHeight)
	pBase.LoadLayout("card_letter")
    
	Dim LetterLabels() As B4XView = Array As B4XView(Label1, Label2, Label3, Label4, Label5)

	For i = 0 To ITEMS_PER_ROW - 1
		Dim CurrentLabel As B4XView = LetterLabels(i)
		Dim Key As String = "item" & i
        
		If DataMap.ContainsKey(Key) Then
			Dim Item As Map = DataMap.Get(Key)
			Dim Letter As String = Item.Get("letter")
			Dim IsLocked As Boolean = Item.Get("locked") 
			CurrentLabel.Visible = True
			CurrentLabel.Text = IIf(IsLocked, "", Letter)
			CurrentLabel.Tag = IIf(IsLocked, "LOCKED", Letter)
'			Log(IsLocked)
			Dim BmpName As String = IIf(IsLocked, "fundoBloqueado.png", "fundoGrelha.png")
'			Log(BmpName)
'			Log(CurrentLabel.Width)
'			Log(CurrentLabel.Height)
			Log(BmpName&" - "&File.Exists(File.DirAssets, BmpName))
			If File.Exists(File.DirAssets, BmpName) Then 
				CurrentLabel.SetBitmap(xui.LoadBitmapResize(File.DirAssets, BmpName,size, size, True))
			End If
		Else
			CurrentLabel.Visible = False
		End If
	Next
	Return pBase
End Sub

' ==========================================================
' Public Actions
' ==========================================================

Public Sub UnlockLetter(LetterToUnlock As String)
	Try
		sqlAlphabet.ExecNonQuery2("UPDATE tbl_alphabet SET status = 0 WHERE letter = ?", Array(LetterToUnlock))
		FillAlphabetGrid
	Catch
		Log("Error unlocking: " & LastException)
	End Try
End Sub

' ==========================================================
' Events
' ==========================================================

Private Sub PlayFeedback(SoundFile As String)
	If GameSound.IsPlaying Then GameSound.Stop
	GameSound.Load(File.DirAssets, SoundFile)
	GameSound.Play
End Sub

Private Sub letra_Click
	Dim View As B4XView = Sender
	Dim TagValue As String = View.Tag
    
	If TagValue = "LOCKED" Then
		PlayFeedback("locked.wav")
	Else
		PlayFeedback("click.wav")
		Dim PlayLettersPage As AC_PlayLetters = B4XPages.GetPage("PlayLetters")
		PlayLettersPage.letra = TagValue
		B4XPages.ShowPage("PlayLetters")
		PlayLettersPage.openGame
	End If
End Sub

Private Sub ImageView1back_Click
	PlayFeedback("click.wav")
	B4XPages.ClosePage(Me)
End Sub

' Generic handlers for menus
Private Sub game_Click
	PlayFeedback("click.wav")
End Sub

Private Sub bottommenu_Click
	PlayFeedback("click.wav")
End Sub