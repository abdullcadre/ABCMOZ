B4A=true
Group=Default Group
ModulesStructureVersion=1
Type=Class
Version=13.4
@EndOfDesignText@
Sub Class_Globals
	Private Root As B4XView
	Private xui As XUI
	Private SD_Keyboard1 As SD_Keyboard
	Private AC_WordGameView1 As AC_WordGameView ' Nome da nossa classe customizada
	Private rain_effect As rain
	
	' UI Elements
	Private imgAnimal As B4XView
	Private lblProgresso As B4XView ' Opcional: Para mostrar 1/20
	 
	' Database & Logic
'	Private sql As SQL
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
	ResetAvailableAnimals
	' 2. Configura o Rain Effect e Teclado
	rain_effect.Initialize(Root)
	SD_Keyboard1.SpecialKeyFont = xui.CreateMaterialIcons(16)  
	' 3. Setup do Input Invisível (Âncora para o SD_Keyboard)
	hiddenInput.Initialize("HiddenInput")
	Root.AddView(hiddenInput, 0, 0, 10dip, 10dip)
	hiddenInput.Visible = False 
	' 4. Inicia o Jogo
	LoadNextAnimal
End Sub
 
Private Sub ResetAvailableAnimals
	availableIDs.Initialize
	' Só busca animais que o utilizador ainda não acertou
	Dim rs As ResultSet = Starter.sqlCurio.ExecQuery("SELECT id FROM animals WHERE vencido = 0")
	Do While rs.NextRow
		availableIDs.Add(rs.GetInt("id"))
	Loop
	rs.Close
    
	' Atualiza o label de pontuação (Ex: 5/20)
	UpdateScoreLabel
End Sub

Private Sub UpdateScoreLabel
	Dim total As Int = Starter.sqlCurio.ExecQuerySingleResult("SELECT count(*) FROM animals")
	Dim feitos As Int = Starter.sqlCurio.ExecQuerySingleResult("SELECT count(*) FROM animals WHERE vencido = 1")
	lblProgresso.Text = feitos & " / " & total
End Sub
Private Sub LoadNextAnimal
	If availableIDs.Size = 0 Then
		Log("Ciclo completo! Reiniciando...")
		ResetAvailableAnimals
	End If
	
	' Sorteio Aleatório
	Dim listIndex As Int = Rnd(0, availableIDs.Size)
	Dim animalID As Int = availableIDs.Get(listIndex)
	
	currentAnimalName = Starter.sqlCurio.ExecQuerySingleResult2("SELECT name FROM animals WHERE id = ?", Array As String(animalID))
	availableIDs.RemoveAt(listIndex)
	
	UpdateGameUI(currentAnimalName)
End Sub

' --- INTERFACE E TECLADO ---

Private Sub UpdateGameUI(AnimalName As String)
	Log("AnimalName: "&AnimalName)
	' 1. Configura a WordView (AC_WordInputRow)
	AC_WordGameView1.ClearAll
	AC_WordGameView1.SetWord(AnimalName) 
	' 2. Carrega a Imagem (Deve existir no DirAssets como gato.png, cão.png, etc)
	Try
		' Usamos ToLowerCase para compatibilidade de ficheiros no Android
'		Dim fileName As String = AnimalName.ToLowerCase & ".png"
		Dim fileName As String = "card4.png"
		imgAnimal.SetBitmap(xui.LoadBitmapResize(File.DirAssets, fileName, imgAnimal.Width, imgAnimal.Height, True))
	Catch
		Log("Erro: Imagem não encontrada para " & AnimalName)
	End Try

	' 3. Gera o Teclado Salada 4x4
	Dim Ck As CustomKey
	Ck.Initialize
	' A função Utils deve estar no seu módulo de ferramentas
	Dim MyLetters As List = Utils.GenerateLetterSalad(AnimalName)
	
	For i = 0 To 15 Step 4
		Dim Row(4) As String
		For j = 0 To 3
'			Log(Row(j))
			Row(j) = MyLetters.Get(i + j)
		
		Next
		Ck.AddSimpleCharToNewRow(Row)
	Next
	SD_Keyboard1.SetKeyboard(hiddenInput, "TextField2", Ck, True, hiddenInput)
	SD_Keyboard1.ShifOn(True)'(hiddenInput, "TextField2", Ck, True, hiddenInput)
End Sub

' --- EVENTOS ---

Private Sub SD_Keyboard1_Digit(Key As String)
	SD_Keyboard1.ShifOn(True)
	Dim CleanKey As String = Key.Trim
'	Log(CleanKey)
	If IsLetter(CleanKey) Then
		AC_WordGameView1.AddChar(CleanKey)
	Else If CleanKey = "" Then
		AC_WordGameView1.Backspace
	End If
	
End Sub
 
Sub IsLetter (c As String) As Boolean
	' Aceita qualquer letra, incluindo acentuadas (Ã, É, etc)
	Return Regex.IsMatch("\p{L}", c)
End Sub
 
Sub AC_WordGameView1_Finished (FullWord As String, Success As Boolean)
	If Success Then
		Log("Sucesso: " & FullWord) 
		' 1. Marcar como vencido no SQLite para nunca mais aparecer
		Starter.sqlCurio.ExecNonQuery2("UPDATE animals SET vencido = 1 WHERE name = ?", Array As Object(FullWord)) 
		' 2. Efeito visual e som
		rain_effect.Celebrate(rain_effect.MODE_EXPLOSION) 
		' 3. Atualiza a pontuação na tela
		UpdateScoreLabel 
		' 4. Espera e carrega o próximo
		Sleep(2000)
		LoadNextAnimal
	Else
		AC_WordGameView1.Shake
		AC_WordGameView1.ClearAll
		Sleep(500)
	End If
End Sub