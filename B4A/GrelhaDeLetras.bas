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
'	Private Activity As Activity
	Private Label1 As Label
	Private Label2 As Label
	Private Label3 As Label
	Private sql As SQL
End Sub



' No B4XMainPage ou Starter
Private sql As SQL

Public Sub InitDatabase
    #if DEBUG
	' Apenas para testes: deleta o banco para recriar com a nova estrutura
	' File.Delete(xui.DefaultFolder, "curio_learning.db")
    #end if
    
	If sql.IsInitialized = False Then
		sql.Initialize(xui.DefaultFolder, "curio_learning.db", True)
	End If
    
	' Cria a tabela se não existir
	sql.ExecNonQuery("CREATE TABLE IF NOT EXISTS tbl_alphabet (letter TEXT PRIMARY KEY, status INTEGER)")
    
	' Verifica se a tabela está vazia para popular pela primeira vez
	Dim count As Int = sql.ExecQuerySingleResult("SELECT count(*) FROM tbl_alphabet")
	If count = 0 Then
		Dim Alphabet As String = "ABCDEFGHIJKLMNOPQRSTUVWXYZ"
		sql.BeginTransaction
		Try
			For i = 0 To Alphabet.Length - 1
				Dim letter As String = Alphabet.CharAt(i)
				' Status: 0 = Desbloqueado, 1 = Bloqueado
				' Por padrão, 'A' (index 0) começa desbloqueado (0), os outros bloqueados (1)
				Dim initialStatus As Int = 1
				If letter = "A" Then initialStatus = 0
                
				sql.ExecNonQuery2("INSERT INTO tbl_alphabet VALUES (?, ?)", Array As Object(letter, initialStatus))
			Next
			sql.TransactionSuccessful
		Catch
			Log(LastException)
		End Try
		sql.EndTransaction
	End If
End Sub
'You can add more parameters here.
Public Sub Initialize As Object
	Return Me
End Sub
 
'This event will be called once, before the page becomes visible.
Private Sub B4XPage_Created (Root1 As B4XView)
	Root = Root1 
	Root.LoadLayout("letrasGrelha")'
	
	InitDatabase
	FillAlphabetGrid 
End Sub

Private Sub B4XPage_Appear
	Utils.SetStatusNavBarColor(0xff4AB5FD,0xff237843)
	Utils.SetSystemBarsMode("light")
	Utils.SetSystemBarsMode("lightnav")
End Sub
 
' ************************************************************
' autor: @Abdullcadre (https://www.b4x.com/android/forum/members/abdull-cadre.115614/)
' Date: 28/03/2026
' Version: 1.2.0
' Description: Fills the alphabet grid with real-time progress from SQLite.
' ************************************************************
Sub FillAlphabetGrid
	Dim rs As ResultSet = sql.ExecQuery("SELECT * FROM tbl_alphabet ORDER BY letter ASC")
	Dim ItemsPerRow As Int = 5
	CustomListView1.Clear
	
	' Lista temporária para facilitar a iteração por linhas
	Dim allItems As List
	allItems.Initialize
	Do While rs.NextRow
		allItems.Add(CreateLetterMap(rs.GetString("letter"), rs.GetInt("status") = 1))
	Loop
	rs.Close

	For i = 0 To allItems.Size - 1 Step ItemsPerRow
		Dim RowData As Map
		RowData.Initialize
		
		For j = 1 To ItemsPerRow
			Dim idx As Int = i + (j - 1)
			If idx < allItems.Size Then
				RowData.Put("data" & j, allItems.Get(idx))
			End If
		Next
		CustomListView1.Add(AC_CreateAlphabetRow(RowData), "")
	Next
End Sub

' ************************************************************
' autor: @Abdullcadre (https://www.b4x.com/android/forum/members/abdull-cadre.115614/)
' Date: 28/03/2026
' Version: 1.1.0
' Description: Helper to package letter data and its lock status into a Map.
' ************************************************************

Private Sub CreateLetterMap(Letter As String, IsLocked As Boolean) As Map
	Dim m As Map
	m.Initialize
	
	' Armazena a letra (ex: "A", "B", "C")
	m.Put("letter", Letter)
	
	' Armazena o status (True = Cadeado / False = Liberado)
	m.Put("locked", IsLocked)
	
	Return m
End Sub

Private Sub AC_CreateAlphabetRow(DataMap As Map) As B4XView
	Dim pBase As B4XView = xui.CreatePanel("")
	Dim rowHeight As Int = 80dip ' Aumentei um pouco para acomodar melhor os cards
	pBase.SetLayoutAnimated(0, 0, 0, CustomListView1.AsView.Width, rowHeight)
	pBase.LoadLayout("card_letter")
	
	' Array de labels mapeadas no seu layout card_letter
	Dim lbls() As B4XView = Array As B4XView(Label1, Label2, Label3, Label4, Label5)

	For i = 1 To 5
		Dim key As String = "data" & i
		Dim viewIdx As Int = i - 1
		
		If DataMap.ContainsKey(key) Then
			Dim item As Map = DataMap.Get(key)
			Dim Letter As String = item.Get("letter")
			Dim IsLocked As Boolean = item.Get("locked")
			
			lbls(viewIdx).Visible = True
			lbls(viewIdx).Text = Letter
			lbls(viewIdx).Tag = Letter
			
			Dim bmpName As String = "fundoGrelha.png"
			
			If IsLocked Then
				bmpName = "fundoBloqueado.png"
				lbls(viewIdx).Text = ""
				lbls(viewIdx).Tag = "LOCKED" ' Evita que clique na letra bloqueada
			End If
			
			If File.Exists(File.DirAssets, bmpName) Then
				lbls(viewIdx).SetBitmap(xui.LoadBitmapResize(File.DirAssets, bmpName, lbls(viewIdx).Width, lbls(viewIdx).Height, True))
			End If
		Else
			lbls(viewIdx).Visible = False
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


Private Sub letra_Click
	Dim clickedView As B4XView = Sender
	Dim viewTag As String = clickedView.Tag
	Log("Clicked view with Tag: " & viewTag)
	Dim MP As MediaPlayer 'should be done in Sub Process_Globals
	MP.Initialize2("MP")
	
	If viewTag="LOCKED" Then 
		MP.Load(File.DirAssets, "locked.wav") 
	Else 
		MP.Load(File.DirAssets, "click.wav") 
		B4XPages.ShowPage("PlayLetters")
		B4XPages.GetPage("PlayLetters").As(PlayLetters).letra=viewTag
		B4XPages.GetPage("PlayLetters").As(PlayLetters).openGame
	End If
'	MP.Load(File.DirAssets, "click.wav")
	MP.Play
End Sub


Sub UnlockLetter1(LetterToUnlock As String)
Log("LetterToUnlock: "&LetterToUnlock)
	Try
		' Status 0 = Desbloqueado
		sql.ExecNonQuery2("UPDATE tbl_alphabet SET status = 0 WHERE letter = ?", Array As Object(LetterToUnlock))
		
		Log("Letra " & LetterToUnlock & " foi desbloqueada com sucesso!")
		
		' Opcional: Recarrega a grade se ela estiver visível
		FillAlphabetGrid
		
	Catch
		Log("Erro ao desbloquear letra: " & LastException.Message)
	End Try
	
End Sub


Private Sub ImageView1back_Click
	B4XPages.ClosePage(Me)
	Dim mp As MediaPlayer 'should be done in Sub Process_Globals
	mp.Initialize2("MP")
	mp.Load(File.DirAssets, "click.wav")
	mp.Play
End Sub