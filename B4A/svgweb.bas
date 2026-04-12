B4A=true
Group=Default Group
ModulesStructureVersion=1
Type=Class
Version=13.4
@EndOfDesignText@
' autor: @Abdullcadre (https://www.b4x.com/android/forum/members/abdull-cadre.115614/)
' Date: 12/04/2026
' Version: 2.0.0
' Description: AC_ImageProcessor manages pixel-level color swapping for PNGs and updates the WebView UI.

Sub Class_Globals
	Private xui As XUI
	Private wvExtras As WebViewExtras
	Private targetWebView As WebView
End Sub

' Initializer tailored for Designer-added WebViews
Public Sub Initialize (WVE As WebViewExtras, WV As WebView)
	wvExtras = WVE
	targetWebView = WV
End Sub

' Main method to replace a specific color in a PNG and display it
' Parameters:
' - SourceBitmap: The original PNG bitmap
' - TargetColor: The color you want to find (e.g., xui.Color_Red)
' - ReplacementColor: The new color to apply (e.g., xui.Color_Green)
Public Sub SwapColorAndDisplay(SourceBitmap As B4XBitmap, TargetColor As Int, ReplacementColor As Int)
	Try
		' 1. Initialize BitmapCreator for pixel manipulation
		Dim bc As BitmapCreator
		bc.Initialize(SourceBitmap.Width, SourceBitmap.Height)
		bc.CopyPixelsFromBitmap(SourceBitmap)
        
		' 2. Pixel Loop: Direct replacement in the buffer
		For y = 0 To bc.mHeight - 1
			For x = 0 To bc.mWidth - 1
				If bc.GetColor(x, y) = TargetColor Then
					bc.SetColor(x, y, ReplacementColor)
				End If
			Next
		Next
        
		' 3. Convert to Base64 and send to JavaScript bridge
		UpdateUI(BitmapToBase64(bc.Bitmap))
	Catch
		Log("AC_ImageProcessor -> Error during color swap: " & LastException)
	End Try
End Sub

'' Internal bridge executor
Private Sub UpdateUI(Base64Data As String)
'	' Calls the renderRaw method in your mz.html
'	Dim Script As String = $"AC_Bridge.renderRaw('${Base64Data}', 'png');"$
'	wvExtras.executeJavascript(targetWebView, Script)
End Sub

' Helper: Standard PNG to Base64 conversion
Private Sub BitmapToBase64(Bmp As B4XBitmap) As String
	Dim Out As OutputStream
	Out.InitializeToBytesArray(0)
	Bmp.WriteToStream(Out, 100, "PNG")
    
	Dim su As StringUtils
	Return "data:image/png;base64," & su.EncodeBase64(Out.ToBytesArray)
End Sub