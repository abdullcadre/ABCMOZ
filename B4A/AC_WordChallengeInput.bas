B4A=true
Group=Default Group
ModulesStructureVersion=1
Type=Class
Version=13.4
@EndOfDesignText@
' ************************************************************
' autor: @Abdullcadre (https://www.b4x.com/android/forum/members/abdull-cadre.115614/)
' Date: 08/04/2026
' Version: 1.2.0
' Description: Ultra-automated Multiple Choice View. 
'              Contains internal theme databases and intelligent distractor logic.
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
    
	' Internal Data (Contextual)
	Private InternalPool As List
	Private optionsButtons As List
	Private correctAnswer As String
	Private currentSelected As B4XView
End Sub

Public Sub Initialize (Callback As Object, EventName As String)
	mEventName = EventName
	mCallBack = Callback
	optionsButtons.Initialize
    
	' Initialize the internal database of symbols and similar concepts
	InternalPool = Array As String("BANDEIRA", "EMBLEMA", "HINO NACIONAL", "MAPA", "BRASÃO", "SELO", _
                                 "ESCUDO", "ESTRELA", "FAIXA", "HINO", "SIMBOLO", "ESTADO")
End Sub

Public Sub DesignerCreateView (Base As Object, Lbl As Label, Props As Map)
	mBase = Base
	mSelectedColor = xui.PaintOrColorToColor(Props.Get("SelectedColor"))
	mDefaultColor = xui.PaintOrColorToColor(Props.Get("DefaultColor"))
	mTextColor = xui.PaintOrColorToColor(Props.Get("TextColor"))
	Log(Props.Get("CornerRadius"))
	mCornerRadius = 5dip
End Sub

''' <summary>
''' Sets the challenge using only the correct word. 
''' The class automatically picks similar options from its internal database.
''' </summary>
Public Sub SetChallenge(CorrectWord As String)
	correctAnswer = CorrectWord.ToUpperCase
	currentSelected = Null
	mBase.RemoveAllViews
	optionsButtons.Clear
    
	' 1. Logic: Prepare options using internal pool
	Dim FinalOptions As List = PrepareSmartOptions(correctAnswer)
    
	' 2. UI: Build layout
	Dim spacing As Float = 6dip
	Dim btnHeight As Float = (mBase.Height / 4) - spacing
    
	For i = 0 To FinalOptions.Size - 1
		Dim btn As Button
		btn.Initialize("Option")
		Dim xbtn As B4XView = btn
        
		xbtn.Text = FinalOptions.Get(i)
		xbtn.Tag = FinalOptions.Get(i)
		xbtn.TextColor = mTextColor
		xbtn.Font = xui.CreateDefaultBoldFont(18)
		xbtn.SetColorAndBorder(mDefaultColor, 2dip, 0xFF000000, mCornerRadius)
        
		mBase.AddView(xbtn, 5dip, i * (btnHeight + spacing), mBase.Width - 10dip, btnHeight)
		optionsButtons.Add(xbtn)
	Next
End Sub

Private Sub PrepareSmartOptions(Correct As String) As List
	Dim choices As List
	choices.Initialize
	choices.Add(Correct)
    
	' Create a working list from the internal pool, excluding the correct answer
	Dim tempList As List
	tempList.Initialize
	For Each item As String In InternalPool
		If item <> Correct Then tempList.Add(item)
	Next
    
	' Fallback: If the pool is too small, add some random letter combinations
	If tempList.Size < 3 Then
		tempList.AddAll(Array As String("OPÇÃO A", "OPÇÃO B", "OPÇÃO C"))
	End If
    
	' Select 3 unique distractors
	Do While choices.Size < 4
		Dim r As Int = Rnd(0, tempList.Size)
		Dim pick As String = tempList.Get(r)
		choices.Add(pick)
		tempList.RemoveAt(r)
	Loop
    
	' Shuffle for random positioning
	Dim shuffled As List
	shuffled.Initialize
	Do While choices.Size > 0
		Dim i As Int = Rnd(0, choices.Size)
		shuffled.Add(choices.Get(i))
		choices.RemoveAt(i)
	Loop
    
	Return shuffled
End Sub

Private Sub Option_Click
	Dim chosen As B4XView = Sender
    
	For Each b As B4XView In optionsButtons
		b.SetColorAndBorder(mDefaultColor, 2dip, 0xFF000000, mCornerRadius)
	Next
    
	chosen.SetColorAndBorder(mSelectedColor, 4dip, 0xFF000000, mCornerRadius)
	currentSelected = chosen
    
	Dim isCorrect As Boolean = (chosen.Tag = correctAnswer)
    
	If xui.SubExists(mCallBack, mEventName & "_OptionSelected", 2) Then
		CallSub3(mCallBack, mEventName & "_OptionSelected", chosen.Tag, isCorrect)
	End If
End Sub