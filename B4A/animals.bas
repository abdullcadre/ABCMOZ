B4A=true
Group=Default Group
ModulesStructureVersion=1
Type=Class
Version=13.4
@EndOfDesignText@
Sub Class_Globals
	Private Root As B4XView 'ignore
	Private xui As XUI 'ignore
'	Private AC_WordGameView1 As AC_WordGameView
	Private SD_Keyboard1 As SD_Keyboard
'	Private EditText1 As B4XView
	Private AC_WordGameView1 As AC_WordGameView
	Dim rain_effect As rain
End Sub

'You can add more parameters here.
Public Sub Initialize As Object
	Return Me
End Sub

'This event will be called once, before the page becomes visible.
Private Sub B4XPage_Created (Root1 As B4XView)
	Root = Root1
	'load the layout to Root
	Root.LoadLayout("animal") 
	rain_effect.Initialize(Root)
	SD_Keyboard1.SpecialKeyFont=xui.CreateMaterialIcons(16)
	AC_WordGameView1.SetWord("GATO")
	' 1. Inicializa o Teclado e as Teclas
	Dim Ck As CustomKey
	Ck.Initialize
	Ck.AddSimpleCharToNewRow(Regex.Split(",","Q,W,E,R,T,Y,U,I,O,P"))
	Ck.AddSimpleCharToNewRow(Regex.Split(",","A,S,D,F,G,H,J,K,L"))
	' Importante: "Canc" deve ser tratado no evento DigitSpecialKey
	Ck.AddSimpleCharToNewRow(Regex.Split(",","Z,X,C,V,B,N,M,Canc"))
	' No Sub Class_Globals, adicione:
	Private hiddenInput As EditText
	' No Sub DesignerCreateView, adicione no final:
	hiddenInput.Initialize("HiddenInput")
	Dim xHidden As B4XView = hiddenInput
	xHidden.Visible = False ' Fica invisível
	Root.AddView(xHidden, 0, 0, 10dip, 10dip) ' Adicionado ao painel mas escondido
	SD_Keyboard1.SetKeyboard(xHidden,"TextField2",Ck,False,xHidden)
End Sub

' No evento do dígito (Letras)
Private Sub SD_Keyboard1_Digit(Key As String)
	' 1. Limpeza básica (remover espaços se existirem)
	Dim CleanKey As String = Key.Trim
'	Log("CleanKey: "&CleanKey)
	' 2. Se for vazio, não fazemos nada (ou tratamos como backspace se o teclado enviar vazio no delete)
	If CleanKey = "" Then 
		Log("here")
	End If
'	Log(IsLetter(CleanKey))
	' 3. Validação: Só processa se for uma letra
	If IsLetter(CleanKey) Then
		AC_WordGameView1.AddChar(CleanKey)	 
	Else
		AC_WordGameView1.Backspace
	End If
End Sub
 
Sub IsLetter (c As String) As Boolean
	Dim pattern As String = "\p{L}+"
	Return Regex.IsMatch( pattern, c)
End Sub
'
 ' Este evento é disparado automaticamente pela classe quando a última letra é inserida
Sub AC_WordGameView1_Finished (FullWord As String, Success As Boolean)
	If Success Then
		Log("Excelente! Palavra correta: " & FullWord)
		rain_effect.Celebrate(rain_effect.MODE_EXPLOSION)
		' Aqui pode carregar o próximo nível ou mostrar um som de vitória
	Else
		AC_WordGameView1.Shake 
		Sleep(500)
		AC_WordGameView1.ClearAll
	End If
End Sub