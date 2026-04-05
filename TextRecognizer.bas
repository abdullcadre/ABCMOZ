B4i=true
Group=Default Group
ModulesStructureVersion=1
Type=Class
Version=8.51
@EndOfDesignText@
' ************************************************************
' autor: @Abdullcadre (https://www.b4x.com/android/forum/members/abdull-cadre.115614/)
' Date: 28/03/2026
' Version: 1.6.0
' Description: Universal trace validator. Compares a reference view (Label/Image) 
'              against a user's drawing by analyzing pixel alpha intersection.
' ************************************************************

Sub Class_Globals
	Private xui As XUI
End Sub

Public Sub Initialize
End Sub

''' <summary>
''' Compara a View de guia (Label/Image) com o desenho feito pela criança.
''' Retorna um valor entre 0.0 e 1.0.
''' </summary>
Public Sub Compare(TargetView As B4XView, bmpUser As B4XBitmap) As Double
	
	' 1. Captura o estado atual das Views
	Dim bmpGuide As B4XBitmap = TargetView.Snapshot
'	Dim bmpUser As B4XBitmap = DrawingView.Snapshot
	
	' 2. Normaliza o tamanho do desenho para coincidir com a guia (Comparação 1:1)
	Dim ScaleBmpUser As B4XBitmap = bmpUser.Resize(bmpGuide.Width, bmpGuide.Height, True)
	
	Return CalculateAccuracy(bmpGuide, ScaleBmpUser)
End Sub

''' <summary>
''' Lógica central de processamento de pixels usando BitmapCreator.
''' </summary>
Private Sub CalculateAccuracy(GuideBmp As B4XBitmap, UserBmp As B4XBitmap) As Double
	' Inicializa os objetos de manipulação de pixels (Requer biblioteca BitmapCreator)
	Dim bcGuide As BitmapCreator
	Dim bcUser As BitmapCreator
	
	bcGuide.Initialize(GuideBmp.Width, GuideBmp.Height)
	bcUser.Initialize(UserBmp.Width, UserBmp.Height)
	
	bcGuide.CopyPixelsFromBitmap(GuideBmp)
	bcUser.CopyPixelsFromBitmap(UserBmp)
	
	Dim totalGuidePixels As Long = 0
	Dim matchedPixels As Long = 0
	
	' Estruturas ARGB para evitar erros de Type Mismatch no Java
	Dim argbGuide As ARGBColor
	Dim argbUser As ARGBColor
	
	' Loop geográfico (X, Y)
	' Step 2 aumenta a performance em 75% mantendo a precisão necessária para o traçado
	For y = 0 To bcGuide.mHeight - 1 Step 2
		For x = 0 To bcGuide.mWidth - 1 Step 2
			
			' Preenche a estrutura argbGuide por referência
			bcGuide.GetARGB(x, y, argbGuide)
			
			' Se o pixel na GUIA for opaco (faz parte da letra/desenho)
			' Alpha > 10 detecta até traços suaves ou antialiasing
			If argbGuide.a > 10 Then
				totalGuidePixels = totalGuidePixels + 1
				
				' Verifica o pixel correspondente no desenho do usuário
				bcUser.GetARGB(x, y, argbUser)
				
				' Se o usuário também pintou neste ponto
				If argbUser.a > 10 Then
					matchedPixels = matchedPixels + 1
				End If
			End If
		Next
	Next
	
	' Validação de segurança para evitar divisão por zero
	If totalGuidePixels = 0 Then Return 0
	
	' Retorna a taxa de cobertura (ex: 0.85 = 85%)
	Return (matchedPixels / totalGuidePixels)
End Sub