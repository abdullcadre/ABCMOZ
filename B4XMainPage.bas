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
	Private PlayLettersController As AC_PlayLetters
	Private animals_c As animals
	Private vitoryscreen As ShowVictoryScreen
	' Media
	Private BackgroundPlayer As MediaPlayer
'	Private svg1 As svg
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
	InitializeMedia
	InitializeNavigationPages 
	BackgroundPlayer.Play
	
'	svg1.LoadSVGAsset("mz.svg")
End Sub


'No seu Activity ou B4XMainPage
Sub Button1_Click

End Sub

'Sub HighlightProvince
'	svg1.StartBlink("Inhambane")
'End Sub

Private Sub InitializeMedia
	BackgroundPlayer.Initialize2("BackgroundPlayer")
	BackgroundPlayer.Load(File.DirAssets, "splash.mp3")
End Sub

Private Sub InitializeNavigationPages
	' Initialize Page Objects
	HomeContainer.Initialize
	LetterGrid.Initialize
	PlayLettersController.Initialize 
	vitoryscreen.Initialize
	animals_c.Initialize
	' Register Pages to Manager
	B4XPages.AddPage("home", HomeContainer)
	B4XPages.AddPageAndCreate("grelhaLetras", LetterGrid)
	B4XPages.AddPage("PlayLetters", PlayLettersController)
	B4XPages.AddPage("animals", animals_c)
	B4XPages.AddPage("vitoryscreen", vitoryscreen)
End Sub

' Event triggered when the splash sound finishes
Private Sub BackgroundPlayer_Complete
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

 

' Evento disparado quando clicas em uma província
Sub svg1_Click (ProvinceId As String)
	Log("Província selecionada: " & ProvinceId) 
	' Para o blink anterior (se houver) e inicia no novo alvo
'	svg1.StopBlink
'	svg1.StartBlink(ProvinceId) 
'	' Exemplo: Mudar a borda (risca) da província clicada para Preto e mais grossa
'	svg1.SetProvinceStroke(ProvinceId, "#000000", "3px")
End Sub
 