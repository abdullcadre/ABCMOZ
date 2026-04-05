B4A=true
Group=Default Group
ModulesStructureVersion=1
Type=Class
Version=13.4
@EndOfDesignText@
'autor: @Abdullcadre (https://www.b4x.com/android/forum/members/abdull-cadre.115614/)
'Date: 26/03/2026
'Version: 1.2.0
'Description: A complete educational game view. It creates a target word (input slots) 
'and a shuffled grid of letters. Letters move from the grid to the target slots.

#DesignerProperty: Key: FontSize, DisplayName: Font Size, FieldType: Int, DefaultValue: 25
#DesignerProperty: Key: CornerRadius, DisplayName: Corner Radius, FieldType: Int, DefaultValue: 8

Sub Class_Globals
	Private mEventName As String 'ignore
	Private mCallBack As Object 'ignore
	Public mBase As B4XView
	Private xui As XUI
	Public Tag As Object
	
	' Panels
	Private pnlTargetArea As B4XView ' The "Input" (Vertical or Horizontal slots)
	Private pnlGridArea As B4XView   ' The "Source" (Shuffle letters)
	
	' Settings
	Private mFontSize As Int
	Private mCornerRadius As Int
	Private clrYellow As Int = 0xFFFFEB3B
	Private clrWhite As Int = 0xFFFFFFFF
	
	' Data
	Private mTargetWord As String
	Private currentInputIndex As Int = 0
	Private targetLabels As List
	Private sourceLabels As List
End Sub

Public Sub Initialize (Callback As Object, EventName As String)
	mEventName = EventName
	mCallBack = Callback
	targetLabels.Initialize
	sourceLabels.Initialize
End Sub

Public Sub DesignerCreateView (Base As Object, Lbl As Label, Props As Map)
	mBase = Base
	Tag = mBase.Tag
	mBase.Tag = Me
	
	mFontSize = Props.Get("FontSize")
	mCornerRadius = Props.Get("CornerRadius")
	
	' View Background is Yellow
	mBase.Color = clrYellow
	
	' Create Target Area (Top)
	pnlTargetArea = xui.CreatePanel("")
	mBase.AddView(pnlTargetArea, 0, 0, mBase.Width, mBase.Height * 0.4)
	
	' Create Grid Area (Bottom)
	pnlGridArea = xui.CreatePanel("")
	mBase.AddView(pnlGridArea, 0, mBase.Height * 0.4, mBase.Width, mBase.Height * 0.6)
End Sub

Private Sub Base_Resize (Width As Double, Height As Double)
	pnlTargetArea.SetLayoutAnimated(0, 0, 10dip, Width, Height * 0.4 - 10dip)
	pnlGridArea.SetLayoutAnimated(0, 0, Height * 0.4, Width, Height * 0.6)
End Sub

' Starts a new game with a word (e.g., "ELEFANTE")
Public Sub CreateGame(Word As String)
	mTargetWord = Word.ToUpperCase
	currentInputIndex = 0
	
	RenderTargetSlots
	RenderSourceGrid
End Sub

' 1. Render the Empty Slots (Input)
Private Sub RenderTargetSlots
	pnlTargetArea.RemoveAllViews
	targetLabels.Clear
	
	Dim count As Int = mTargetWord.Length
	Dim spacing As Float = 5dip
	' Calculating width to fit horizontally (or adjust for vertical if preferred)
	Dim slotSize As Float = Min(50dip, (pnlTargetArea.Width - (spacing * (count + 1))) / count)
	
	Dim startX As Float = (pnlTargetArea.Width - (count * slotSize + (count - 1) * spacing)) / 2
	
	For i = 0 To count - 1
		Dim lbl As Label
		lbl.Initialize("")
		Dim xlbl As B4XView = lbl
		xlbl.Text = ""
		xlbl.SetColorAndBorder(clrWhite, 2dip, xui.Color_LightGray, mCornerRadius)
		xlbl.SetTextAlignment("CENTER", "CENTER")
		xlbl.TextSize = mFontSize
		xlbl.TextColor = xui.Color_Black
		
		pnlTargetArea.AddView(xlbl, startX + (i * (slotSize + spacing)), 20dip, slotSize, slotSize)
		targetLabels.Add(xlbl)
	Next
End Sub

' 2. Render the Letter Options (Source Grid)
Private Sub RenderSourceGrid
	pnlGridArea.RemoveAllViews
	sourceLabels.Clear
	
	' Shuffle letters for the game
	Dim letters As List
	letters.Initialize
	For i = 0 To mTargetWord.Length - 1
		letters.Add(mTargetWord.CharAt(i))
	Next
	' Optional: Sort or Shuffle here
	
	Dim cols As Int = 5
	Dim spacing As Float = 10dip
	Dim itemSize As Float = (pnlGridArea.Width - (spacing * (cols + 1))) / cols
	
	For i = 0 To letters.Size - 1
		Dim row As Int = i / cols
		Dim col As Int = i Mod cols
		
		Dim lbl As Label
		lbl.Initialize("LetterClick") ' Clickable
		Dim xlbl As B4XView = lbl
		xlbl.Text = letters.Get(i)
		xlbl.Tag = letters.Get(i)
		xlbl.SetColorAndBorder(clrWhite, 1dip, xui.Color_Gray, mCornerRadius)
		xlbl.TextColor = GetRandomBrightColor ' Colorful text on white background
		xlbl.TextSize = mFontSize
		xlbl.SetTextAlignment("CENTER", "CENTER")
		
		Dim left As Float = spacing + (col * (itemSize + spacing))
		Dim top As Float = spacing + (row * (itemSize + spacing))
		
		pnlGridArea.AddView(xlbl, left, top, itemSize, itemSize)
		sourceLabels.Add(xlbl)
	Next
End Sub

' Handle clicking a letter in the grid
Private Sub LetterClick_Click
	Dim clickedLabel As B4XView = Sender
	If clickedLabel.Visible = False Then Return
	
	Dim char1 As String = clickedLabel.Tag
	
	' 1. Check if it matches the next required letter in the word
	If char1 = mTargetWord.CharAt(currentInputIndex) Then
		' Correct!
		clickedLabel.SetVisibleAnimated(200, False)
		
		' Update the "Input" slot
		Dim targetLbl As B4XView = targetLabels.Get(currentInputIndex)
		targetLbl.Text = char1
		targetLbl.TextColor = clickedLabel.TextColor ' Keep the color
		
		currentInputIndex = currentInputIndex + 1
		
'		' Check if finished
		If currentInputIndex = mTargetWord.Length Then
'			
			If SubExists(mCallBack, mEventName & "_Completed") Then
			CallSubDelayed(mCallBack, mEventName & "_Completed")
		End If
'			
		End If
	Else
		' Wrong letter - shake effect or similar
		clickedLabel.SetLayoutAnimated(50, clickedLabel.Left + 5dip, clickedLabel.Top, clickedLabel.Width, clickedLabel.Height)
		Sleep(50)
		clickedLabel.SetLayoutAnimated(50, clickedLabel.Left - 5dip, clickedLabel.Top, clickedLabel.Width, clickedLabel.Height)
	End If
End Sub

Private Sub GetRandomBrightColor As Int
	Dim c() As Int = Array As Int(0xFFE74C3C, 0xFF2ECC71, 0xFF3498DB, 0xFFF1C40F, 0xFF9B59B6, 0xFFE67E22)
	Return c(Rnd(0, c.Length))
End Sub