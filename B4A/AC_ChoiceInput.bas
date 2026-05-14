B4A=true
Group=Default Group
ModulesStructureVersion=1
Type=Class
Version=13.4
@EndOfDesignText@
' ************************************************************
' autor: @Abdullcadre (https://www.b4x.com/android/forum/members/abdull-cadre.115614/)
' Date: 09/04/2026
' Version: 1.4.0
' Description: Automated Multiple Choice View with smart distractors and visual feedback.
' ************************************************************

#DesignerProperty: Key: CorrectColor, DisplayName: Correct Color, FieldType: Color, DefaultValue: 0xFF237843
#DesignerProperty: Key: WrongColor, DisplayName: Wrong Color, FieldType: Color, DefaultValue: 0xFFB00020
#DesignerProperty: Key: WrongTextColor, DisplayName: Wrong text Color, FieldType: Color, DefaultValue: 0xFFB00020
#DesignerProperty: Key: DefaultColor, DisplayName: Default Color, FieldType: Color, DefaultValue: 0xFFFFFFFF
#DesignerProperty: Key: TextColor, DisplayName: Text Color, FieldType: Color, DefaultValue: 0xFF000000
#DesignerProperty: Key: CornerRadius, DisplayName: Corner Radius, FieldType: Int, DefaultValue: 10
#DesignerProperty: Key: VerticalPadding, DisplayName: Top/Bottom Padding, FieldType: Int, DefaultValue: 10

#Event: OptionSelected (Value As String, IsCorrect As Boolean)

Sub Class_Globals
	Private mEventName As String
	Private mCallBack As Object
	Public mBase As B4XView
	Private xui As XUI
	
	' UI Properties
	Private mCorrectColor As Int
	Private mWrongColor As Int
	Private mWrongTextColor As Int
	Private mDefaultColor As Int
	Private mTextColor As Int
	Private mCornerRadius As Int
	Private mVerticalPadding As Int
	
	' Data
	Private optionsButtons As List
	Private correctAnswer As String
	Private CategoryPools As Map
	
	
	Dim IsProcessing As Boolean = False
End Sub

Public Sub Initialize (Callback As Object, EventName As String)
	mEventName = EventName
	mCallBack = Callback
	optionsButtons.Initialize
	CategoryPools.Initialize
	' Populate data pools - Category in English, Values in Portuguese (Bilingual Flow)

	' 1. Animais
	CategoryPools.Put("ANIMALS", Array As String("LEÃO","BUFALO","ZEBRA", "ELEFANTE", "GIRAFA", "MACACO", "TIGRE", "COELHO", "GATO", "CÃO", "VACA", "PATO", "GALINHA", "PEIXE"))
	CategoryPools.Put("MATH", Array As String("1","2","3"))

	' 2. Frutas
	CategoryPools.Put("FRUITS", Array As String("MALAMBE","MAFURA","MAÇÃ", "BANANA", "LARANJA", "UVA", "MANGA", "ANANÁS", "MELANCIA", "PERA", "LIMÃO", "MORANGO"))

	' 3. Formas Geométricas
	CategoryPools.Put("SHAPES", Array As String("CÍRCULO", "QUADRADO", "TRIÂNGULO", "RETÂNGULO", "ESTRELA", "LOSANGO", "OVAL"))

	' 4. National Culture (Moçambique) - Unified Symbols, Instruments and Heritage
	CategoryPools.Put("NATIONAL_CULTURE", Array As String( _
    "BANDEIRA", "EMBLEMA", _
    "CHIGOVIA", "CHIPENDANE", "CHIQUITSI", "TIMBILA", "MAPIKO", _
	"CAPULANA", "ZAMBEZE", "MARRABENTA", "MATAPA", "MONUMENTO","BATUQUE"))
	
	' 5. Provinces, Rivers and Locations (Moçambique)
	CategoryPools.Put("PROVINCE", Array As String( _
    "MAPUTO", "GAZA", "INHAMBANE", "SOFALA", "MANICA", "TETE", _
    "ZAMBEZIA", "NAMPULA", "CABO DELGADO", "NIASSA", _
    "ZAMBEZE", "LIMPOPO", "SAVE", "LICUNGO", _
    "XAI-XAI", "INHARRIME", "BEIRA", "NACALA", "PEMBA", "LICHINGA"))
End Sub

Public Sub DesignerCreateView (Base As Object, Lbl As Label, Props As Map)
	mBase = Base
	mCorrectColor = xui.PaintOrColorToColor(Props.Get("CorrectColor"))
	mWrongColor = xui.PaintOrColorToColor(Props.Get("WrongColor"))
	mWrongTextColor = xui.PaintOrColorToColor(Props.GetDefault("WrongTextColor",Colors.Magenta))
	mDefaultColor = xui.PaintOrColorToColor(Props.Get("DefaultColor"))
	mTextColor = xui.PaintOrColorToColor(Props.Get("TextColor"))
	mCornerRadius = Props.Get("CornerRadius")
	mVerticalPadding = Props.Get("VerticalPadding")
End Sub

''' <summary>
''' Set up the challenge with smart distractors.
''' </summary>
Public Sub SetChallenge(Category As String, CorrectWord As String)
	correctAnswer = CorrectWord.ToUpperCase
	mBase.RemoveAllViews
	optionsButtons.Clear
    
	Dim FinalOptions As List = PrepareSmartOptions(Category.ToUpperCase, correctAnswer)
    
	' Layout Calculations
	Dim totalHeight As Float = mBase.Height - (2 * mVerticalPadding)
	Dim itemSpacing As Float = 8dip
	Dim btnHeight As Float = (totalHeight / 4) - itemSpacing
	
	' Width calculation: 4% to 96% means 92% width, starting at 4%
	Dim viewWidth As Float = mBase.Width * 0.92
	Dim leftMargin As Float = mBase.Width * 0.04
    
	For i = 0 To FinalOptions.Size - 1
		Dim p As B4XView = xui.CreatePanel("Option")
		p.Tag = FinalOptions.Get(i)
		p.SetColorAndBorder(mDefaultColor, 1dip, 0xff325631, mCornerRadius)
		' Fonte
		Dim MyFont As Typeface
		MyFont = Typeface.LoadFromAssets("Livvic-SemiBold.ttf")
		Dim lbl As Label
		lbl.Initialize("")
		Dim xlbl As B4XView = lbl
		xlbl.Text = FinalOptions.Get(i)
		xlbl.TextColor = mTextColor
		xlbl.As(Label).Typeface = MyFont
		xlbl.TextSize = 18
		xlbl.SetTextAlignment("CENTER", "CENTER") 
		p.AddView(xlbl, 0, 0, viewWidth, btnHeight)
'		Utils.ApplyNativeGlass(p,5dip)
		' Vertical positioning including top padding
		Dim topPos As Float = mVerticalPadding + (i * (btnHeight + itemSpacing))
		mBase.AddView(p, leftMargin, topPos, viewWidth, btnHeight)
		optionsButtons.Add(p)
	Next
End Sub

Private Sub PrepareSmartOptions(Cat As String, Correct As String) As List
	Dim choices As List : choices.Initialize
	choices.Add(Correct)
	
	Dim currentPool As List : currentPool.Initialize
	If CategoryPools.ContainsKey(Cat) Then
		Dim items() As String = CategoryPools.Get(Cat)
		currentPool.AddAll(items)
	Else
		currentPool.AddAll(Array As String("OPTION A", "OPTION B", "OPTION C", "OPTION D"))
	End If
	
	Dim index As Int = currentPool.IndexOf(Correct)
	If index > -1 Then currentPool.RemoveAt(index)
    
	Do While choices.Size < 4 And currentPool.Size > 0
		Dim r As Int = Rnd(0, currentPool.Size)
		choices.Add(currentPool.Get(r))
		currentPool.RemoveAt(r)
	Loop
    
	Return ShuffleList(choices)
End Sub

Private Sub ShuffleList(L As List) As List
	Dim res As List : res.Initialize
	Dim tempList As List : tempList.Initialize
	tempList.AddAll(L)
	
	Do While tempList.Size > 0
		Dim i As Int = Rnd(0, tempList.Size)
		res.Add(tempList.Get(i))
		tempList.RemoveAt(i)
	Loop
	Return res
End Sub

Private Sub Option_Click
	If IsProcessing Then Return ' Ignora cliques se já estiver processando 
	Dim chosen As B4XView = Sender
	Dim isCorrect As Boolean = (chosen.Tag = correctAnswer) 
	IsProcessing = True ' Ativa a trava
	' Reset and Apply Feedback
	For Each b As B4XView In optionsButtons
		b.SetColorAndBorder(mDefaultColor, 1dip, 0xFFE0E0E0, mCornerRadius)
		b.GetView(0).Textcolor=mTextColor 
	Next 
	
	' Success or Error Highlight
	If isCorrect Then
		chosen.SetColorAndBorder(mCorrectColor, 0, 0, mCornerRadius)
		chosen.GetView(0).Textcolor=mTextColor
	Else
		chosen.SetColorAndBorder(mWrongColor, 0, 0, mCornerRadius)
		chosen.GetView(0).Textcolor=mWrongTextColor
	End If
    
	If xui.SubExists(mCallBack, mEventName & "_OptionSelected", 2) Then
		CallSub3(mCallBack, mEventName & "_OptionSelected", chosen.Tag, isCorrect)
	End If
End Sub

' Adicione este método para liberar o clique novamente
Public Sub ReleaseLock
	IsProcessing = False
End Sub

''' <summary>
''' Resets all options to their default visual state and makes them visible again.
''' </summary>
Public Sub ResetAllOptions
	For Each b As B4XView In optionsButtons
		' Restaura a cor padrão e borda original
		b.SetColorAndBorder(mDefaultColor, 1dip, 0xFFE0E0E0, mCornerRadius)
		b.Visible = True
		
		' Restaura a cor do texto (Label é o primeiro View adicionado no painel)
		Dim lbl As B4XView = b.GetView(0)
		lbl.TextColor = mTextColor
	Next
	
	' Libera a trava de processamento
	IsProcessing = False
End Sub