B4A=true
Group=Default Group
ModulesStructureVersion=1
Type=Class
Version=13.4
@EndOfDesignText@
' ==========================================================
' autor: @Abdullcadre (https://www.b4x.com/android/forum/members/abdull-cadre.115614/)
' Date: 28/03/2026
' Version: 1.0.0
' Description: Game logic for letter drawing. Handles recognition, 
'              scoring, and progression to the next letter.
' ==========================================================

Sub Class_Globals
	Private Root As B4XView 'ignore
	Private xui As XUI 'ignore
    
	' UI Components
	Public Letra As String = ""
	Private ASDraw1 As ASDraw
	Private lblInstructions As Label
	Private lblScore As B4XView
    
	' Logic & Assets
	Private TextRecognizer As mTextRecognizer
	Private ParticleEffect As rain
	Private GameSound As MediaPlayer
	Private CurrentScore As Int = 0
End Sub

Public Sub Initialize As Object
	Return Me
End Sub

Private Sub B4XPage_Created (Root1 As B4XView)
	Root = Root1
    
	' Initialize Engine & Effects
	TextRecognizer.Initialize
	ParticleEffect.Initialize(Root)
	ParticleEffect.DurationMs = 4000
    
	GameSound.Initialize2("GameSound")
End Sub

' ==========================================================
' Game Lifecycle
' ==========================================================

Public Sub OpenGame
	Root.RemoveAllViews
	Root.LoadLayout("draw")
	UpdateDrawingCanvas
End Sub

Private Sub ShowVictoryScreen
	Root.RemoveAllViews
	Root.LoadLayout("parabens")
	ParticleEffect.Celebrate(ParticleEffect.MODE_RAIN)
End Sub

Private Sub B4XPage_Appear
	ApplyTheme
	UpdateDrawingCanvas
End Sub

Private Sub ApplyTheme
	Utils.SetStatusNavBarColor(0xff4AB5FD, 0xff237843)
	Utils.SetSystemBarsMode("light")
	Utils.SetSystemBarsMode("lightnav")
End Sub

Private Sub UpdateDrawingCanvas
	If ASDraw1.IsInitialized Then
		ASDraw1.Clear
		ASDraw1.StrokeWidth = 8dip
		ASDraw1.setText(Letra.ToUpperCase & " " & Letra.ToLowerCase)
        
		' Dynamic instruction text
		ParticleEffect.ColorizeText(lblInstructions, _
            "Siga os pontinhos e aprenda a escrever a letra " & Letra) 
	End If
End Sub

' ==========================================================
' Logic & Progression
' ==========================================================

Private Sub PlayFeedback(SoundFile As String)
	If GameSound.IsPlaying Then GameSound.Stop
	GameSound.Load(File.DirAssets, SoundFile)
	GameSound.Play
End Sub

Private Sub HandleSuccess
	PlayFeedback("win.wav")
	ParticleEffect.Celebrate(ParticleEffect.MODE_EXPLOSION)
	ParticleEffect.Celebrate2("+1", lblScore)
    
	CurrentScore = CurrentScore + 1
	lblScore.TextSize = 0
	lblScore.SetTextSizeAnimated(3000, 15)
	lblScore.Text = CurrentScore
    
	Dim NextLetter As String = GetNextLetter(Letra)
    
	If NextLetter = "FINISHED" Then
		ShowVictoryScreen
	Else
		' Unlock next letter in DB and update current game
		Letra = NextLetter
		Dim GridPage As AC_LetterGrid = B4XPages.GetPage("grelhaLetras")
		GridPage.UnlockLetter(Letra)
		UpdateDrawingCanvas
	End If
End Sub

Public Sub GetNextLetter(Current As String) As String
	If Current = "" Then Return "A"
    
	Dim FirstChar As Int = Asc(Current.SubString2(0, 1).ToUpperCase)
    
	If FirstChar >= 90 Then ' 90 is 'Z'
		Return "FINISHED"
	Else
		Return Chr(FirstChar + 1)
	End If
End Sub

' ==========================================================
' Event Handlers
' ==========================================================

Private Sub bottommenu_Click
	Dim View As B4XView = Sender
	Dim Action As String = View.Tag
    
	Select Action
		Case "pronto"
			ASDraw1.l.Visible = True
			Dim Accuracy As Double = TextRecognizer.Compare(ASDraw1.l, ASDraw1.ImageComplete)
            
			If Accuracy > 0.5 Then
				HandleSuccess
			Else
				PlayFeedback("loser.wav")
				ParticleEffect.Celebrate(ParticleEffect.MODE_DEFEAT)
			End If
            
		Case "clear"
			PlayFeedback("click.wav")
			ASDraw1.Clear
	End Select
End Sub

Private Sub ImageView1back_Click
	PlayFeedback("click.wav")
	B4XPages.ClosePage(Me)
End Sub

' Generic click handler
Private Sub ImageView2_Click
	PlayFeedback("click.wav")
End Sub