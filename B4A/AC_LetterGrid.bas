B4A=true
Group=Default Group
ModulesStructureVersion=1
Type=Class
Version=13.4
@EndOfDesignText@
' ==========================================================
' autor: @Abdullcadre (https://www.b4x.com/android/forum/members/abdull-cadre.115614/)
' Date: 05/04/2026
' Version: 1.6.0
' Description: Optimized Grid for Alphabet and Numbers. 
'              Uses Bitmap Caching to prevent lag during FillGrid.
' ==========================================================

Sub Class_Globals
	Private Root As B4XView 'ignore
	Private xui As XUI 'ignore
    
	' UI Components
	Private clvAlphabet As CustomListView
	Private Label1, Label2, Label3, Label4, Label5 As B4XView
	Private GameSound As MediaPlayer
    
	' Constants
	Private Const ITEMS_PER_ROW As Int = 5
    
	' State
	Public CurrentCategory As String = "ALPHABET"
    
	' CACHE DE BITMAPS (O segredo da performance)
	Private bmpLocked As B4XBitmap
	Private bmpUnlocked As B4XBitmap
End Sub

Public Sub Initialize As Object
	Return Me
End Sub

Private Sub B4XPage_Created (Root1 As B4XView)
	Root = Root1
	Root.LoadLayout("letrasGrelha")
	InitializeResources
	PreloadBitmaps ' Carrega as imagens na memória uma única vez
End Sub

' ==========================================================
' Optimization: Pre-loading
' ==========================================================

Private Sub PreloadBitmaps
	' Carregamos e redimensionamos apenas UMA VEZ para a memória
	' Isso evita que o app leia o arquivo do disco 50 vezes no loop
	Dim size As Int = 55dip
	If File.Exists(File.DirAssets, "fundobloquead.png") Then
		bmpLocked = xui.LoadBitmapResize(File.DirAssets, "fundobloquead.png", size, size, True)
	End If
    
	If File.Exists(File.DirAssets, "fundogrelha.png") Then
		bmpUnlocked = xui.LoadBitmapResize(File.DirAssets, "fundogrelha.png", size, size, True)
	End If
End Sub

Private Sub InitializeResources
	If GameSound.IsInitialized = False Then GameSound.Initialize2("GameSound")
End Sub

' ==========================================================
' Grid Logic (Optimized)
' ==========================================================

Public Sub SetCategory(Category As String)
	CurrentCategory = Category.ToUpperCase
End Sub

Sub FillGrid
	clvAlphabet.Clear
    
	' Query otimizada
	Dim rs As ResultSet = Starter.sqlCurio.ExecQuery2("SELECT id, status FROM tbl_items WHERE category = ? ORDER BY (id + 0), id ASC", Array As String (CurrentCategory))
    
	Dim allItems As List : allItems.Initialize
	Do While rs.NextRow
		allItems.Add(CreateMap("id": rs.GetString("id"), "locked": (rs.GetInt("status") = 1)))
	Loop
	rs.Close
	
	' Processamento em lotes
	For i = 0 To allItems.Size - 1 Step ITEMS_PER_ROW
		Dim RowData As Map : RowData.Initialize
		For j = 0 To ITEMS_PER_ROW - 1
			Dim idx As Int = i + j
			If idx < allItems.Size Then
				RowData.Put("item" & j, allItems.Get(idx))
			End If
		Next
		
		' Adicionamos usando um painel base para evitar overhead do CLV
		clvAlphabet.Add(CreateRow(RowData), "")
	Next
End Sub

Private Sub CreateRow(DataMap As Map) As B4XView
	Dim pBase As B4XView = xui.CreatePanel("")
	Dim RowHeight As Int = 60dip
    
	' IMPORTANTE: Layouts complexos no LoadLayout dentro de loops causam lag.
	' card_letter deve ser o mais simples possível.
	pBase.SetLayoutAnimated(0, 0, 0, clvAlphabet.AsView.Width, RowHeight)
	pBase.LoadLayout("card_letter")
    
	Dim Labels() As B4XView = Array As B4XView(Label1, Label2, Label3, Label4, Label5)

	For i = 0 To ITEMS_PER_ROW - 1
		Dim currLabel As B4XView = Labels(i)
		Dim Key As String = "item" & i
        
		If DataMap.ContainsKey(Key) Then
			Dim Item As Map = DataMap.Get(Key)
			Dim ID As String = Item.Get("id")
			Dim IsLocked As Boolean = Item.Get("locked")
            
			currLabel.Visible = True
			currLabel.Text = IIf(IsLocked, "", ID)
			currLabel.Tag = IIf(IsLocked, "LOCKED", ID)
            
			' PERFORMANCE: Usando o cache em vez de carregar do disco
			currLabel.Height = currLabel.Width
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

' ==========================================================
' Actions & Events
' ==========================================================

Public Sub UnlockItem(ItemID As String)
	Try
		Starter.sqlCurio.ExecNonQuery2("UPDATE tbl_items SET status = 0 WHERE id = ? AND category = ?", Array(ItemID, CurrentCategory))
		FillGrid
	Catch
		Log("Error unlocking: " & LastException)
	End Try
End Sub

Private Sub letra_Click
	Dim View As B4XView = Sender
	Dim TagValue As String = View.Tag
    
	If TagValue <> "LOCKED" Then
		Dim pg As AC_PlayLetters = B4XPages.GetPage("PlayLetters")
		pg.CurrentItem = TagValue
		pg.GameMode = CurrentCategory
		B4XPages.ShowPage("PlayLetters")
		pg.OpenGame
	End If
End Sub

Private Sub ImageView1back_Click
	B4XPages.ClosePage(Me)
End Sub