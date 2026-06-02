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
	Dim Root As B4XView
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
	Private bmpInprocess As B4XBitmap
	Private Label2tip As B4XView
	Private Label1title As B4XView
	Private Label1progress As Label
	Private ProgressBar1 As ProgressBar
	Private ImageView1 As B4XView
	Private ImageView1Close As ImageView
	Private ImageView2cert As B4XView
	Private Label1msg As B4XView
	Private Panel1certPanel As B4XView
	
	
	Dim isponed As Boolean=False
	Dim popup As B4XDialog
	Private Panel2 As Panel
	Private ImageView1help As ImageView
	Private ImageView1winner As ImageView
End Sub

Public Sub Initialize As Object
	Return Me
End Sub 

Private Sub B4XPage_Created (Root1 As B4XView)
	Root = Root1
	Root.LoadLayout("letrasGrelha")
	ApplyTheme
	clvAlphabet.AsView.Visible=False
	PreloadBitmaps 
	popup.Initialize(Root)
	popup.BackgroundColor=0xFFF9F9F9
	popup.OverlayColor=0xFFF9F9F9
	popup.BorderWidth=0
End Sub

Private Sub B4XPage_Appear 
	clvAlphabet.AsView.Visible=False  
	openGame 
End Sub

Sub openGame 
	If CurrentCategory = "ALPHABET" Then
		Label2tip.Text = Starter.loc.Localize("tip_tap_letter")
		Label1title.Text = Starter.loc.Localize("title_grid_letters")
	Else If CurrentCategory = "NUMBERS" Then
		Label2tip.Text = Starter.loc.Localize("tip_tap_number")
		Label1title.Text = Starter.loc.Localize("title_grid_numbers")
	End If
	
	Log(Starter.loc.Localize("tip_tap_letter"))
	Log(Starter.loc.Localize("title_grid_numbers"))
	
	ApplyTheme
	Dim jogosFeitos As Int = Starter.GetTotalPoints(CurrentCategory)
	Dim totalJogos As Int = Starter.GetAllgames(CurrentCategory) 
	Dim percentagem As Double = 0 
	If totalJogos > 0 Then
		percentagem = (jogosFeitos / totalJogos) * 100
	End If
	ProgressBar1.Progress=percentagem
	Utils.SetNativeColors(ProgressBar1,Label2tip.TextColor,Label2tip.Color)
	Label1progress.Text=jogosFeitos&"/"&totalJogos
	Log("CurrentCategory: "&CurrentCategory)
	Log("percentagem: "&percentagem) 
	If percentagem>=100 Then
		popupWinnder
	Else
		FillGrid 
	End If
End Sub



  
Sub popupWinnder
	Dim pnl As B4XView = xui.CreatePanel("")
	pnl.SetLayoutAnimated(100, 0, 0,100%x,100%y-Panel2.Height)
	pnl.LoadLayout("winner")
	
	If Starter.kvs.Get("lang") ="en" Then
		Dim b As Bitmap = xui.LoadBitmap(File.DirAssets, "parabens2.png")
	Else
		Dim b As Bitmap = xui.LoadBitmap(File.DirAssets, "parabens.png")
	End If

	If ImageView1winner.IsInitialized Then	Utils.AdjustImageView(ImageView1winner, b)
	ImageView1help.Visible=False
	Dim x As String=Utils.GetTextoCategoria(CurrentCategory)
	Label1msg.Text = Utils.parabens(x)
	popup.BackgroundColor=Colors.Transparent
	popup.OverlayColor=Colors.Transparent
	openPopup(pnl)
	popup.Base.Top=Panel2.Height
	Starter.loc.LocalizeLayout(Root)'("Hello {1}!", Array(edtName.Text))
End Sub



Sub openPopup(pnl As B4XView)
	isponed=True
	popup.ShowCustom(pnl, "", "", "")
End Sub

Sub closepopup
	isponed=False
	popup.Close(xui.DialogResponse_Negative)
End Sub

Private Sub ApplyTheme
	Utils.SetStatusNavBarColor(Colors.White, Root.Color)
	Utils.SetSystemBarsMode("navdark")
	Utils.SetSystemBarsMode("light")
End Sub

' ############################################################
' OPTIMIZATION: PRE-LOADING
' ############################################################

Private Sub PreloadBitmaps 
	Log(CurrentCategory)
		Dim size As Int = 55dip 
		bmpLocked = xui.LoadBitmapResize(File.DirAssets,"locked.png", size, size, True) 
		bmpUnlocked = xui.LoadBitmapResize(File.DirAssets,"unlocked.png", size, size, True) 
		bmpInprocess = xui.LoadBitmapResize(File.DirAssets, "inprogress.png", size, size, True)
End Sub
 
' ############################################################
' GRID LOGIC (OPTIMIZED)
' ############################################################

Public Sub SetCategory(Category As String)
	CurrentCategory = Category.ToUpperCase
End Sub

Sub FillGrid
	clvAlphabet.Clear 
	clvAlphabet.AsView.Visible=True
	' Optimized query for unified table
	' ORDER BY (item_name + 0) ensures numbers are sorted 1, 2, 10 instead of 1, 10, 2
	Dim query As String = "SELECT item_name, status FROM tbl_content WHERE category = ? ORDER BY (item_name + 0), item_name ASC"
	Dim rs As ResultSet = Starter.sqlCurio.ExecQuery2(query, Array As String(CurrentCategory))
    
	Dim allItems As List : allItems.Initialize
	Do While rs.NextRow
		' status 0 = unlocked, status 1 = locked 2= por desbloquear(per your logic)
		allItems.Add(CreateMap("id": rs.GetString("item_name"), "locked": rs.GetInt("status") ))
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


' @autor: @Abdullcadre (https://www.b4x.com/android/forum/members/abdull-cadre.115614/)
' Date: 30/04/2026
' Version: 1.2.0
' Description: Creates a row where specific IDs default to "In Process" unless already "Unlocked".

Private Sub CreateRow(DataMap As Map) As B4XView
	Dim pBase As B4XView = xui.CreatePanel("")
	Dim rowHeight As Int = 65dip
    
	pBase.SetLayoutAnimated(0, 0, 0, clvAlphabet.AsView.Width, rowHeight)
	pBase.LoadLayout("card_letter")
    
	Dim labels() As B4XView = Array As B4XView(Label1, Label2, Label3, Label4, Label5)

	For i = 0 To ITEMS_PER_ROW - 1
		Dim currLabel As B4XView = labels(i)
		Dim key As String = "item" & i
        
		If DataMap.ContainsKey(key) Then
			Dim item As Map = DataMap.Get(key)
			Dim itemID As String = item.Get("id")
			Dim status As Int = item.Get("locked") ' 0=Locked, 1=Unlocked, 2=In Process
            
			' Business Logic:
			' If it's "A" or "1" AND NOT already unlocked (1), set to "In Process" (2)
			If (itemID = "A" Or itemID = "1") And status <> 1 Then
				status = 2
			End If
            
			currLabel.Visible = True
			currLabel.Text = itemID
			currLabel.TextSize = 20
            
			' Status handling
			Select Case status
				Case 1 ' Unlocked
					currLabel.SetBitmap(bmpUnlocked)
					currLabel.TextColor = 0xff5AAB4C
					currLabel.Tag = itemID
                    
				Case 2 ' In Process
					currLabel.SetBitmap(bmpInprocess)
					currLabel.TextColor = 0xffC3C9D1
					currLabel.Tag = itemID
                    
				Case Else ' 0: Locked
					currLabel.SetBitmap(bmpLocked)
					currLabel.TextColor = 0xffC3C9D1
					currLabel.Tag = "LOCKED"
			End Select
		Else
			currLabel.Visible = False
		End If
	Next
    
	Return pBase
End Sub

Public Sub UnlockItem(ItemID As String)
	Try
		Starter.sqlCurio.ExecNonQuery2("UPDATE tbl_content SET status = 2 WHERE item_name = ? AND category = ?", _
									  Array(ItemID, CurrentCategory))
		openGame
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
	If isponed Then  
	 B4XPages.ShowPageAndRemovePreviousPages("home") 
	End If
	closepopup
		Utils.PlayFeedback(Me,"click.wav")
		B4XPages.ClosePage(Me)
	
End Sub

Private Sub btnAction_Click
	Dim btn As B4XView = Sender
	Log(btn.Tag)
	Select btn.Tag
'		Case "done":
'			If gameMode = "TRACE" Then
'				If TextRecognizer.Compare(ASDraw1.l, ASDraw1.ImageComplete) > 0.5 Then
'					Wait For(HandleVictory(True)) Complete (Result As Boolean)
'					Dim GridPage As AC_LetterGrid = B4XPages.GetPage("grelhaLetras")
'					GridPage.FillGrid
'				Else
'					Wait For(HandleVictory(False)) Complete (Result As Boolean)
'				End If
'			End If
'		Case "clear":
''			If Label3error.IsInitialized Then Return
'			If ASDraw1.IsInitialized Then
'				ASDraw1.Clear
'			End If
'			 
'		Case "help":  ShowHelpHint
		Case "tryagain" :
			Starter.ResetPoints(CurrentCategory)
			openGame
			closepopup
'			Dim achome As AC_Home = B4XPages.GetPage("home")
'			achome.adjust
		Case "certificate" :
'			openvitoryscreen
'			Panel1certPanel
'			share
		Case "Vercertificate":
'			openImg
	End Select
End Sub
