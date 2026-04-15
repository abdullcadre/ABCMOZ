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
	Private Const DB_NAME As String = "oa.db" ' Alterado o nome para refletir nova estrutura
	Public xui As XUI
	Dim kvs As KeyValueStore 
	Type AC_CertificateItem (ID As Int, FileName As String, Category As String, DateAdded As String)
End Sub

Sub Service_Create
	kvs.Initialize(File.DirInternal,DB_NAME)
	If kvs.ContainsKey("volume") =False Then
		kvs.Put("music",True)
		kvs.Put("fx",True)
		kvs.Put("help",True)
		kvs.Put("volume",100)
		
	End If 
	InitDatabase
End Sub

Sub Service_Start (StartingIntent As Intent)
	Service.StopAutomaticForeground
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
	' 1. Criação da tabela unificada com suporte a charadas (description)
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
	' 3. Seed data
	Dim count As Int = sqlCurio.ExecQuerySingleResult("SELECT count(*) FROM tbl_content")
	If count = 0 Then
		PopulateInitialData
	End If 
	Catch
		Log(LastException)
	End Try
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
		InsertItem("TAMBOR MAPIKO", "NATIONAL_CULTURE", 0, "Sou o tambor de Cabo Delgado, feito de tronco e pele de animal, usado no Mapiko.")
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
		sqlCurio.TransactionSuccessful
		Log("Database seeded successfully.")
	Catch
		Log("Error seeding database: " & LastException)
	End Try
	sqlCurio.EndTransaction
End Sub
 

Private Sub InsertItem(Name As String, Category As String, Status As Int, Description As String)
	sqlCurio.ExecNonQuery2("INSERT INTO tbl_content (item_name, category, status, description) VALUES (?, ?, ?, ?)", _
						   Array As Object(Name, Category, Status, Description))
End Sub

''' <summary>
''' Retorna a charada/dica para ajudar o jogador.
''' </summary>
Public Sub GetItemRiddle(ItemName As String) As String
	Dim res As String = sqlCurio.ExecQuerySingleResult2("SELECT description FROM tbl_content WHERE item_name = ?", Array As String(ItemName))
	If res = "" Or res = Null Then Return "Consegues adivinhar o que é?"
	Return res
End Sub

''' <summary>
''' Atualiza o status de um item quando o jogador vence.
''' </summary>
Public Sub MarkAsWon(ItemName As String)
	sqlCurio.ExecNonQuery2("UPDATE tbl_content SET status = 1 WHERE item_name = ?", Array As Object(ItemName))
End Sub

Public Sub GetTotalPoints(Category As String) As Int
	Return sqlCurio.ExecQuerySingleResult2("SELECT count(*) FROM tbl_content WHERE status = 1 AND category = ?", Array As String(Category.ToUpperCase))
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
End Sub

 ' autor: @Abdullcadre
' Date: 13/04/2026
' Version: 1.0.0
' Description: Insere um novo registo de certificado na tabela AC_Certificados.
Public Sub InsertCertificate(FileName As String, Category As String)
	FileName="C"&Rnd(0,99)&"_"&FileName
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
	If sqlCurio.IsInitialized Then sqlCurio.Close
End Sub