B4A=true
Group=Default Group
ModulesStructureVersion=1
Type=Service
Version=9.85
@EndOfDesignText@
' ############################################################
' autor: @Abdullcadre (https://www.b4x.com/android/forum/members/abdull-cadre.115614/)
' Date: 08/04/2026
' Version: 1.2.0
' Description: Centralized database management for Curio Learning. 
' Unified table structure for all categories (Animals, Fruits, Alphabet, Numbers).
' ############################################################

#Region Service Attributes 
	#StartAtBoot: False
	#ExcludeFromLibrary: True
#End Region

Sub Process_Globals
	Public sqlCurio As SQL
	Private Const DB_NAME As String = "b1g881.db" 
End Sub

Sub Service_Create
	InitDatabase
End Sub

Sub Service_Start (StartingIntent As Intent)
	Service.StopAutomaticForeground
End Sub

' ############################################################
' DATABASE CORE
' ############################################################

Public Sub InitDatabase
	If sqlCurio.IsInitialized = False Then
		sqlCurio.Initialize(File.DirInternal, DB_NAME, True)
	End If
	
	' Unified table for everything: name, category, and status (0 = locked/not won, 1 = unlocked/won)
	sqlCurio.ExecNonQuery("CREATE TABLE IF NOT EXISTS tbl_content (" & _
						  "id INTEGER PRIMARY KEY AUTOINCREMENT, " & _
						  "item_name TEXT, " & _
						  "category TEXT, " & _
						  "status INTEGER DEFAULT 0)")
						  
	' Check if we need to seed initial data
	Dim count As Int = sqlCurio.ExecQuerySingleResult("SELECT count(*) FROM tbl_content")
	If count = 0 Then
		PopulateInitialData
	End If
End Sub

Private Sub PopulateInitialData
	sqlCurio.BeginTransaction
	Try
		' 1. Seed Animals
		SeedCategory("ANIMALS", Array As String("GATO", "CÃO", "LEÃO", "TIGRE", "ZEBRA", "GIRAFA", "MACACO", _
                                                "COELHO", "RATO", "VACA", "CAVALO", "ELEFANTE", "PATO", _
                                                "GALINHA", "PERU", "OVELHA", "CABRA", "PEIXE", "COBRA"))
        
		' 2. Seed Fruits
		SeedCategory("FRUITS", Array As String("MAÇÃ", "BANANA", "LARANJA", "UVA", "MELANCIA", "MORANGO", _
                                               "ABACAXI", "PERA", "MANGA", "LIMOEIRO", "CEREJA", "KIWI"))
        
		' 3. Seed Alphabet
		Dim Alphabet As String = "ABCDEFGHIJKLMNOPQRSTUVWXYZ"
		For i = 0 To Alphabet.Length - 1
			Dim letter As String = Alphabet.CharAt(i)
			InsertItem(letter, "ALPHABET", 0)
		Next

		' 4. Seed Numbers (1-20)
		For n = 1 To 20
			InsertItem(n, "NUMBERS", 0)
		Next

		' --- NOVAS CATEGORIAS ---

		' 5. Formas Geométricas
		SeedCategory("SHAPES", Array As String("CÍRCULO", "TRIÂNGULO", "QUADRADO", "RETÂNGULO", "LOSANGO", "TRAPÉZIO", "PENTÁGONO", "OVAL", "HEXÁGONO"))

		' 6. Símbolos Nacionais
		SeedCategory("NATIONAL_SYMBOLS", Array As String("BANDEIRA", "EMBLEMA", "MAPA"))
        
		sqlCurio.TransactionSuccessful
		Log("Database seeded successfully with new categories.")
	Catch
		Log("Error seeding database: " & LastException)
	End Try
	sqlCurio.EndTransaction
End Sub

' ############################################################
' DB HELPERS (CRUD)
' ############################################################

Private Sub SeedCategory(CategoryName As String, Items() As String)
	For Each item As String In Items
		InsertItem(item, CategoryName, 0)
	Next
End Sub

Private Sub InsertItem(Name As String, Category As String, Status As Int)
	Log(Name) 
	sqlCurio.ExecNonQuery2("INSERT INTO tbl_content (item_name, category, status) VALUES (?, ?, ?)", _
						   Array As Object(Name, Category, Status))
End Sub

''' <summary>
''' Returns the count of completed (won) items for a specific category.
''' </summary>
Public Sub GetTotalPoints(Category As String) As Int
	Dim query As String = "SELECT count(*) FROM tbl_content WHERE status = 1 AND category = ?"
	Return sqlCurio.ExecQuerySingleResult2(query, Array As String(Category.ToUpperCase))
End Sub

''' <summary>
''' Resets a category progress (sets all status to 0).
''' </summary>
Public Sub ResetCategoryProgress(Category As String)
	sqlCurio.ExecNonQuery2("UPDATE tbl_content SET status = 0 WHERE category = ?", _
						   Array As Object(Category.ToUpperCase))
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