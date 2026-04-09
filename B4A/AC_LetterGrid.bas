B4A=true
Group=Default Group
ModulesStructureVersion=1
Type=Class
Version=13.4
@EndOfDesignText@
' ############################################################
' autor: @Abdullcadre (https://www.b4x.com/android/forum/members/abdull-cadre.115614/)
' Date: 08/04/2026
' Version: 1.7.0
' Description: Optimized Grid for Alphabet and Numbers. 
' Uses Bitmap Caching and unified database structure (tbl_content).
' ############################################################

Sub Class_Globals
	Private Root As B4XView
	Private xui As XUI
    
	' UI Components
	Private clvAlphabet As CustomListView
	Private Label1, Label2, Label3, Label4, Label5 As B4XView 
    
	' Constants
	Private Const ITEMS_PER_ROW As Int = 5
    
	' State
	Public CurrentCategory As String = "ALPHABET"
    
	' BITMAP CACHE (Performance boost)
	Private bmpLocked As B4XBitmap
	Private bmpUnlocked As B4XBitmap
End Sub

Public Sub Initialize As Object
	Return Me
End Sub

Private Sub B4XPage_Created (Root1 As B4XView)
	Root = Root1
	Root.LoadLayout("letrasGrelha")
	PreloadBitmaps
End Sub

Private Sub B4XPage_Appear
	' Refresh grid every time we return to this page
'	FillGrid
End Sub

' ############################################################
' OPTIMIZATION: PRE-LOADING
' ############################################################

Private Sub PreloadBitmaps
	' Prevents disk I/O lag during list scrolling
	Dim size As Int = 55dip
	If File.Exists(File.DirAssets, "fundobloquead.png") Then
		bmpLocked = xui.LoadBitmapResize(File.DirAssets, "fundobloquead.png", size, size, True)
	End If
    
	If File.Exists(File.DirAssets, "fundogrelha.png") Then
		bmpUnlocked = xui.LoadBitmapResize(File.DirAssets, "fundogrelha.png", size, size, True)
	End If
End Sub
 
' ############################################################
' GRID LOGIC (OPTIMIZED)
' ############################################################

Public Sub SetCategory(Category As String)
	CurrentCategory = Category.ToUpperCase
End Sub

Sub FillGrid
	clvAlphabet.Clear
    
	' Optimized query for unified table
	' ORDER BY (item_name + 0) ensures numbers are sorted 1, 2, 10 instead of 1, 10, 2
	Dim query As String = "SELECT item_name, status FROM tbl_content WHERE category = ? ORDER BY (item_name + 0), item_name ASC"
	Dim rs As ResultSet = Starter.sqlCurio.ExecQuery2(query, Array As String(CurrentCategory))
    
	Dim allItems As List : allItems.Initialize
	Do While rs.NextRow
		' status 0 = unlocked, status 1 = locked (per your logic)
		allItems.Add(CreateMap("id": rs.GetString("item_name"), "locked": (rs.GetInt("status") = 0)))
	Loop
	rs.Close
	
	' Batch row processing
	For i = 0 To allItems.Size - 1 Step ITEMS_PER_ROW
		Dim RowData As Map : RowData.Initialize
		For j = 0 To ITEMS_PER_ROW - 1
			Dim idx As Int = i + j
			If idx < allItems.Size Then
				RowData.Put("item" & j, allItems.Get(idx))
			End If
		Next
		clvAlphabet.Add(CreateRow(RowData), "")
	Next
End Sub

Private Sub CreateRow(DataMap As Map) As B4XView
	Dim pBase As B4XView = xui.CreatePanel("")
	Dim RowHeight As Int = 65dip ' Adjusted for spacing
    
	pBase.SetLayoutAnimated(0, 0, 0, clvAlphabet.AsView.Width, RowHeight)
	pBase.LoadLayout("card_letter")
    
	Dim Labels() As B4XView = Array As B4XView(Label1, Label2, Label3, Label4, Label5)

	For i = 0 To ITEMS_PER_ROW - 1
		Dim currLabel As B4XView = Labels(i)
		Dim Key As String = "item" & i
        
		If DataMap.ContainsKey(Key) Then
			Dim Item As Map = DataMap.Get(Key)
			Dim ItemID As String = Item.Get("id")
			Dim IsLocked As Boolean = Item.Get("locked")
'			Log("ItemID: "&ItemID)
'			Log("Key: "&Key)
		If ItemID="A" Or ItemID="1" Then
				Dim IsLocked As Boolean=False
			End If
            
			currLabel.Visible = True
			currLabel.Text = IIf(IsLocked, "", ItemID)
			currLabel.Tag = IIf(IsLocked, "LOCKED", ItemID)
            
			' Apply Cached Bitmaps
			If IsLocked Then
				If bmpLocked.IsInitialized Then currLabel.SetBitmap(bmpLocked)
			Else
				If bmpUnlocked.IsInitialized Then currLabel.SetBitmap(bmpUnlocked)
			End If
		Else
			currLabel.Visible = False
		End If
	Next
	Return pBase
End Sub

' ############################################################
' ACTIONS & EVENTS
' ############################################################

''' <summary>
''' Updates the status of an item to 'unlocked' (status 1) in the unified table.
''' </summary>
Public Sub UnlockItem(ItemID As String)
	Try
'		Log("UnlockItem: "&ItemID)
		Starter.sqlCurio.ExecNonQuery2("UPDATE tbl_content SET status = 1 WHERE item_name = ? AND category = ?", _
									  Array(ItemID, CurrentCategory))
		FillGrid
	Catch
		Log("Error unlocking item: " & LastException)
	End Try
End Sub

Private Sub letra_Click
	Dim View As B4XView = Sender
	Dim TagValue As String = View.Tag
	If TagValue <> "LOCKED" Then
		Utils.PlayFeedback(Me,"click.wav")
		' Logic to open game page
'		Dim pg As TraceChallenge = B4XPages.GetPage("TraceChallenge")
'		pg.CurrentItem = TagValue
'		pg.GameMode = CurrentCategory
'		B4XPages.ShowPage("PlayLetters")
'		pg.OpenGame
'		Log(CurrentCategory)
		' 1. Pega a instância da página
		Dim GameEnginePage As GameEngine = B4XPages.GetPage("GameEngine")
'		pg1.currentItemName = TagValue
		' 2. Configura a Categoria e o Modo desejado
		' Opções de Modo: "KEYBOARD", "TRACE" ou "CHOICE"
		GameEnginePage.SetupGame(CurrentCategory, "TRACE",TagValue)
    
		' 3. Prepara o jogo (carrega layout e banco)
		GameEnginePage.openGame

		B4XPages.ShowPage("GameEngine")



	Else
		Utils.PlayFeedback(Me,"locked.wav") 
		' Optional: Play a "locked" sound effect here
		Log("Item is locked.")
	End If
End Sub

Private Sub ImageView1back_Click
	Utils.PlayFeedback(Me,"click.wav")
	B4XPages.ClosePage(Me)
End Sub