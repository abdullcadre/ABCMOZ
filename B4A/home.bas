B4A=true
Group=Default Group
ModulesStructureVersion=1
Type=Class
Version=13.4
@EndOfDesignText@
Sub Class_Globals
	Private Root As B4XView 'ignore
	Private xui As XUI 'ignore
	Private CustomListView1 As CustomListView
	Private ImageView2 As ImageView
'	Private B4XImageView1 As B4XImageView
	Private ImageView1 As ImageView
	Private Label4 As Label
	Private Label5 As Label
	Private Label6 As Label
	Private Panel1 As Panel
	Private Panel2 As Panel
	Private Panel3 As Panel
	Private imgV2 As ImageView
	Private imgV1 As ImageView
	Private imgV3 As ImageView
	Private ImageView3 As ImageView
End Sub

'You can add more parameters here.
Public Sub Initialize As Object
	Return Me
End Sub
 
'This event will be called once, before the page becomes visible.
Private Sub B4XPage_Created (Root1 As B4XView)
	Root = Root1 
	Root.LoadLayout("home")' 
	fillCLV
End Sub

Sub fillCLV
	Dim TotalItems As Int = 9
	Dim ItemsPerRow As Int = 3
	For i = 0 To TotalItems - 1 Step ItemsPerRow
		Dim RowData As Map
		RowData.Initialize
		' Group 3 items for the current row
		For j = 1 To ItemsPerRow
			Dim ItemIndex As Int = i + j
			If ItemIndex <= TotalItems Then
				' Creating data for each "cell" (column)
				RowData.Put("data" & j, CreateItemMap("card" & ItemIndex & ".png", "Jogo " & ItemIndex, "6 jogos", 0xffF4E9F2))
			End If
		Next
		' Add a row that contains 3 columns
		CustomListView1.Add(AC_CreateRow(RowData), "")
	Next
End Sub

' Helper para criar o mapa individual de cada item (Clean Code)
Private Sub CreateItemMap(Image As String, Title As String, Subtitle As String, Color As Int) As Map
	Dim m As Map
	m.Initialize
	m.Put("img", Image)
	m.Put("title", Title)
	m.Put("sub", Subtitle)
	m.Put("color", Color)
	Return m
End Sub

Private Sub B4XPage_Appear
	Utils.SetStatusNavBarColor(0xff4AB5FD,0xff237843)
	Utils.SetSystemBarsMode("light")
	Utils.SetSystemBarsMode("lightnav")
End Sub
Private Sub AC_CreateRow(DataMap As Map) As B4XView
	' Standard header for B4X classes/methods
	Dim pBase As B4XView = xui.CreatePanel("")
	Dim rowHeight As Int = 125dip
    
	pBase.SetLayoutAnimated(0, 0, 0, CustomListView1.AsView.Width, rowHeight)
	pBase.LoadLayout("card1") ' Layout must have ImageView1, ImageView2, ImageView3
    
	' Array of views for easy access via loop
	Dim imgs() As B4XView = Array As B4XView(ImageView1, ImageView2, ImageView3)
	' Dim lbls() As B4XView = Array As B4XView(Label1, Label2, Label3) ' Optional
	' Dim pnls() As B4XView = Array As B4XView(Panel1, Panel2, Panel3) ' Optional

	For i = 1 To 3
		Dim key As String = "data" & i
		Dim viewIdx As Int = i - 1
        
		If DataMap.ContainsKey(key) Then
			Dim item As Map = DataMap.Get(key)
			Dim bmpName As String = item.Get("img")
			Dim title As String = item.Get("title")
            
			imgs(viewIdx).Visible = True
            
			If File.Exists(File.DirAssets, bmpName) Then
				imgs(viewIdx).SetBitmap(xui.LoadBitmapResize(File.DirAssets, bmpName, imgs(viewIdx).Width, imgs(viewIdx).Height, True))
				imgs(viewIdx).Tag=title'(xui.LoadBitmapResize(File.DirAssets, bmpName, imgs(viewIdx).Width, imgs(viewIdx).Height, True))
			End If
            
			' If you want to set panel colors or labels:
			' pnls(viewIdx).Color = item.Get("color")
			' lbls(viewIdx).Text = item.Get("title")
		Else
			' If the map doesn't have 3 items (e.g., last row with fewer items), hide the column
			imgs(viewIdx).Visible = False
			' pnls(viewIdx).Visible = False
		End If
	Next
    
	Return pBase
End Sub

 

Private Sub game_Click
    Dim clickedView As B4XView = Sender
    Dim viewTag As String = clickedView.Tag
	Log("Clicked view with Tag: " & viewTag)
	Dim MP As MediaPlayer 'should be done in Sub Process_Globals
	MP.Initialize2("MP")
	MP.Load(File.DirAssets, "click.wav")
	MP.Play 
	Select viewTag
		Case "Jogo 1"
			B4XPages.ShowPage("grelhaLetras")
		Case 2, 4, 6, 8
			Log("Even")
		Case 3, 5, 7, 9
			Log("Odd larger than one")
		Case Else
			Log("Larger than 9")
	End Select
End Sub

Private Sub bottommenu_Click
    Dim clickedView As B4XView = Sender
    Dim viewTag As String = clickedView.Tag
	Log("Clicked view with Tag: " & viewTag)
	Dim MP As MediaPlayer 'should be done in Sub Process_Globals
	MP.Initialize2("MP")
	MP.Load(File.DirAssets, "click.wav")
	MP.Play
End Sub
