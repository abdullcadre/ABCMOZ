B4A=true
Group=Default Group
ModulesStructureVersion=1
Type=Service
Version=9.85
@EndOfDesignText@
#Region  Service Attributes 
	#StartAtBoot: False
	#ExcludeFromLibrary: True
#End Region

Sub Process_Globals
	'These global variables will be declared once when the application starts.
	'These variables can be accessed from all modules.
	' Database & Media
	Public sqlCurio As SQL
	Private Const DB_NAME As String = "curio_learning1.db"
End Sub

Sub Service_Create
	'This is the program entry point.
	'This is a good place to load resources that are not specific to a single activity.
	InitDatabase 
End Sub

Sub Service_Start (StartingIntent As Intent)
	Service.StopAutomaticForeground 'Starter service can start in the foreground state in some edge cases.
End Sub

Sub Service_TaskRemoved
	'This event will be raised when the user removes the app from the recent apps list.
End Sub

'Return true to allow the OS default exceptions handler to handle the uncaught exception.
Sub Application_Error (Error As Exception, StackTrace As String) As Boolean
	Return True
End Sub

Sub Service_Destroy

End Sub



Public Sub InitDatabase
	If sqlCurio.IsInitialized = False Then
		sqlCurio.Initialize(File.DirInternal, DB_NAME, True)
	End If
	' Tabela unificada para Letras e Números
	sqlCurio.ExecNonQuery("CREATE TABLE IF NOT EXISTS tbl_items (id TEXT, category TEXT, status INTEGER, PRIMARY KEY (id, category))")
	Dim count As Int = sqlCurio.ExecQuerySingleResult("SELECT count(*) FROM tbl_items")
If count = 0 Then PopulateDefaultData
'Private Sub SetupDatabase
	' Adicionamos a coluna 'vencido' (0 = não, 1 = sim)
	sqlCurio.ExecNonQuery("CREATE TABLE IF NOT EXISTS animals (id INTEGER PRIMARY KEY, name TEXT, vencido INTEGER DEFAULT 0)")
    
	Dim count As Int = sqlCurio.ExecQuerySingleResult("SELECT count(*) FROM animals")
	If count = 0 Then
		Dim names As List = Array As String("GATO", "CÃO", "LEÃO", "TIGRE", "ZEBRA", "GIRAFA", "MACACO", "COELHO", _
                                            "RATO", "VACA", "CAVALO", "ELEFANTE", "PATO", "GALINHA", _
                                            "PERU", "OVELHA", "CABRA", "PEIXE", "COBRA")
											
											
		Dim namesTest As List = Array As String("GATO", "CÃO", "LEÃO")
		For Each n As String In namesTest
			sqlCurio.ExecNonQuery2("INSERT INTO animals (name, vencido) VALUES (?, 0)", Array As Object(n))
		Next
	End If
End Sub
Private Sub PopulateDefaultData
	sqlCurio.BeginTransaction
	Try
		' Letras A-Z
		Dim Alphabet As String = "ABCDEFGHIJKLMNOPQRSTUVWXYZ"
		For i = 0 To Alphabet.Length - 1
			Dim letter As String = Alphabet.CharAt(i)
			Dim status As Int = IIf(letter = "A", 0, 1) ' 'A' começa desbloqueada
			sqlCurio.ExecNonQuery2("INSERT INTO tbl_items VALUES (?, ?, ?)", Array(letter, "ALPHABET", status))
		Next
		
		' Números 1-20
		For n = 1 To 20
			Dim num As String = n
			Dim status As Int = IIf(n = 1, 0, 1) ' '1' começa desbloqueado
			sqlCurio.ExecNonQuery2("INSERT INTO tbl_items VALUES (?, ?, ?)", Array(num, "NUMBERS", status))
		Next
		
		sqlCurio.TransactionSuccessful
	Catch
		Log("Error Populating: " & LastException)
	End Try
	sqlCurio.EndTransaction
End Sub


Public Sub GetTotalPoints(Category As String) As Int
	Dim query As String = "SELECT count(*) FROM tbl_items WHERE status = 0  AND category = '"&Category&"'"
	Return sqlCurio.ExecQuerySingleResult(query)
End Sub