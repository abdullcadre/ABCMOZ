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
	CategoryPools.Put("ANIMALS", LocalizeWordsArray(Array As String("LEÃO","BUFALO","ZEBRA", "ELEFANTE", "GIRAFA", "MACACO", "TIGRE", "COELHO", "GATO", "CÃO", "VACA", "PATO", "GALINHA", "PEIXE")))
	CategoryPools.Put("MATH", Array As String("1","2","3"))
	' 2. Frutas
	CategoryPools.Put("FRUITS", LocalizeWordsArray(Array As String("MALAMBE","MAFURA","MAÇÃ", "BANANA", "LARANJA", "UVA", "MANGA", "ANANÁS", "MELANCIA", "PERA", "LIMÃO", "MORANGO")))
	' 3. Formas Geométricas
	CategoryPools.Put("SHAPES", LocalizeWordsArray(Array As String("CÍRCULO", "QUADRADO", "TRIÂNGULO", "RETÂNGULO", "ESTRELA", "LOSANGO", "OVAL")))
	' 4. National Culture (Moçambique) - Unified Symbols, Instruments and Heritage
	CategoryPools.Put("NATIONAL_CULTURE", LocalizeWordsArray( Array As String("BANDEIRA", "EMBLEMA", _
    "CHIGOVIA", "CHIPENDANE", "CHIQUITSI", "TIMBILA", "MAPIKO", "CAPULANA", "ZAMBEZE", "MARRABENTA", "MATAPA", "MONUMENTO","BATUQUE")))
	
	' 5. Provinces, Rivers and Locations (Moçambique)
	CategoryPools.Put("PROVINCE", Array As String( _
    "MAPUTO", "GAZA", "INHAMBANE", "SOFALA", "MANICA", "TETE", _
    "ZAMBEZIA", "NAMPULA", "CABO DELGADO", "NIASSA", _
    "ZAMBEZE", "LIMPOPO", "SAVE", "LICUNGO", _
	    "XAI-XAI", "INHARRIME", "BEIRA", "NACALA", "PEMBA", "LICHINGA"))


	' Exemplo de aplicação ao ler os arrays vindos do banco de dados:
'	CategoryPools.Put("ANIMALS", LocalizeWordsArray(Array As String("LEÃO","BUFALO","ZEBRA")))
'	CategoryPools.Put("SHAPES", LocalizeWordsArray(Array As String("CÍRCULO", "QUADRADO", "TRIÂNGULO")))
'	Dim currentLang As String = Starter.kvs.Get("lang")
'	Log(currentLang)
'	' 1. Animais
'	CategoryPools.Put("ANIMALS", Localize("ANIMALS", Array As String("LEÃO","BUFALO","ZEBRA", "ELEFANTE", "GIRAFA", "MACACO", "TIGRE", "COELHO", "GATO", "CÃO", "VACA", "PATO", "GALINHA", "PEIXE"), currentLang))
'	CategoryPools.Put("MATH", Localize("MATH", Array As String("1","2","3"), currentLang))
'
'	' 2. Frutas
'	CategoryPools.Put("FRUITS", Localize("FRUITS", Array As String("MALAMBE","MAFURA","MAÇÃ", "BANANA", "LARANJA", "UVA", "MANGA", "ANANÁS", "MELANCIA", "PERA", "LIMÃO", "MORANGO"), currentLang))
'
'	' 3. Formas Geométricas
'	CategoryPools.Put("SHAPES", Localize("SHAPES", Array As String("CÍRCULO", "QUADRADO", "TRIÂNGULO", "RETÂNGULO", "ESTRELA", "LOSANGO", "OVAL"), currentLang))
'
'	' 4. National Culture (Moçambique)
'	CategoryPools.Put("NATIONAL_CULTURE", Localize("NATIONAL_CULTURE", Array As String("BANDEIRA", "EMBLEMA", "CHIGOVIA", "CHIPENDANE", "CHIQUITSI", "TIMBILA", "MAPIKO", "CAPULANA", "ZAMBEZE", "MARRABENTA", "MATAPA", "MONUMENTO","BATUQUE"), currentLang))
'
'	' 5. Provinces, Rivers and Locations (Moçambique)
'	CategoryPools.Put("PROVINCE", Localize("PROVINCE", Array As String("MAPUTO", "GAZA", "INHAMBANE", "SOFALA", "MANICA", "TETE", "ZAMBEZIA", "NAMPULA", "CABO DELGADO", "NIASSA", "ZAMBEZE", "LIMPOPO", "SAVE", "LICUNGO", "XAI-XAI", "INHARRIME", "BEIRA", "NACALA", "PEMBA", "LICHINGA"), currentLang))
End Sub


' autor: @Abdullcadre (https://www.b4x.com/android/forum/members/abdull-cadre.115614/)
' Date: 23/05/2026
' Version: 1.0.0
' Description: Loops through a word list fetched from the database and returns a brand new array with localized values via Starter.loc.Localize.
Public Sub LocalizeWordsArray(DatabaseWords() As String) As String()
	Dim localizedList As List
	localizedList.Initialize
	
	' Iterates through each word fetched from the database
	For Each word As String In DatabaseWords
		' So entram palavras com traducao na lingua actual; assim nunca aparece
		' uma opcao em portugues no meio de opcoes em frances/ingles/changana.
		If Starter.loc.HasKey(word) = False Then Continue
		localizedList.Add(Starter.loc.Localize(word).ToUpperCase)
	Next
	
	' Converts the local list back to a strict native String Array
	Dim localizedArray(localizedList.Size) As String
	For i = 0 To localizedList.Size - 1
		localizedArray(i) = localizedList.Get(i)
	Next
	
	Return localizedArray
End Sub


' autor: @Abdullcadre (https://www.b4x.com/android/forum/members/abdull-cadre.115614/)
' Date: 23/05/2026
' Version: 1.0.0
' Description: Sets and localizes a category pool based on the target language using standard conditional checks.
Public Sub Localize(CategoryKey As String, DefaultWords() As String, TargetLanguage As String) As String()
	Dim key As String = CategoryKey.ToUpperCase
	Dim language As String = TargetLanguage.ToUpperCase
	
	' English Localization Mapping
	If language = "EN" Then
		If key = "ANIMALS" Then
			Return Array As String("LION", "BUFFALO", "ZEBRA", "ELEPHANT", "GIRAFFE", "MONKEY", "TIGER", "RABBIT", "CAT", "DOG", "COW", "DUCK", "CHICKEN", "FISH")
		Else If key = "MATH" Then
			Return Array As String("1", "2", "3")
		Else If key = "FRUITS" Then
			Return Array As String("BAOBAB FRUIT", "MAFURA FRUIT", "APPLE", "BANANA", "ORANGE", "GRAPE", "MANGO", "PINEAPPLE", "WATERMELON", "PEAR", "LEMON", "STRAWBERRY")
		Else If key = "SHAPES" Then
			Return Array As String("CIRCLE", "SQUARE", "TRIANGLE", "RECTANGLE", "STAR", "DIAMOND", "OVAL")
		Else If key = "NATIONAL_CULTURE" Then
			' Authentic cultural elements retain their local nomenclature
			Return Array As String("FLAG", "EMBLEM", "CHIGOVIA", "CHIPENDANE", "CHIQUITSI", "TIMBILA", "MAPIKO", "CAPULANA", "ZAMBEZE", "MARRABENTA", "MATAPA", "MONUMENTO", "BATUQUE")
		Else If key = "PROVINCE" Then
			' Geographic locations retain their specific authentic names
			Return Array As String("MAPUTO", "GAZA", "INHAMBANE", "SOFALA", "MANICA", "TETE", "ZAMBEZIA", "NAMPULA", "CABO DELGADO", "NIASSA", "ZAMBEZE", "LIMPOPO", "SAVE", "LICUNGO", "XAI-XAI", "INHARRIME", "BEIRA", "NACALA", "PEMBA", "LICHINGA")
		End If
	End If
	
	' Default Fallback: Portuguese (PT) or unrecognized languages return the original array
	Return DefaultWords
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
		Dim topPos As Float = mVerticalPadding + (i * (btnHeight + itemSpacing))
		mBase.AddView(p, leftMargin, topPos, viewWidth, btnHeight)
		optionsButtons.Add(p)
	Next
End Sub

Private Sub PrepareSmartOptions(Cat As String, Correct As String) As List
	Dim choices As List : choices.Initialize
	choices.Add(Correct)
	
	Dim currentPool As List : currentPool.Initialize
	' 1. Todos os itens da categoria na BD, traduzidos para a lingua actual
	For Each item As String In Starter.GetCategoryItems(Cat)
		Dim w As String = Starter.loc.Localize(item).ToUpperCase
		If w <> "" And currentPool.IndexOf(w) = -1 Then currentPool.Add(w)
	Next
	' 2. Distractores extra (ja filtrados por lingua em LocalizeWordsArray)
	If CategoryPools.ContainsKey(Cat) Then
		Dim items() As String = CategoryPools.Get(Cat)
		For Each w As String In items
			If w <> "" And currentPool.IndexOf(w) = -1 Then currentPool.Add(w)
		Next
	End If
	
	' Remove a resposta certa (e qualquer repeticao dela) do conjunto de distractores
	Do While currentPool.IndexOf(Correct) > -1
		currentPool.RemoveAt(currentPool.IndexOf(Correct))
	Loop
    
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