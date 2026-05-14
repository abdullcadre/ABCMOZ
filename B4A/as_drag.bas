B4A=true
Group=Default Group
ModulesStructureVersion=1
Type=Class
Version=13.4
@EndOfDesignText@
' autor: @Abdullcadre (https://www.b4x.com/android/forum/members/abdull-cadre.115614/)
' Date: 03/05/2026
' Version: 1.0.0
' Description: Custom View for B4X that manages drag-and-drop logic for game panels.

#DesignerProperty: Key: TargetColor, DisplayName: Target Hover Color, FieldType: Color, DefaultValue: 0xFF2ECC71, Description: Color when item is over target
#DesignerProperty: Key: AnimationDuration, DisplayName: Anim Duration, FieldType: Int, DefaultValue: 250

Sub Class_Globals
	Private mEventName As String 'ignore
	Private mCallBack As Object 'ignore
	Public mBase As B4XView
	Private xui As XUI 'ignore
	Public Tag As Object
	
	' Custom View Properties
	Private mTargetColor As Int
	Private mAnimDuration As Int
	
	' Drag State
	Private mIsDragging As Boolean
	Private mStartX, mStartY As Float
	Private mOriginalX, mOriginalY As Float
	Private mTargetPanel As B4XView
End Sub

Public Sub Initialize (Callback As Object, EventName As String)
	mEventName = EventName
	mCallBack = Callback
End Sub

' Base type must be Object
Public Sub DesignerCreateView (Base As Object, Lbl As Label, Props As Map)
	mBase = Base
	Tag = mBase.Tag
	mBase.Tag = Me
	
	mTargetColor = xui.PaintOrColorToColor(Props.Get("TargetColor"))
	mAnimDuration = Props.GetDefault("AnimationDuration", 250)
	
	' Initial state: the view itself is the draggable element
	' Note: In B4X, you need to call SetTargetPanel from the Main/Page code
End Sub

Private Sub Base_Resize (Width As Double, Height As Double)
	' Handle internal layout resizing if needed
End Sub

' Links this draggable view to a destination panel
Public Sub SetTargetPanel(Target As B4XView)
	mTargetPanel = Target
End Sub

' Internal Touch Event Handler
' In the Designer, set the Event Name of the CustomView to "Panel"
Private Sub Panel_Touch (Action As Int, X As Float, Y As Float)
	Select Action
		Case mBase.TOUCH_ACTION_DOWN
			mIsDragging = True
			mStartX = X
			mStartY = Y
			mOriginalX = mBase.Left
			mOriginalY = mBase.Top
			mBase.BringToFront
			RaiseEvent("DragStarted", Null)
			
		Case mBase.TOUCH_ACTION_MOVE
			If mIsDragging Then
				mBase.Left = mBase.Left + (X - mStartX)
				mBase.Top = mBase.Top + (Y - mStartY)
				CheckHover
			End If
			
		Case mBase.TOUCH_ACTION_UP
			mIsDragging = False
			FinalizeDrop
	End Select
End Sub

Private Sub CheckHover
	If mTargetPanel.IsInitialized Then
		If IsInsideTarget Then
			' Optional: Visual feedback during hover
		End If
	End If
End Sub

Private Sub FinalizeDrop
	If mTargetPanel.IsInitialized And IsInsideTarget Then
		' Snap to Target
		mBase.SetLayoutAnimated(mAnimDuration, mTargetPanel.Left, mTargetPanel.Top, mBase.Width, mBase.Height)
		RaiseEvent("DroppedOnTarget", True)
	Else
		' Return Home
		mBase.SetLayoutAnimated(mAnimDuration, mOriginalX, mOriginalY, mBase.Width, mBase.Height)
		RaiseEvent("DroppedOnTarget", False)
	End If
End Sub

Private Sub IsInsideTarget As Boolean
	Dim centerX As Float = mBase.Left + (mBase.Width / 2)
	Dim centerY As Float = mBase.Top + (mBase.Height / 2)
	
	Return centerX > mTargetPanel.Left And centerX < (mTargetPanel.Left + mTargetPanel.Width) And _
		   centerY > mTargetPanel.Top And centerY < (mTargetPanel.Top + mTargetPanel.Height)
End Sub

Private Sub RaiseEvent(EventName As String, Value As Object)
	If xui.SubExists(mCallBack, mEventName & "_" & EventName, 1) Then
		CallSub2(mCallBack, mEventName & "_" & EventName, Value)
	End If
End Sub