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
	Private vitoryscreen As ShowVictoryScreen 
	Private GameEngine_c As GameEngine
	Private Panel2 As B4XView
'	Private ImageView1cert As ImageView
'	Private ImageView1mapa As ImageView
'	Private WebView1 As WebView
'	Private ImageView1test As ImageView
'	Dim svgc As svgweb
	' Inicializa a ponte
	Private AC_ImageProcessor1 As AC_ImageProcessor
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
'	AC_ImageProcessor1.IsolateProvince("niassa")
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
	
'	svgc.Initialize(WebView1)
	
	
	
	
	
'	B4XPages.AddPageAndCreate("ChoiceChallenge", ChoiceChallenge_C)
'Dim beff As BitmapCreatorEffects
'beff.Initialize
'	Dim bmpOriginal As Bitmap
'	bmpOriginal.Initialize(File.DirAssets, "moz.png")
'	ImageView1test.Bitmap=Utils.ReplaceColor(Bitmap1,0xffC3931F,Colors.Magenta,10)
'	Extracted Colors
'	25.3%
'#C3931F
'	Brown
'	16.1%
'#188855
'	Green
'	15.2%
'#0999D8
'	Blue
'	12.3%
'#AB256A
'	Violet
'	11.4%
'#7C7F37
'	Green
'	9.1%
'#057482
'	Blue
'	5.5%
'#661C54
'	Violet
'	2.7%
'#A1B7B4
'	Grey
'	2.4%
	'#710427
'	Red
	' autor: @Abdullcadre (https://www.b4x.com/android/forum/members/abdull-cadre.115614/)
	' Date: 12/04/2026
	' Version: 1.0.2
	' Description: Array of hexadecimal colors mapped to Mozambique provinces with English pronunciation.

 
End Sub
 

' Event triggered when the splash sound finishes
Private Sub MP_Complete
	B4XPages.ShowPageAndRemovePreviousPages("home") 
End Sub 

Private Sub B4XPage_Appear
	ApplySystemUITheme
'	LoadMap
End Sub

Private Sub ApplySystemUITheme
	Utils.SetStatusNavBarColor(0xff2281FC, 0xff012E1E)
	Utils.SetSystemBarsMode("dark")
	Utils.SetSystemBarsMode("navdark")
End Sub 

 