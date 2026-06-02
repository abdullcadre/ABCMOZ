B4A=true
Group=Default Group
ModulesStructureVersion=1
Type=Class
Version=13.4
@EndOfDesignText@
' autor: @Abdullcadre (https://www.b4x.com/android/forum/members/abdull-cadre.115614/)
' Date: 12/04/2026
' Version: 2.7.0
' Description: AC_ImageColorProcessor with Province mapping and Designer-set default image.

#DesignerProperty: Key: HtmlFile, DisplayName: HTML Template, FieldType: String, DefaultValue: mz.html
#DesignerProperty: Key: ImageFile, DisplayName: Default Image (PNG), FieldType: String, DefaultValue: mz02.png
#DesignerProperty: Key: WebViewBgColor, DisplayName: WebView BG Color, FieldType: Color, DefaultValue: 0xFFF1F5F9
#DesignerProperty: Key: HighlightColor, DisplayName: Highlight Color, FieldType: Color, DefaultValue: 0xFFFF0000
#DesignerProperty: Key: OthersColor, DisplayName: Background Parts Color, FieldType: Color, DefaultValue: 0xFFD3D3D3

#Event: ProcessCompleted (Success As Boolean)
#Event: Error (Message As String)

Sub Class_Globals
	Private mEventName As String
	Private mCallBack As Object
	Public mBase As B4XView
	Private xui As XUI
	Public Tag As Object
    
	Private webViewInstance As WebView
	Private wve As WebViewExtras
	Private mHtmlFile As String
	Private mImageFile As String
    
	' Designer Properties
	Private mHighlightColor As Int
	Private mOthersColor As Int
    
	' Internal Data
	Private provinceColors As Map
End Sub

Public Sub Initialize (Callback As Object, EventName As String)
	mEventName = EventName
	mCallBack = Callback
	InitializeProvinceMap
End Sub

Private Sub InitializeProvinceMap
	provinceColors.Initialize
	' Normalized names to lowercase for safer matching
	provinceColors.Put("cabo delgado", 0xFF0B1F3A)
	provinceColors.Put("nampula", 0xFF1A1A2E)
	provinceColors.Put("niassa", 0xFF2C003E)
	provinceColors.Put("zambezia", 0xFF3A0CA3)
	provinceColors.Put("sofala", 0xFF240046)
	provinceColors.Put("manica", 0xFF001219)
	provinceColors.Put("gaza", 0xFF14213D)
	provinceColors.Put("tete", 0xFF2D1E2F)
	provinceColors.Put("inhambane", 0xFF3E1F47)
	provinceColors.Put("maputo", 0xFF1B4332)
End Sub

Public Sub DesignerCreateView (Base As Object, Lbl As Label, Props As Map)
	mBase = Base
	Tag = mBase.Tag
	mBase.Tag = Me 
	mHtmlFile = Props.GetDefault("HtmlFile", "mz.html")
	mImageFile = Props.GetDefault("ImageFile", "mz02.png")
	mHighlightColor = xui.PaintOrColorToColor(Props.Get("HighlightColor"))
	mOthersColor = xui.PaintOrColorToColor(Props.Get("OthersColor"))
    
	webViewInstance.as(WebView).Initialize("wv")
	webViewInstance.Visible=False
	
	mBase.AddView(webViewInstance, 0, 0, mBase.Width, mBase.Height)
    
'	wve.addWebChromeClient(webViewInstance, "WVE")
	mBase.Color = xui.PaintOrColorToColor(Props.Get("WebViewBgColor"))
    
	If File.Exists(File.DirAssets, mHtmlFile) Then
		Dim fils As String=File.ReadString(File.DirAssets, mHtmlFile)
		webViewInstance.as(WebView).LoadHtml(fils)
	End If
'	mBase.SetColorAndBorder(Colors.Yellow,5dip,Colors.Red,155dip)
'	webViewInstance.as(B4XView).SetColorAndBorder(Colors.Yellow,5dip,Colors.Red,155dip)
	wve.Initialize(webViewInstance)
End Sub

Private Sub Base_Resize (Width As Double, Height As Double)
	webViewInstance.SetLayoutAnimated(0, 0, 0, Width, Height)
End Sub

' --- Public API ---

' Overloaded method to isolate by Province Name
Public Sub IsolateProvince(ProvinceName As String)
	Dim name As String = ProvinceName.ToLowerCase.Trim
	If provinceColors.ContainsKey(name) Then
		Dim colorKey As Int = provinceColors.Get(name)
		' Auto-load the bitmap defined in Designer
		Dim bmp As B4XBitmap = xui.LoadBitmap(File.DirAssets, mImageFile)
		IsolateColor(bmp, colorKey)
	Else
		RaiseEvent("Error", Array("Província não encontrada: " & ProvinceName))
	End If
End Sub



Private Sub wv_PageFinished (Url As String)
'	Log("OK_PAGE")
	webViewInstance.Visible=True
End Sub
' Core logic (protected black borders)
Public Sub IsolateColor(SourceBitmap As B4XBitmap, KeyColor As Int)
	Try
		Dim bc As BitmapCreator
		bc.Initialize(SourceBitmap.Width, SourceBitmap.Height)
		bc.CopyPixelsFromBitmap(SourceBitmap)
        
		For y = 0 To bc.mHeight - 1
			For x = 0 To bc.mWidth - 1
				Dim currentPixel As Int = bc.GetColor(x, y)
                
				' Alpha Check
				Dim a As Int = Bit.And(0xFF, Bit.UnsignedShiftRight(currentPixel, 24))
				If a = 0 Then Continue
                
				' Border Protection (Ignore Pure Black)
				If (Bit.And(currentPixel, 0x00FFFFFF) = 0) Then Continue
                
				' Swap Logic
				If currentPixel = KeyColor Then
					bc.SetColor(x, y, mHighlightColor)
				Else
					bc.SetColor(x, y, mOthersColor)
				End If
			Next
		Next
        
		UpdateUI(BitmapToBase64(bc.Bitmap))
		RaiseEvent("ProcessCompleted", Array(mHtmlFile))
	Catch
		RaiseEvent("Error", Array(LastException.Message))
	End Try
End Sub

' --- Internal Helpers ---

Private Sub RaiseEvent(EventName As String, Args() As Object)
	If xui.SubExists(mCallBack, mEventName & "_" & EventName, Args.Length) Then
		CallSubDelayed2(mCallBack, mEventName & "_" & EventName, Args(0))
	End If
End Sub

Private Sub UpdateUI(Base64Data As String)
	Dim Script As String = $"AC_Bridge.renderRaw('${Base64Data}', 'png');"$
	wve.executeJavascript(Script)
End Sub

Private Sub BitmapToBase64(Bmp As B4XBitmap) As String
	Dim Out As OutputStream
	Out.InitializeToBytesArray(0)
	Bmp.WriteToStream(Out, 100, "PNG")
	Dim su As StringUtils
	Return "data:image/png;base64," & su.EncodeBase64(Out.ToBytesArray)
End Sub