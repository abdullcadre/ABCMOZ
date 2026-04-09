B4A=true
Group=Default Group
ModulesStructureVersion=1
Type=Class
Version=13.4
@EndOfDesignText@
' ************************************************************
' autor: @Abdullcadre (https://www.b4x.com/android/forum/members/abdull-cadre.115614/)
' Date: 28/03/2026
' Version: 1.3.0
' Description: Multi-purpose Particle & Animation Engine for Kids Apps.
'              Includes Rain, Explosion, Defeat and Score Flying effects.
' ************************************************************

Sub Class_Globals
	Private xui As XUI
	Private mParent As B4XView
	Private cvs As B4XCanvas
	Private pnlEffect As B4XView
	Private tmrAnim As Timer
	Private Particles As List
	
	' Settings
	Public DurationMs As Int = 3000
	Private StartTime As Long
	Private fntSuperKids As B4XFont
	
	' Pseudo-Enum (Constants)
	Public Const MODE_RAIN As Int = 0
	Public Const MODE_EXPLOSION As Int = 1
	Public Const MODE_DEFEAT As Int = 2
	
	Type AC_Particle (X As Float, Y As Float, VX As Float, VY As Float, Color As Int, Size As Float)
	
	' Paleta de cores escuras e vibrantes (Deep Colors)
	Private DarkKidColors() As Int = Array As Int(0xFFC62828, 0xFF2E7D32, 0xFF1565C0, 0xFFF57F17, 0xFF6A1B9A, 0xFFAD1457, 0xFF00838F)
	
End Sub

Public Sub Initialize (Parent As B4XView)
	mParent = Parent
	Particles.Initialize
	' Carrega a fonte personalizada (deve estar na aba Files do projeto)
	fntSuperKids = xui.CreateFont(Typeface.LoadFromAssets("SuperKinds-q2yor.ttf"), 30dip)
End Sub

''' <summary>
''' Efeito 1: Partículas (Chuva, Explosão ou Derrota).
''' </summary>
Public Sub Celebrate(Mode As Int)
	StopEffect
	pnlEffect = xui.CreatePanel("")
	mParent.AddView(pnlEffect, 0, 0, mParent.Width, mParent.Height)
	cvs.Initialize(pnlEffect)
	
	CreateParticles(Mode)
	
	StartTime = DateTime.Now
	tmrAnim.Initialize("tmrAnim", 16)
	tmrAnim.Enabled = True
End Sub

''' <summary>
''' Efeito 2: Texto de pontuação voando do centro para uma View de destino.
''' </summary>
Public Sub Celebrate2(Text As String, TargetView As B4XView)
	Dim pnlScore As B4XView = xui.CreatePanel("")
	mParent.AddView(pnlScore, 0, 0, mParent.Width, mParent.Height)
	TargetView.TextSize = 0
	Dim lbl As Label
	lbl.Initialize("")
	Dim xlbl As B4XView = lbl
	pnlScore.AddView(xlbl, mParent.Width / 2 - 100dip, mParent.Height / 2 - 50dip, 200dip, 100dip)
	
	' Aplica o estilo visual
'	ColorizeText(xlbl, Text)
	xlbl.Text=Text
	xlbl.TextColor=Colors.Yellow
	xlbl.Font = fntSuperKids
	xlbl.SetTextAlignment("CENTER", "CENTER")
	xlbl.TextSize = 60 ' Começa bem grande
	
	' 1. Pequeno "pulo" inicial
	xlbl.SetLayoutAnimated(300, xlbl.Left, xlbl.Top - 20dip, xlbl.Width, xlbl.Height)
	Sleep(350)
	' 2. Voa e diminui até o TargetView
	Dim tX As Int = TargetView.Left + (TargetView.Width / 2) - 25dip
	Dim tY As Int = TargetView.Top + (TargetView.Height / 2) - 25dip
	
	xlbl.SetLayoutAnimated(1000, tX, tY, 50dip, 50dip)
	TargetView.SetTextSizeAnimated(1000,15)
	' Redução gradual da fonte durante o voo
	For i = 1 To 10
		xlbl.TextSize = 60 - (i * 4)
'		TargetView.TextSize = 15 + i
		Sleep(80)
	Next 
	Sleep(200)
'	TargetView.SetLayoutAnimated(200, origLeft, origTop, origWidth, origHeight)
'	TargetView.TextSize = 15
	pnlScore.RemoveViewFromParent
End Sub

''' <summary>
''' Colore qualquer B4XView (Label/Button) com as cores da paleta interna.
''' </summary>
Public Sub ColorizeText(lbl As B4XView, content As String)
	Dim cs As CSBuilder
	cs.Initialize
	For i = 0 To content.Length - 1
		Dim char1 As String = content.CharAt(i)
		Dim randomColor As Int = DarkKidColors(Rnd(0, DarkKidColors.Length))
		cs.Color(randomColor).Bold.Append(char1)
	Next
	lbl.Text = cs.PopAll
End Sub

' --- LÓGICA INTERNA DE PARTÍCULAS ---

Private Sub CreateParticles(Mode As Int)
	Particles.Clear
	Dim SuccessColors() As Int = Array As Int(0xFFFF4444, 0xFF44FF44, 0xFF4444FF, 0xFFFFD700, 0xFF00FFFF)
	
	Dim Count As Int = 70
	If Mode = MODE_DEFEAT Then Count = 35
	
	For i = 0 To Count
		Dim p As AC_Particle
		p.Initialize
		p.Size = 3dip + Rnd(0, 5dip)
		
		Select Mode
			Case MODE_RAIN
				p.Color = SuccessColors(Rnd(0, SuccessColors.Length))
				p.X = Rnd(0, mParent.Width)
				p.Y = Rnd(-150dip, 0)
				p.VX = Rnd(-2, 3)
				p.VY = Rnd(4, 10)
			Case MODE_EXPLOSION
				p.Color = SuccessColors(Rnd(0, SuccessColors.Length))
				p.X = mParent.Width / 2
				p.Y = mParent.Height / 2
				Dim Angle As Float = Rnd(0, 360) * (3.14159 / 180)
				Dim Speed As Float = Rnd(5, 15)
				p.VX = Cos(Angle) * Speed
				p.VY = Sin(Angle) * Speed
			Case MODE_DEFEAT
				p.Color = DarkKidColors(Rnd(0, DarkKidColors.Length))
				p.X = Rnd(0, mParent.Width)
				p.Y = Rnd(-50dip, 50dip)
				p.VX = 0
				p.VY = Rnd(3, 6)
		End Select
		Particles.Add(p)
	Next
End Sub

Private Sub tmrAnim_Tick
	Dim Elapsed As Long = DateTime.Now - StartTime
	If Elapsed > DurationMs Then
		StopEffect
		Return
	End If
	
	cvs.ClearRect(cvs.TargetRect)
	Dim Alpha As Int = 255 * (1 - (Elapsed / DurationMs))
	
	For Each p As AC_Particle In Particles
		p.X = p.X + p.VX
		p.Y = p.Y + p.VY
		p.VY = p.VY + 0.3 ' Gravidade
		
		Dim BaseColor As Int = Bit.And(p.Color, 0x00FFFFFF)
		Dim FinalColor As Int = Bit.Or(BaseColor, Bit.ShiftLeft(Alpha, 24))
		cvs.DrawCircle(p.X, p.Y, p.Size, FinalColor, True, 0)
	Next
	cvs.Invalidate
End Sub

Public Sub StopEffect
	If tmrAnim.IsInitialized Then tmrAnim.Enabled = False
	If pnlEffect.IsInitialized Then
		If pnlEffect.Parent.IsInitialized Then pnlEffect.RemoveViewFromParent
	End If
End Sub