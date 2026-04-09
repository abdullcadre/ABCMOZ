B4A=true
Group=Default Group
ModulesStructureVersion=1
Type=Class
Version=9.85
@EndOfDesignText@
#Region Shared Files
#CustomBuildAction: folders ready, %WINDIR%\System32\Robocopy.exe,"..\..\Shared Files" "..\Files"
'Ctrl + click to sync files: ide://run?file=%WINDIR%\System32\Robocopy.exe&args=..\..\Shared+Files&args=..\Files&FilesSync=True
#End Region

'Ctrl + click to export as zip: ide://run?File=%B4X%\Zipper.jar&Args=%PROJECT_NAME%.zip

Sub Class_Globals
	Private Root As B4XView
	Private xui As XUI
	' Page Instances
	Private HomeContainer As AC_Home
	Private LetterGrid As AC_LetterGrid
'	Private TraceChallenge_c As TraceChallenge
'	Private SpellingChallenge_C As SpellingChallenge
	Private vitoryscreen As ShowVictoryScreen 
'	Private ChoiceChallenge_C As ChoiceChallenge
	Private GameEngine_c As GameEngine
	Private Panel2 As Panel
End Sub

Public Sub Initialize
	' Standard B4XPages Manager configuration
	B4XPages.GetManager.LogEvents = True
	B4XPages.GetManager.TransitionAnimationDuration = 0
End Sub

' This event will be called once, before the page becomes visible.
Private Sub B4XPage_Created (Root1 As B4XView)
	Root = Root1
	Root.LoadLayout("MainPage") 
	InitializeNavigationPages 
	Utils.PlayFeedback(Me,"splash.mp3")  
End Sub


 

Private Sub InitializeNavigationPages
	' Initialize Page Objects
	HomeContainer.Initialize
	GameEngine_c.Initialize
	LetterGrid.Initialize
'	TraceChallenge_c.Initialize
	vitoryscreen.Initialize
'	SpellingChallenge_C.Initialize
'	ChoiceChallenge_C.Initialize
	' Register Pages to Manager
	B4XPages.AddPageAndCreate("GameEngine", GameEngine_c)
	B4XPages.AddPage("home", HomeContainer)
	B4XPages.AddPageAndCreate("grelhaLetras", LetterGrid)
'	B4XPages.AddPage("PlayLetters", TraceChallenge_c)
'	B4XPages.AddPageAndCreate("SpellingChallenge", SpellingChallenge_C)
	B4XPages.AddPage("vitoryscreen", vitoryscreen)
'	B4XPages.AddPageAndCreate("ChoiceChallenge", ChoiceChallenge_C)
End Sub

' Event triggered when the splash sound finishes
Private Sub MP_Complete
	B4XPages.ShowPageAndRemovePreviousPages("home")
'	svg1.LoadSVGAsset("mz.svg") 
End Sub

Private Sub B4XPage_Appear
	ApplySystemUITheme
End Sub

Private Sub ApplySystemUITheme
	Utils.SetStatusNavBarColor(0xff2281FC, 0xff012E1E)
	Utils.SetSystemBarsMode("dark")
	Utils.SetSystemBarsMode("navdark")
End Sub 