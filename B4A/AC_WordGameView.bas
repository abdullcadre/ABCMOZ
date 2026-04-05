B4A=true
Group=Default Group
ModulesStructureVersion=1
Type=Class
Version=13.4
@EndOfDesignText@
'autor: @Abdullcadre (https://www.b4x.com/android/forum/members/abdull-cadre.115614/)
'Date: 05/04/2026
'Version: 2.0.0
'Description: Advanced Word Input Row with strict single-char, auto-navigation, and custom UI.

#DesignerProperty: Key: CellColor, DisplayName: Cell Background, FieldType: Color, DefaultValue: 0xFFFFFFFF
#DesignerProperty: Key: BorderColor, DisplayName: Border Color, FieldType: Color, DefaultValue: 0xFF000000
#DesignerProperty: Key: FocusColor, DisplayName: Focus Border Color, FieldType: Color, DefaultValue: 0xFF2D8879
#DesignerProperty: Key: TextColor, DisplayName: Text Color, FieldType: Color, DefaultValue: 0xFF000000
#DesignerProperty: Key: CornerRadius, DisplayName: Corner Radius, FieldType: Int, DefaultValue: 8

#Event: Finished (FullWord As String, Success As Boolean)

Sub Class_Globals
	Private mEventName As String 'ignore
	Private mCallBack As Object 'ignore
	Public mBase As B4XView
	Private xui As XUI
	Public Tag As Object
    
	' UI Properties
	Private mCellColor As Int
	Private mBorderColor As Int
	Private mFocusColor As Int
	Private mTextColor As Int
	Private mCornerRadius As Int
    
	' Data Logic
	Private editCells As List
	Private targetWord As String
	Private currentIndex As Int = 0
End Sub

Public Sub Initialize (Callback As Object, EventName As String)
	mEventName = EventName
	mCallBack = Callback
	editCells.Initialize
End Sub

Public Sub DesignerCreateView (Base As Object, Lbl As Label, Props As Map)
	mBase = Base
	Tag = mBase.Tag
	mBase.Tag = Me
    
	mCellColor = xui.PaintOrColorToColor(Props.Get("CellColor"))
	mBorderColor = xui.PaintOrColorToColor(Props.Get("BorderColor"))
	mFocusColor = xui.PaintOrColorToColor(Props.Get("FocusColor"))
	mTextColor = xui.PaintOrColorToColor(Props.Get("TextColor"))
	mCornerRadius = Props.Get("CornerRadius")
End Sub

Private Sub Base_Resize (Width As Double, Height As Double)
	If targetWord <> "" Then CreateCells
End Sub

' Define a palavra e reinicia o estado
Public Sub SetWord(Word As String)
	targetWord = Word.ToUpperCase
	currentIndex = 0
	CreateCells
End Sub

Private Sub CreateCells
	mBase.RemoveAllViews
	editCells.Clear
    
	Dim count As Int = targetWord.Length
	If count = 0 Then Return
    
	Dim margin As Float = 4dip
	Dim cellWidth As Float = (mBase.Width / count) - (margin * 2)
	Dim cellHeight As Float = mBase.Height - 10dip
    
	For i = 0 To count - 1
		Dim lbl As Label
		lbl.Initialize("")
		Dim xlbl As B4XView = lbl
        
		xlbl.TextColor = mTextColor
		xlbl.SetTextAlignment("CENTER", "CENTER")
		xlbl.Font = xui.CreateDefaultBoldFont(20)
		xlbl.Tag = i
		
		' Desenha o estado inicial
		UpdateCellVisual(xlbl, False)
        
		mBase.AddView(xlbl, i * (cellWidth + (margin * 2)) + margin, 5dip, cellWidth, cellHeight)
		editCells.Add(xlbl)
	Next
	
	currentIndex = 0
	UpdateFocus
End Sub

' Método invocado pelo SD_Keyboard para inserir letra
Public Sub AddChar(Letter As String)
	If currentIndex >= editCells.Size Then Return
	
	Dim currentCell As B4XView = editCells.Get(currentIndex)
	
	' Garante apenas 1 caracter e sempre maiúsculo
	Dim char1 As String = Letter.ToUpperCase
	If char1.Length > 1 Then char1 = char1.CharAt(0)
	
	currentCell.Text = char1
	UpdateCellVisual(currentCell, False) ' Remove destaque de foco da célula atual
	
	If currentIndex < editCells.Size - 1 Then
		currentIndex = currentIndex + 1
		UpdateFocus
	Else
		' Se chegou na última, mantém o índice no fim mas valida
		CheckFinalWord
	End If
End Sub

' Método invocado pelo SD_Keyboard para apagar (Backspace)
Public Sub Backspace
	If editCells.Size = 0 Then Return
	
	Dim currentCell As B4XView = editCells.Get(currentIndex)
	
	' Se a célula atual tem texto, limpa mas fica nela
	If currentCell.Text <> "" Then
		currentCell.Text = ""
	Else
		' Se já está vazia, volta para a anterior e limpa
		UpdateCellVisual(currentCell, False)
		If currentIndex > 0 Then
			currentIndex = currentIndex - 1
			Dim prevCell As B4XView = editCells.Get(currentIndex)
			prevCell.Text = ""
		End If
	End If
	UpdateFocus
End Sub

Private Sub UpdateFocus
	For i = 0 To editCells.Size - 1
		Dim v As B4XView = editCells.Get(i)
		UpdateCellVisual(v, (i = currentIndex))
	Next
End Sub

Private Sub UpdateCellVisual(v As B4XView, IsFocused As Boolean)
	Dim clr As Int = mBorderColor
	If IsFocused Then clr = mFocusColor
	v.SetColorAndBorder(mCellColor, 2dip, clr, mCornerRadius)
End Sub

Private Sub CheckFinalWord
	Dim sb As StringBuilder
	sb.Initialize
	For Each v As B4XView In editCells
		sb.Append(v.Text)
	Next
    
	If xui.SubExists(mCallBack, mEventName & "_Finished", 2) Then
		CallSub3(mCallBack, mEventName & "_Finished", sb.ToString, sb.ToString = targetWord)
	End If
End Sub

' Retorna a primeira célula para vincular ao SD_Keyboard (mesmo sendo Label, o SD_Keyboard aceita o painel pai)
Public Sub GetFirstCell As B4XView
'	If editCells.Size > 0 Then 
		Log(editCells.Get(0))
		Return editCells.Get(0)
		
'	End If
'	Return mBase
End Sub


' Retorna a palavra que o utilizador deve adivinhar
Public Sub GetTargetWord As String
	Return targetWord
End Sub

' Retorna a posição atual do cursor (0 a Word.Length)
Public Sub GetCurrentIndex As Int
	Return currentIndex
End Sub

' Retorna o tamanho total da palavra (útil para loops externos)
Public Sub GetWordLength As Int
	Return targetWord.Length
End Sub

' Verifica se todas as células já foram preenchidas
Public Sub IsComplete As Boolean
	Return currentIndex >= editCells.Size
End Sub

' Limpa todas as células e reinicia o estado do cursor
Public Sub ClearAll
	For Each v As B4XView In editCells
		v.Text = ""
	Next
	currentIndex = 0
	UpdateFocus
End Sub

' Cria um efeito de vibração visual (útil para indicar erro)
Public Sub Shake
	Dim OriginalLeft As Int = mBase.Left
	Dim ShakeDist As Int = 10dip
	Dim Duration As Int = 50
	
	' Sequência de movimentos rápidos
	For i = 1 To 3
		mBase.SetLayoutAnimated(Duration, OriginalLeft - ShakeDist, mBase.Top, mBase.Width, mBase.Height)
		Sleep(Duration)
		mBase.SetLayoutAnimated(Duration, OriginalLeft + ShakeDist, mBase.Top, mBase.Width, mBase.Height)
		Sleep(Duration)
	Next
	
	' Volta à posição original
	mBase.SetLayoutAnimated(Duration, OriginalLeft, mBase.Top, mBase.Width, mBase.Height)
End Sub