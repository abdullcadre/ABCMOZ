B4A=true
Group=Default Group
ModulesStructureVersion=1
Type=Class
Version=13.4
@EndOfDesignText@
' ************************************************************
' autor: @Abdullcadre (https://www.b4x.com/android/forum/members/abdull-cadre.115614/)
' Date: 08/04/2026
' Version: 1.3.0
' Description: Ultra-automated Multiple Choice View com suporte a categorias.
'              Gera distratores inteligentes baseados no contexto (Animais, Frutas, etc).
' ************************************************************

#DesignerProperty: Key: SelectedColor, DisplayName: Selected Color, FieldType: Color, DefaultValue: 0xFF2D8879
#DesignerProperty: Key: DefaultColor, DisplayName: Default Color, FieldType: Color, DefaultValue: 0xFFFFFFFF
#DesignerProperty: Key: TextColor, DisplayName: Text Color, FieldType: Color, DefaultValue: 0xFF000000
#DesignerProperty: Key: CornerRadius, DisplayName: Corner Radius, FieldType: Int, DefaultValue: 10

#Event: OptionSelected (Value As String, IsCorrect As Boolean)

Sub Class_Globals
	Private mEventName As String
	Private mCallBack As Object
	Public mBase As B4XView
	Private xui As XUI
    
	' UI Props
	Private mSelectedColor As Int
	Private mDefaultColor As Int
	Private mTextColor As Int
	Private mCornerRadius As Int
    
	' Data
	Private optionsButtons As List
	Private correctAnswer As String
	
	' Pool de dados organizado por categorias para distratores inteligentes
	Private CategoryPools As Map
End Sub

Public Sub Initialize (Callback As Object, EventName As String)
	mEventName = EventName
	mCallBack = Callback
	optionsButtons.Initialize
	CategoryPools.Initialize
    
	' Populando os grupos de dados (Podem ser expandidos)
	CategoryPools.Put("ANIMALS", Array As String("LEÃO", "ZEBRA", "ELEFANTE", "GIRAFA", "MACACO", "TIGRE", "COELHO", "GATO", "CÃO"))
	CategoryPools.Put("FRUITS", Array As String("MAÇÃ", "BANANA", "LARANJA", "UVA", "MANGA", "ANANÁS", "MELANCIA", "PERA"))
	CategoryPools.Put("SHAPES", Array As String("CÍRCULO", "QUADRADO", "TRIÂNGULO", "RECTÂNGULO", "ESTRELA", "LOSANGO", "OVAL"))
	CategoryPools.Put("NATIONAL_SYMBOLS", Array As String("BANDEIRA", "EMBLEMA", "HINO", "MAPA", "BRASÃO", "SELO", "MOEDA"))
End Sub

Public Sub DesignerCreateView (Base As Object, Lbl As Label, Props As Map)
	mBase = Base
	mSelectedColor = xui.PaintOrColorToColor(Props.Get("SelectedColor"))
	mDefaultColor = xui.PaintOrColorToColor(Props.Get("DefaultColor"))
	mTextColor = xui.PaintOrColorToColor(Props.Get("TextColor"))
	mCornerRadius = Props.Get("CornerRadius")
End Sub

''' <summary>
''' Configura o desafio. 
''' Category: Define de onde virão os erros (ANIMALS, FRUITS, etc)
''' CorrectWord: A resposta certa.
''' </summary>
Public Sub SetChallenge(Category As String, CorrectWord As String)
	correctAnswer = CorrectWord.ToUpperCase
	mBase.RemoveAllViews
	optionsButtons.Clear
    
	' 1. Seleciona as opções erradas baseadas na categoria informada
	Dim FinalOptions As List = PrepareSmartOptions(Category.ToUpperCase, correctAnswer)
    
	' 2. Build UI
	Dim spacing As Float = 8dip
	Dim btnHeight As Float = (mBase.Height / 4) - spacing
    
	For i = 0 To FinalOptions.Size - 1
		Dim p As B4XView = xui.CreatePanel("Option")
		p.Tag = FinalOptions.Get(i)
		p.SetColorAndBorder(mDefaultColor, 2dip, 0xFFE0E0E0, mCornerRadius)
		
		' Usando Label para melhor controle de texto centralizado que o Button padrão
		Dim lbl As Label
		lbl.Initialize("")
		Dim xlbl As B4XView = lbl
		xlbl.Text = FinalOptions.Get(i)
		xlbl.TextColor = mTextColor
		xlbl.Font = xui.CreateDefaultBoldFont(20)
		xlbl.SetTextAlignment("CENTER", "CENTER")
		
		p.AddView(xlbl, 0, 0, mBase.Width - 10dip, btnHeight)
		mBase.AddView(p, 5dip, i * (btnHeight + spacing), mBase.Width - 10dip, btnHeight)
		optionsButtons.Add(p)
	Next
End Sub

Private Sub PrepareSmartOptions(Cat As String, Correct As String) As List
	Dim choices As List : choices.Initialize
	choices.Add(Correct)
	
	' 1. Obtém o pool da categoria
	Dim currentPool As List : currentPool.Initialize
	If CategoryPools.ContainsKey(Cat) Then
		Dim items() As String = CategoryPools.Get(Cat)
		currentPool.AddAll(items)
	Else
		currentPool.AddAll(Array As String("OPÇÃO A", "OPÇÃO B", "OPÇÃO C", "OPÇÃO D"))
	End If
	
	' 2. Remove a resposta correta para não duplicar nas opções
	Dim index As Int = currentPool.IndexOf(Correct)
	If index > -1 Then currentPool.RemoveAt(index)
    
	' 3. Seleciona 3 distratores aleatórios
	Do While choices.Size < 4 And currentPool.Size > 0
		Dim r As Int = Rnd(0, currentPool.Size)
		choices.Add(currentPool.Get(r))
		currentPool.RemoveAt(r)
	Loop
    
	' 4. Embaralha o resultado final (Onde estava o erro)
	Return ShuffleList(choices)
End Sub

' Método robusto para embaralhar qualquer lista em B4X
Private Sub ShuffleList(L As List) As List
	Dim res As List : res.Initialize
	Dim tempList As List : tempList.Initialize
	tempList.AddAll(L) ' Copia para não destruir a original
	
	Do While tempList.Size > 0
		Dim i As Int = Rnd(0, tempList.Size)
		res.Add(tempList.Get(i))
		tempList.RemoveAt(i)
	Loop
	Return res
End Sub
 

Private Sub Option_Click
	Dim chosen As B4XView = Sender
    
	' Reset UI
	For Each b As B4XView In optionsButtons
		b.SetColorAndBorder(mDefaultColor, 2dip, 0xFFE0E0E0, mCornerRadius)
	Next
    
	' Highlight selecionado
	chosen.SetColorAndBorder(mSelectedColor, 4dip, mSelectedColor, mCornerRadius)
    
	Dim isCorrect As Boolean = (chosen.Tag = correctAnswer)
    
	' Evento para o Callback
	If xui.SubExists(mCallBack, mEventName & "_OptionSelected", 2) Then
		CallSub3(mCallBack, mEventName & "_OptionSelected", chosen.Tag, isCorrect)
	End If
End Sub