B4A=true
Group=Default Group
ModulesStructureVersion=1
Type=Class
Version=13.4
@EndOfDesignText@
' ==========================================================
' autor: @Abdullcadre (https://www.b4x.com/android/forum/members/abdull-cadre.115614/)
' Date: 05/04/2026
' Version: 1.3.0
' Description: Game logic for drawing exercises. Supports both 
'              Alphabet and Numbers with separated scoring.
' ==========================================================

Sub Class_Globals
	Private Root As B4XView 'ignore
	Private xui As XUI 'ignore
	
	' UI Components
	Public CurrentItem As String = ""
	Public GameMode As String = "ALPHABET" ' "ALPHABET" or "NUMBERS"
	
	Private ASDraw1 As ASDraw
	Private lblInstructions As Label
	Private lblScore As B4XView
	
	' Logic & Assets
	Private TextRecognizer As mTextRecognizer
	Private ParticleEffect As rain
	Private GameSound As MediaPlayer
End Sub

Public Sub Initialize As Object
	Return Me
End Sub

Private Sub B4XPage_Created (Root1 As B4XView)
	Root = Root1
	TextRecognizer.Initialize
	ParticleEffect.Initialize(Root)
	ParticleEffect.DurationMs = 4000
	GameSound.Initialize2("GameSound")
End Sub

 Sub B4XPage_Appear
 	
End Sub


' ==========================================================
' Game Lifecycle
' ==========================================================

Public Sub OpenGame
	Root.RemoveAllViews
	Root.LoadLayout("draw")
	UpdatePointsDisplay(False)
	UpdateDrawingCanvas
End Sub

Private Sub UpdatePointsDisplay (ShowEffect As Boolean) 
	lblScore.Text = Starter.GetTotalPoints(GameMode) 
	If ShowEffect Then
		If lblScore.IsInitialized Then ParticleEffect.Celebrate2("+1", lblScore)
	End If
End Sub

Private Sub UpdateDrawingCanvas
	If ASDraw1.IsInitialized Then
		ASDraw1.Clear
		ASDraw1.StrokeWidth = 8dip
		
		' Configura o texto de fundo baseado no modo
		If GameMode = "ALPHABET" Then
			ASDraw1.setText(CurrentItem.ToUpperCase & " " & CurrentItem.ToLowerCase)
			lblInstructions.Text = "Siga os pontinhos e aprenda a escrever a letra " & CurrentItem
		Else
			ASDraw1.setText(CurrentItem)
			lblInstructions.Text = "Siga os pontinhos e aprenda a escrever o número " & CurrentItem
		End If
	End If
End Sub

' ==========================================================
' Logic & Progression
' ==========================================================

Private Sub HandleSuccess
	PlayFeedback("win.wav")
	ParticleEffect.Celebrate(ParticleEffect.MODE_EXPLOSION)
	
	' 1. Desbloqueia no Banco de Dados via GridPage
	Dim GridPage As AC_LetterGrid = B4XPages.GetPage("grelhaLetras")
	
	' 2. Define o próximo item antes de desbloquear para evitar redundância
	Dim NextItem As String = GetNextInSequence(CurrentItem)
	
	If NextItem <> "FINISHED" Then
		' Desbloqueia o próximo e atualiza os pontos
		GridPage.UnlockItem(NextItem)
		CurrentItem = NextItem
		UpdatePointsDisplay(True)
		UpdateDrawingCanvas
	Else
'		ShowVictoryScreen
		B4XPages.ShowPageAndRemovePreviousPages("vitoryscreen")
	End If
End Sub

' Lógica genérica para progressão
Private Sub GetNextInSequence(Current As String) As String
	If GameMode = "ALPHABET" Then
		Dim code As Int = Asc(Current.ToUpperCase)
		If code >= 90 Then Return "FINISHED" ' Z
		Return Chr(code + 1)
	Else
		' Modo Números
		Dim val As Int = Current
		If val >= 20 Then Return "FINISHED"
		Return (val + 1)
	End If
End Sub

'Private Sub ShowVictoryScreen
'	Root.RemoveAllViews
'	Root.LoadLayout("parabens")
'	ParticleEffect.Celebrate(ParticleEffect.MODE_RAIN)
'End Sub

' ==========================================================
' Event Handlers
' ==========================================================

Private Sub bottommenu_Click
	Dim View As B4XView = Sender
	Dim Action As String = View.Tag
	
	Select Action
		Case "pronto"
			' Validação simples de precisão
			If TextRecognizer.Compare(ASDraw1.l, ASDraw1.ImageComplete) > 0.5 Then
				HandleSuccess
			Else
				PlayFeedback("loser.wav")
				ParticleEffect.Celebrate(ParticleEffect.MODE_DEFEAT)
			End If
		Case "clear"
			ASDraw1.Clear
	End Select
End Sub

Private Sub PlayFeedback(SoundFile As String)
'	If GameSound.IsPlaying Then GameSound.Stop
	GameSound.Load(File.DirAssets, SoundFile)
	GameSound.Play
End Sub

Private Sub ImageView1back_Click
	B4XPages.ClosePage(Me)
End Sub