B4A=true
Group=Default Group
ModulesStructureVersion=1
Type=Service
Version=9.85
@EndOfDesignText@
' ############################################################
' autor: @Abdullcadre (https://www.b4x.com/android/forum/members/abdull-cadre.115614/)
' Date: 09/04/2026
' Version: 1.5.0
' Description: Centralized database management and app lifecycle for Curio Learning.
' ############################################################

#Region Service Attributes 
	#StartAtBoot: False
	#ExcludeFromLibrary: True
#End Region

Sub Process_Globals
	Public sqlCurio As SQL
	Private Const DB_NAME As String = "oaaaa.db" ' conteudo e progresso (nome mantido para nao perder o progresso)
	Private Const SETTINGS_DB As String = "settings.db" ' definicoes (KVS) num ficheiro proprio
	' Versao do conteudo. Sempre que adicionares conteudo novo, sobe este numero
	' e acrescenta um passo em MigrateDatabase.
	Private Const DB_VERSION As Int = 3
	Public xui As XUI
	Dim kvs As KeyValueStore 
	Type AC_CertificateItem (ID As Int, FileName As String, Category As String, DateAdded As String)
	Public loc As Localizator
	' Audio (SoundPool) e voz (TextToSpeech) implementados em Java inline no fim
	' deste modulo: nao precisam das bibliotecas Audio nem TTS.
	Private NativeMe As JavaObject
	Private soundLoaded As Map
	Private Const FX_FILES As String = "click.wav,win.wav,loser.wav,locked.wav"
	' Idiomas suportados, pela ordem do botao de idioma
	Public Const LANGUAGES As String = "pt,en,fr,ch"
End Sub

Sub Service_Create
	InitSettings
	InitDatabase
	
	loc.Initialize(File.DirAssets, "loca1.db")
	If kvs.ContainsKey("lang") = False Then kvs.Put("lang", "pt")
	loc.ForceLocale(kvs.Get("lang")) ' a lingua escolhida e usada desde o arranque
	
	NativeMe.InitializeStatic(Application.PackageName & ".starter")
	InitAudio
	NativeMe.RunMethod("ttsInit", Null)
End Sub

' Abre o KVS no seu proprio ficheiro. Na primeira vez copia as definicoes que
' as versoes antigas guardavam dentro da base de dados de conteudo.
Private Sub InitSettings
	Dim firstRun As Boolean = File.Exists(File.DirInternal, SETTINGS_DB) = False
	kvs.Initialize(File.DirInternal, SETTINGS_DB)
	If firstRun And File.Exists(File.DirInternal, DB_NAME) Then
		Try
			Dim oldKvs As KeyValueStore
			oldKvs.Initialize(File.DirInternal, DB_NAME)
			For Each k As String In oldKvs.ListKeys
				kvs.Put(k, oldKvs.Get(k))
			Next
			oldKvs.Close
			Log("Definicoes migradas para " & SETTINGS_DB)
		Catch
			Log("Falha ao migrar definicoes: " & LastException)
		End Try
	End If
	If kvs.ContainsKey("volume") = False Then
		kvs.Put("music", True)
		kvs.Put("fx", True)
		kvs.Put("help", True)
		kvs.Put("volume", 100)
	End If
	If kvs.ContainsKey("voice") = False Then kvs.Put("voice", True)
End Sub

' ############################################################
' AUDIO
' ############################################################

Private Sub InitAudio
	soundLoaded.Initialize
	NativeMe.RunMethod("fxInit", Null)
	For Each f As String In Regex.Split(",", FX_FILES)
		LoadFx(f)
	Next
End Sub

' Copia o .wav para a pasta interna (uma vez) e carrega-o no SoundPool.
Private Sub LoadFx(SoundFile As String) As Boolean
	Dim key As String = SoundFile.ToLowerCase
	If soundLoaded.ContainsKey(key) Then Return True
	If File.Exists(File.DirAssets, key) = False Then Return False
	Try
		If File.Exists(File.DirInternal, key) = False Then File.Copy(File.DirAssets, key, File.DirInternal, key)
		NativeMe.RunMethod("fxLoad", Array(key, File.Combine(File.DirInternal, key)))
		soundLoaded.Put(key, True)
		Return True
	Catch
		Log("LoadFx: " & LastException)
		Return False
	End Try
End Sub

' Toca um efeito curto (.wav) respeitando as definicoes de efeitos e volume.
Public Sub PlayFx(SoundFile As String)
	If kvs.GetDefault("fx", True) = False Then Return
	If LoadFx(SoundFile) = False Then Return
	Dim vol As Float = kvs.GetDefault("volume", 100) / 100
	NativeMe.RunMethod("fxPlay", Array(SoundFile.ToLowerCase, vol))
End Sub

' ############################################################
' VOZ (TTS)
' ############################################################

' Mantido por compatibilidade: a lingua da voz e aplicada em cada Speak.
Public Sub ApplyTtsLanguage
End Sub

' Diz o texto em voz alta (se a voz estiver activa).
' O Android nao tem voz em Changana: nesse caso usa portugues.
Public Sub Speak(Text As String)
	If Text = "" Then Return
	If kvs.GetDefault("voice", True) = False Then Return
	Dim lang As String = "pt"
	Dim country As String = "PT"
	Select kvs.GetDefault("lang", "pt")
		Case "en"
			lang = "en" : country = "US"
		Case "fr"
			lang = "fr" : country = "FR"
	End Select
	NativeMe.RunMethod("ttsSpeak", Array(Text.ToLowerCase, lang, country))
End Sub

' Passa para o idioma seguinte (pt -> en -> fr -> ch -> pt) e devolve-o.
Public Sub NextLanguage As String
	Dim langs() As String = Regex.Split(",", LANGUAGES)
	Dim current As String = kvs.GetDefault("lang", "pt")
	Dim nextLang As String = langs(0)
	For i = 0 To langs.Length - 1
		If langs(i) = current Then
			nextLang = langs((i + 1) Mod langs.Length)
			Exit
		End If
	Next
	kvs.Put("lang", nextLang)
	loc.ForceLocale(nextLang)
	ApplyTtsLanguage
	Return nextLang
End Sub

' Imagem da bandeira do idioma actual (ex.: "fpt.png").
Public Sub GetLanguageFlag As String
	Dim f As String = "f" & kvs.GetDefault("lang", "pt") & ".png"
	If File.Exists(File.DirAssets, f) Then Return f
	Return "fpt.png"
End Sub

Sub checkNamekid As Boolean
	  Return  kvs.ContainsKey("name")
End Sub

Sub savenameKid(name As String, gender As String)
	 kvs.Put("name",name) 
	 kvs.Put("gender",gender) 
End Sub



' ############################################################
' DATABASE CORE
' ############################################################

Public Sub InitDatabase
	Try 
		If sqlCurio.IsInitialized = False Then
			sqlCurio.Initialize(File.DirInternal, DB_NAME, True)
		End If 
		sqlCurio.ExecNonQuery("CREATE TABLE IF NOT EXISTS tbl_content (" & _
						  "id INTEGER PRIMARY KEY AUTOINCREMENT, " & _
						  "item_name TEXT, " & _
						  "category TEXT, " & _
						  "status INTEGER DEFAULT 0, " & _
						  "description TEXT)")  
		' Tabela para registar os certificados gerados pelos utilizadores
		sqlCurio.ExecNonQuery("CREATE TABLE IF NOT EXISTS AC_Certificados (" & _
                      "id INTEGER PRIMARY KEY AUTOINCREMENT, " & _
                      "file_name TEXT, " & _
                      "category TEXT, " & _
                      "data_conquista DATETIME DEFAULT CURRENT_TIMESTAMP)")
		Dim count As Int = sqlCurio.ExecQuerySingleResult("SELECT count(*) FROM tbl_content")
		If count = 0 Then
			PopulateInitialData
			SetDbVersion(1)
		End If
		MigrateDatabase
	Catch
		Log(LastException)
	End Try
End Sub

Private Sub GetDbVersion As Int
	Dim v As String = sqlCurio.ExecQuerySingleResult("PRAGMA user_version")
	If v = Null Or v = "" Then Return 0
	Return v
End Sub

Private Sub SetDbVersion(Version As Int)
	sqlCurio.ExecNonQuery("PRAGMA user_version = " & Version)
End Sub

' Aplica as alteracoes de conteudo de forma incremental.
' Cada passo corre uma unica vez por instalacao, tambem para quem so actualiza a app.
Private Sub MigrateDatabase
	Dim v As Int = GetDbVersion
	If v < 1 Then v = 1 ' instalacoes antigas ja tinham o conteudo da versao 1
	If v < 2 Then
		sqlCurio.BeginTransaction
		Try
			sqlCurio.ExecNonQuery("CREATE INDEX IF NOT EXISTS idx_content_category ON tbl_content (category)")
			' Conteudo novo que aproveita imagens que ja estavam na pasta Files
			InsertItemIfMissing("CEREJA", "FRUITS", "Sou pequenina, redonda e vermelha.")
			InsertItemIfMissing("PERU", "ANIMALS", "Sou uma ave grande da quinta e abro a cauda como um leque.")
			InsertItemIfMissing("HEXÁGONO", "SHAPES", "Tenho seis lados e seis cantos.")
			InsertItemIfMissing("PENTÁGONO", "SHAPES", "Tenho cinco lados e cinco cantos.")
			InsertItemIfMissing("TRAPÉZIO", "SHAPES", "Tenho quatro lados, dois deles paralelos.")
			sqlCurio.TransactionSuccessful
			v = 2
		Catch
			Log("Erro na migracao v2: " & LastException)
		End Try
		sqlCurio.EndTransaction
	End If
	If v < 3 Then
		If SeedMiniGames Then v = 3
	End If
	SetDbVersion(Min(v, DB_VERSION))
End Sub

' v3: content for the code-built games (colours, counting, memory).
Private Sub SeedMiniGames As Boolean
	sqlCurio.BeginTransaction
	Try
		' Colours: the hex value lives in "description" and is used to paint the swatch
		Dim hexByColorName As Map = CreateMap("VERMELHO": "#E53935", "AZUL": "#1E88E5", "AMARELO": "#FDD835", _
			"VERDE": "#43A047", "ROSA": "#F48FB1", "ROXO": "#8E24AA", "PRETO": "#212121", _
			"BRANCO": "#FFFFFF", "CASTANHO": "#6D4C41", "CINZENTO": "#9E9E9E")
		For Each colorName As String In hexByColorName.Keys
			InsertItemIfMissing(colorName, "COLORS", hexByColorName.Get(colorName))
		Next
		For n = 1 To 9
			InsertItemIfMissing(n, "COUNTING", "")
		Next
		For level = 1 To 4
			InsertItemIfMissing("LEVEL_" & level, "MEMORY", "")
		Next
		sqlCurio.TransactionSuccessful
		sqlCurio.EndTransaction
		Return True
	Catch
		Log("Error seeding mini-games (v3): " & LastException)
		sqlCurio.EndTransaction
		Return False
	End Try
End Sub

Private Sub InsertItemIfMissing(Name As String, Category As String, Description As String)
	Dim n As Int = sqlCurio.ExecQuerySingleResult2("SELECT count(*) FROM tbl_content WHERE item_name = ? AND category = ?", Array As String(Name, Category))
	If n = 0 Then InsertItem(Name, Category, 0, Description)
End Sub

'
'/**
' * autor: @Abdullcadre (https://www.b4x.com/android/forum/members/abdull-cadre.115614/)
' * Date: 01/05/2026
' * Version: 1.1.0
' * Description: Calculates points per category based on a fixed goal of 20 points per category.
' */

Public Sub GetCategoryScores As List
	Dim scoresList As List
	scoresList.Initialize
	
	Dim const MAX_POINTS As Int = 20
	
	' SQL: Busca total de itens e total concluidos por categoria
	Dim query As String = "SELECT category, " & _
	                      "COUNT(*) as total_items, " & _
	                      "SUM(CASE WHEN status = 1 THEN 1 ELSE 0 END) as completed_items " & _
	                      "FROM tbl_content GROUP BY category"
	
	Dim rs As ResultSet = sqlCurio.ExecQuery(query)
	
	Do While rs.NextRow
		Dim category As String = rs.GetString("category")
		Dim totalItems As Int = rs.GetInt("total_items")
		Dim completedItems As Int = rs.GetInt("completed_items")
		
		' Cálculo proporcional: (Concluídos / Total) * 20
		Dim pointsEarned As Float = 0
		If totalItems > 0 Then
			pointsEarned = (completedItems / totalItems) * MAX_POINTS
		End If
		
		Dim row As Map
		row.Initialize
		row.Put("category", category)
		row.Put("items_done", completedItems & "/" & totalItems)
		row.Put("points", NumberFormat2(pointsEarned, 1, 1, 1, False)) ' Ex: 14.5
		row.Put("max", MAX_POINTS)
		row.Put("completedItems",completedItems)
		row.Put("totalItems",totalItems)
		scoresList.Add(row)
	Loop
	rs.Close
	
	Return scoresList
End Sub


Sub GetTotalPointsGeral As Int
	Dim totalFeitos As Int
	Dim totalGeral As Int
	
	' Total de itens concluídos
	Dim rs As ResultSet = sqlCurio.ExecQuery("SELECT COUNT(*) AS total FROM tbl_content WHERE status = 1")
	rs.NextRow
	totalFeitos = rs.GetInt("total")
	rs.Close
	
	' Total geral de itens
	rs = sqlCurio.ExecQuery("SELECT COUNT(*) AS total FROM tbl_content")
	rs.NextRow
	totalGeral = rs.GetInt("total")
	rs.Close
	
	' Evitar divisão por zero
	If totalGeral = 0 Then Return 0
	
	' Percentagem até 100
	Dim pontos As Int = (totalFeitos * 100) / totalGeral
	
	Return pontos
End Sub


Private Sub PopulateInitialData
	sqlCurio.BeginTransaction
	Try
		' --- Animais com Charadas para o Modo Choice e Spelling ---

		InsertItem("GATO", "ANIMALS", 0, "Sou pequeno, fofinho e gosto de fazer 'miau'. Adoro caçar ratos.")

		InsertItem("CÃO", "ANIMALS", 0, "Sou o melhor amigo do homem e faço 'au au' quando estou feliz.")

		InsertItem("LEÃO", "ANIMALS", 0, "Sou o rei da selva e tenho uma juba muito grande. O meu rugido é muito forte!")

		InsertItem("TIGRE", "ANIMALS", 0, "Sou um gato gigante e selvagem. O meu corpo é todo cheio de riscas pretas.")

		InsertItem("ZEBRA", "ANIMALS", 0, "Pareço um cavalo, mas o meu corpo é todo pintado com listas pretas e brancas.")

		InsertItem("GIRAFA", "ANIMALS", 0, "Tenho um pescoço muito comprido para conseguir comer as folhas no topo das árvores.")

		InsertItem("MACACO", "ANIMALS", 0, "Gosto muito de saltar de árvore em árvore e a minha comida favorita é a banana.")

		InsertItem("COELHO", "ANIMALS", 0, "Tenho orelhas compridas, dentes grandes e gosto de saltar e comer cenouras.")

		InsertItem("VACA", "ANIMALS", 0, "Vivo na quinta, faço 'muuu' e dou leite fresquinho todos os dias.")

		InsertItem("ELEFANTE", "ANIMALS", 0, "Sou o maior animal da terra. Tenho orelhas gigantes e uma tromba comprida.")

		InsertItem("PATO", "ANIMALS", 0, "Gosto de nadar no lago, tenho um bico laranja e faço 'quack quack'.")

		InsertItem("GALINHA", "ANIMALS", 0, "Tenho penas, ponho ovos e acordo toda a gente na quinta com o meu cacarejo.")

		InsertItem("PEIXE", "ANIMALS", 0, "Eu não caminho nem corro, eu vivo debaixo de água e uso as minhas barbatanas para nadar.")
		InsertItem("BUFALO", "ANIMALS", 0, "Sou forte e grande, tenho chifres e vivo em campos abertos ou perto de água. Muitos pensam que sou um boi selvagem.")
		
		'FRUITS
		InsertItem("MAÇÃ", "FRUITS", 0, "Sou redonda, geralmente vermelha e muito crocante quando me mordes.")

		InsertItem("BANANA", "FRUITS", 0, "Tenho a casca amarela e sou comprida. Os macacos adoram comer-me!")

		InsertItem("LARANJA", "FRUITS", 0, "O meu nome é o mesmo que a minha cor. Sou redonda e cheia de sumo.")

		InsertItem("UVA", "FRUITS", 0, "Crescemos todas juntas em cachos. Podemos ser verdes ou roxinhas.")

		InsertItem("MELANCIA", "FRUITS", 0, "Sou muito grande e pesada. Por fora sou verde e por dentro sou vermelha com sementes pretas.")

		InsertItem("MORANGO", "FRUITS", 0, "Sou pequenino, vermelho e tenho sementes por fora. Pareço um pequeno coração.")

		InsertItem("ANANÁS", "FRUITS", 0, "Tenho uma casca grossa e áspera, e uso uma coroa de folhas verdes na cabeça.")

		InsertItem("PERA", "FRUITS", 0, "O meu corpo parece o de um sino. Sou sumarenta e tenho a casca verde ou amarela.")

		InsertItem("MANGA", "FRUITS", 0, "Tenho um caroço grande no meio e a minha polpa é amarela, doce e muito macia.")
		InsertItem("MAFURA", "FRUITS", 0, "Sou um fruto silvestre de casca castanha e sementes ricas em gordura, muito apreciado em Moçambique.")
		InsertItem("MALAMBE", "FRUITS", 0, "Tenho uma casca dura e quebradiça, e a minha polpa é branca, seca e tem um sabor ácido muito característico.")
		' --- Alfabeto ---
		Dim Alphabet As String = "ABCDEFGHIJKLMNOPQRSTUVWXYZ"
		For i = 0 To Alphabet.Length - 1
			InsertItem(Alphabet.CharAt(i), "ALPHABET", 0, "")
		Next

		' --- Números ---
		For n = 1 To 20
			InsertItem(n, "NUMBERS", 0, "")
		Next

		' --- Formas Geométricas com Dicas/Charadas para o Modo Choice --- 
		InsertItem("CÍRCULO", "SHAPES", 0, "Não tenho cantos nem lados. Sou redondo como o sol ou uma bola de futebol.")

		InsertItem("TRIÂNGULO", "SHAPES", 0, "Tenho três lados e três pontas. Pareço o telhado de uma casa ou uma fatia de pizza.")

		InsertItem("QUADRADO", "SHAPES", 0, "Tenho quatro lados exatamente iguais e quatro cantos direitinhos.")

		InsertItem("RETÂNGULO", "SHAPES", 0, "Tenho quatro lados, mas dois são compridos e dois são mais curtos. Pareço uma porta ou um livro.")

		InsertItem("LOSANGO", "SHAPES", 0, "Pareço um quadrado inclinado ou um balão (papagaio de papel) a voar no céu.")

		InsertItem("OVAL", "SHAPES", 0, "Sou arredondado mas comprido. Tenho o formato de um ovo ou de um espelho.")

		' --- Cultura e Instrumentos Tradicionais de Moçambique ---
		InsertItem("BANDEIRA", "NATIONAL_CULTURE", 0, "Tenho 5 cores e no meu triângulo vermelho guardo uma estrela, um livro, uma arma e uma enxada.")
		InsertItem("EMBLEMA", "NATIONAL_CULTURE", 0, "Tenho o sol a nascer, o mapa de Moçambique e uma roda dentada que representa a nossa indústria.")
'		InsertItem("HINO", "NATIONAL_CULTURE", 0, "Sou o canto da 'Pátria Amada' que todos cantamos com orgulho do Rovuma ao Maputo.")
		InsertItem("CHIGOVIA", "NATIONAL_CULTURE", 0, "Sou um instrumento de sopro feito de frutos secos. Sopras em mim para fazer música.")
		InsertItem("CHIPENDANE", "NATIONAL_CULTURE", 0, "Sou um arco de madeira com um fio de arame. Pões-me na boca e bates na corda.")
		InsertItem("CHIQUITSI", "NATIONAL_CULTURE", 0, "Sou feito de caniço e tenho sementes dentro que fazem barulho quando me abanas.")
		InsertItem("TIMBILA", "NATIONAL_CULTURE", 0, "Sou feita de placas de madeira e cabaças. Sou a alma do povo Chope.")
		InsertItem("BATUQUE", "NATIONAL_CULTURE", 0, "Sou o tambor de Cabo Delgado, feito de tronco e pele de animal, usado no Mapiko.")
		InsertItem("CAPULANA", "NATIONAL_CULTURE", 0, "Sou o tecido colorido e muito versátil, usado com muito brio pelas mulheres moçambicanas.")
'		

		' Províncias de Moçambique
		InsertItem("MAPUTO", "PROVINCE", 0, "Capital do país, conhecida como cidade das acácias, centro político e económico.")
		InsertItem("GAZA", "PROVINCE", 0, "Terra de Ngungunhane, rica em história e tradições do sul de Moçambique.")
		InsertItem("INHAMBANE", "PROVINCE", 0, "Conhecida como terra de boa gente, com belas praias e forte cultura local.")
		InsertItem("SOFALA", "PROVINCE", 0, "Região histórica importante, com a cidade da Beira e forte actividade portuária.")
		InsertItem("MANICA", "PROVINCE", 0, "Província montanhosa, rica em recursos minerais e paisagens naturais.")
		InsertItem("TETE", "PROVINCE", 0, "Conhecida pelo carvão mineral e pelo rio Zambeze que atravessa a região.")
		InsertItem("ZAMBEZIA", "PROVINCE", 0, "Celeiro de Moçambique, com grande produção agrícola e diversidade cultural.")
		InsertItem("NAMPULA", "PROVINCE", 0, "Província mais populosa, considerada a capital do norte do país.")
		InsertItem("CABO DELGADO", "PROVINCE", 0, "Terra dos Makondes, rica em cultura, gás natural e tradições.")
		InsertItem("NIASSA", "PROVINCE", 0, "Província com grandes reservas naturais e baixa densidade populacional.")
		
		'autor: @Abdullcadre (https://www.b4x.com/android/forum/members/abdull-cadre.115614/)
		'Date: 13/05/2026
		'Version: 1.3.1
		'Description: 15 math items with operations as name and localized tips.

		' --- Adição ---
		InsertItem("2 + 5", "MATH", 0, "tip_math")
		InsertItem("1 + 1", "MATH", 0, "tip_math")
		InsertItem("4 + 5", "MATH", 0, "tip_math")
		InsertItem("3 + 3", "MATH", 0, "tip_math")
		InsertItem("6 + 2", "MATH", 0, "tip_math")

		' --- Subtração ---
		InsertItem("9 - 4", "MATH", 0, "tip_math")
		InsertItem("5 - 2", "MATH", 0, "tip_math")
		InsertItem("8 - 7", "MATH", 0, "tip_math")
		InsertItem("7 - 3", "MATH", 0, "tip_math")
		InsertItem("4 - 1", "MATH", 0, "tip_math")

		' --- Multiplicação ---
		InsertItem("2 x 2", "MATH", 0, "tip_math")
		InsertItem("3 x 3", "MATH", 0, "tip_math")
		InsertItem("2 x 4", "MATH", 0, "tip_math")

		' --- Divisão ---
		InsertItem("6 / 2", "MATH", 0, "tip_math")
		InsertItem("8 / 4", "MATH", 0, "tip_math")
		
		
		sqlCurio.TransactionSuccessful
		Log("Database seeded successfully.")
	Catch
		Log("Error seeding database: " & LastException)
	End Try
	sqlCurio.EndTransaction
End Sub
 
 

'autor: @Abdullcadre (https://www.b4x.com/android/forum/members/abdull-cadre.115614/)
'Date: 12/05/2026
'Version: 1.0.3
'Description: Localized Category Context for Dyondza u Tlanga.

Sub GetCategoryContext(Category As String) As Map
	Dim Title As String
	Dim Question As String
    
	Select Case Category
		Case "ANIMALS"
			Title = loc.Localize("title_animals")
			Question = loc.Localize("quest_animals")
		Case "FRUITS"
			Title = loc.Localize("title_fruits")
			Question = loc.Localize("quest_fruits")
		Case "ALPHABET"
			Title = loc.Localize("title_alphabet")
			Question = loc.Localize("quest_alphabet")
		Case "NUMBERS"
			Title = loc.Localize("title_numbers")
			Question = loc.Localize("quest_numbers")
		Case "SHAPES"
			Title = loc.Localize("title_shapes")
			Question = loc.Localize("quest_shapes")
		Case "NATIONAL_CULTURE"
			Title = loc.Localize("title_culture")
			Question = loc.Localize("quest_culture")
		Case "PROVINCE"
			Title = loc.Localize("title_province")
			Question = loc.Localize("quest_province")
		Case "MATH"
			Title = loc.Localize("title_math")
			Question = loc.Localize("quest_math")
		Case "COLORS", "COUNTING", "MEMORY"
			Title = loc.Localize("title_" & Category.ToLowerCase)
			Question = loc.Localize("quest_" & Category.ToLowerCase)
		Case Else
			Title = loc.Localize("title_else")
			Question = loc.Localize("quest_else")
	End Select
    
	Return CreateMap("title": Title, "question": Question)
End Sub

 ' autor: @Abdullcadre (https://www.b4x.com/android/forum/members/abdull-cadre.115614/)
' Date: 11/05/2026
' Version: 1.0.1
' Description: Returns a formatted error message with seconds padded to two digits.

'autor: @Abdullcadre (https://www.b4x.com/android/forum/members/abdull-cadre.115614/)
'Date: 12/05/2026
'Version: 1.0.5
'Description: Returns a localized error message based on game category and countdown.

Public Sub GetErrorMessage(Category As String, GameMode As String, Seconds As Int) As String
	Dim BaseMsg As String
	Dim ActionMsg As String
	Dim FormattedSeconds As String
    
	' Friendly base message from localization
	BaseMsg = loc.Localize("err_base") & CRLF
    
	' Format seconds to always have 2 digits (e.g., 1 to 01)
	FormattedSeconds = NumberFormat(Seconds, 2, 0)
    
	' Customize incentive based on game mode using localized keys
	Select Case GameMode
		Case "CHOICE", "MAP"
			ActionMsg = loc.Localize("err_wrong_option")
		Case "SPELLING"
			ActionMsg = loc.Localize("err_spelling")
		Case "TRACE"
			ActionMsg = loc.Localize("err_trace")
		Case Else
			ActionMsg = loc.Localize("err_try_again")
	End Select
    
	' Combine everything: [Base] + [Action] + [in] + [00] + [s]
	Return BaseMsg & ActionMsg & loc.Localize("err_in") & FormattedSeconds & loc.Localize("err_seconds_unit")
End Sub

Private Sub InsertItem(Name As String, Category As String, Status As Int, Description As String)
	sqlCurio.ExecNonQuery2("INSERT INTO tbl_content (item_name, category, status, description) VALUES (?, ?, ?, ?)", _
						   Array As Object(Name, Category, Status, Description))
End Sub

''' <summary>
''' Retorna a charada/dica para ajudar o jogador.
''' </summary>
Public Sub GetItemRiddle(ItemName As String) As String  
	Dim key As String = "hint_" & ItemName
	If loc.HasKey(key) Then Return loc.Localize(key)
	' Sem traducao na lingua actual: tenta o portugues e, por fim, uma dica generica
	Dim res As String = loc.Localize(key)
	If res.ToLowerCase = key.ToLowerCase Then Return loc.Localize("hint_default")
	Return res
End Sub

' Items of a category that are not completed yet (status 0), optionally in random order.
Public Sub GetPendingItems(Category As String, RandomOrder As Boolean) As List
	Dim result As List
	result.Initialize
	Dim query As String = "SELECT item_name FROM tbl_content WHERE category = ? AND status = 0"
	If RandomOrder Then query = query & " ORDER BY RANDOM()"
	Dim rs As ResultSet = sqlCurio.ExecQuery2(query, Array As String(Category.ToUpperCase))
	Do While rs.NextRow
		result.Add(rs.GetString("item_name"))
	Loop
	rs.Close
	Return result
End Sub

' The "description" column of an item ("" when the item does not exist).
Public Sub GetItemDescription(ItemName As String, Category As String) As String
	Dim value As Object = sqlCurio.ExecQuerySingleResult2("SELECT description FROM tbl_content WHERE item_name = ? AND category = ?", _
		Array As String(ItemName, Category.ToUpperCase))
	If value = Null Then Return ""
	Return value
End Sub

' Lista dos nomes (tal como estao na BD) de uma categoria.
Public Sub GetCategoryItems(Category As String) As List
	Dim res As List
	res.Initialize
	Dim rs As ResultSet = sqlCurio.ExecQuery2("SELECT item_name FROM tbl_content WHERE category = ?", Array As String(Category.ToUpperCase))
	Do While rs.NextRow
		res.Add(rs.GetString("item_name"))
	Loop
	rs.Close
	Return res
End Sub

''' <summary>
''' Atualiza o status de um item quando o jogador vence.
''' </summary>
Public Sub MarkAsWon(ItemName As String, Category As String)
	sqlCurio.ExecNonQuery2("UPDATE tbl_content SET status = 1 WHERE item_name = ? AND category = ?", Array As Object(ItemName, Category.ToUpperCase))
End Sub


Sub GetAllgames(Category As String) As Int
	Return sqlCurio.ExecQuerySingleResult2("SELECT count(*) FROM tbl_content WHERE category = ?", Array As String(Category.ToUpperCase)) 
End Sub

Public Sub GetTotalPoints(Category As String) As Int
'	Log(Category)
	Return sqlCurio.ExecQuerySingleResult2("SELECT count(*) FROM tbl_content WHERE status = 1 AND category = ?", Array As String(Category.ToUpperCase))
End Sub


Public Sub GetTotalPassados(Category As String) As Int
	Log(Category)
	Dim total As Int = sqlCurio.ExecQuerySingleResult2( _
	"SELECT COUNT(*) FROM tbl_content WHERE status IN (1,2) AND category = ?", _
	Array As String(Category.ToUpperCase))
	
	Log(total)
	Return total
End Sub

''' <summary>
''' Zera a pontuação de uma categoria específica ou de todo o jogo.
''' Se Category for "", zera tudo.
''' </summary>
Public Sub ResetPoints(Category As String)
	Try
		If Category = "" Then
			sqlCurio.ExecNonQuery("UPDATE tbl_content SET status = 0")
		Else
			sqlCurio.ExecNonQuery2("UPDATE tbl_content SET status = 0 WHERE category = ?", Array As Object(Category.ToUpperCase))
		End If
		Log("Pontuação zerada para: " & IIf(Category = "", "TUDO", Category))
	Catch
		Log("Erro ao zerar pontos: " & LastException)
	End Try 
	' O servico nao mexe na interface: as paginas actualizam-se no B4XPage_Appear.
End Sub

 ' autor: @Abdullcadre
' Date: 13/04/2026
' Version: 1.0.0
' Description: Insere um novo registo de certificado na tabela AC_Certificados.
Public Sub InsertCertificate(FileName As String, Category As String)
	FileName = "C" & DateTime.Now & "_" & FileName ' nome unico: nunca substitui um certificado anterior
	Try  
		Dim Out As OutputStream
		Out = File.OpenOutput(File.DirInternal, FileName, False)
		Utils.GerarCertificado(Category).WriteToStream(Out, 100, "PNG")
		Out.Close 
		sqlCurio.ExecNonQuery2("INSERT INTO AC_Certificados (file_name, category) VALUES (?, ?)", _
            Array As String(FileName, Category))
		Log("Registo de certificado inserido: " & FileName)
	Catch
		Log("Erro ao inserir certificado: " & LastException.Message)
	End Try
End Sub

' autor: @Abdullcadre
' Date: 13/04/2026
' Version: 1.0.0
' Description: Retrieves all certificates from the database ordered by the most recent.
Public Sub ListCertificates As List
	Dim Results As List
	Results.Initialize
    
	' Consulta SQL formatando a data via SQLite
	Dim Query As String = "SELECT id, file_name, category, strftime('%d/%m/%Y %H:%M', data_conquista) as data_fmt FROM AC_Certificados ORDER BY id DESC"
    
	Dim rs As ResultSet = sqlCurio.ExecQuery(Query)
    
	Do While rs.NextRow
		Dim item As AC_CertificateItem
		item.Initialize
		item.ID = rs.GetInt("id")
		item.FileName = rs.GetString("file_name")
		item.Category = rs.GetString("category")
		item.DateAdded = rs.GetString("data_fmt")
        
		Results.Add(item)
	Loop
    
	rs.Close
	Return Results
End Sub



Public Sub HasCertificate(Category As String) As Boolean
	Return sqlCurio.ExecQuerySingleResult2("SELECT count(*) FROM AC_Certificados WHERE category = ?", Array As String(Category.ToUpperCase)) > 0
End Sub

' Guarda o certificado quando a categoria fica 100% concluida (uma unica vez).
Public Sub AwardCertificateIfComplete(Category As String)
	Category = Category.ToUpperCase
	Dim total As Int = GetAllgames(Category)
	If total = 0 Or GetTotalPoints(Category) < total Then Return
	If HasCertificate(Category) Then Return
	InsertCertificate(Category & ".png", Category)
End Sub

Public Sub GetTotalCertificados As Int
	Return sqlCurio.ExecQuerySingleResult("SELECT count(*) FROM AC_Certificados")
End Sub

' ############################################################
' SYSTEM EVENTS
' ############################################################

Sub Service_TaskRemoved
End Sub

Sub Application_Error (Error As Exception, StackTrace As String) As Boolean
	Return True
End Sub

Sub Service_Destroy
	NativeMe.RunMethod("ttsRelease", Null)
	NativeMe.RunMethod("fxRelease", Null)
	If sqlCurio.IsInitialized Then sqlCurio.Close
End Sub

#If JAVA
import android.media.AudioAttributes;
import android.media.SoundPool;
import android.speech.tts.TextToSpeech;
import java.util.HashMap;
import java.util.Locale;

// ---------- Efeitos sonoros (SoundPool) ----------
private static SoundPool pool;
private static final HashMap<String, Integer> soundIds = new HashMap<String, Integer>();

public static void fxInit() {
	if (pool != null) return;
	AudioAttributes attrs = new AudioAttributes.Builder()
		.setUsage(AudioAttributes.USAGE_GAME)
		.setContentType(AudioAttributes.CONTENT_TYPE_SONIFICATION)
		.build();
	pool = new SoundPool.Builder().setMaxStreams(4).setAudioAttributes(attrs).build();
}

public static void fxLoad(String key, String path) {
	if (pool == null) fxInit();
	soundIds.put(key, pool.load(path, 1));
}

public static void fxPlay(String key, float volume) {
	Integer id = soundIds.get(key);
	if (pool != null && id != null) pool.play(id, volume, volume, 1, 0, 1f);
}

public static void fxRelease() {
	if (pool != null) { pool.release(); pool = null; soundIds.clear(); }
}

// ---------- Voz (TextToSpeech) ----------
private static TextToSpeech tts;
private static boolean ttsReady;
private static String ttsLocale = "";

public static void ttsInit() {
	if (tts != null) return;
	tts = new TextToSpeech(anywheresoftware.b4a.BA.applicationContext, new TextToSpeech.OnInitListener() {
		@Override
		public void onInit(int status) {
			ttsReady = (status == TextToSpeech.SUCCESS);
		}
	});
}

public static void ttsSpeak(String text, String lang, String country) {
	if (tts == null || !ttsReady) return;
	String key = lang + "_" + country;
	if (!key.equals(ttsLocale)) {
		int r = tts.setLanguage(new Locale(lang, country));
		if (r < 0 && lang.equals("pt")) tts.setLanguage(new Locale("pt", "BR"));
		tts.setSpeechRate(0.85f); // um pouco mais lento, melhor para criancas
		ttsLocale = key;
	}
	tts.speak(text, TextToSpeech.QUEUE_FLUSH, null, "dyondza");
}

public static void ttsRelease() {
	if (tts != null) { tts.shutdown(); tts = null; ttsReady = false; ttsLocale = ""; }
}
#End If
