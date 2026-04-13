B4J=true
Group=Default Group
ModulesStructureVersion=1
Type=StaticCode
Version=10
@EndOfDesignText@
' Static utility code module
Sub Process_Globals
	Dim xui As XUI 
	Dim target1 As Object
End Sub


'======================================================
' Sets StatusBar and NavigationBar colors on Android
' Works only on Android (B4A)
'======================================================
Sub SetStatusNavBarColor(statusbarcolor As Int, navcolor As Int)
#If B4A
	Dim p As Phone
	If p.SdkVersion > 20 Then
		Dim jo As JavaObject
		jo.InitializeContext
		Dim window As JavaObject = jo.RunMethodJO("getWindow", Null)
		window.RunMethod("addFlags", Array(0x80000000))
		window.RunMethod("clearFlags", Array(0x04000000))
		window.RunMethod("setStatusBarColor", Array(statusbarcolor))
		window.RunMethod("setNavigationBarColor", Array(navcolor))
	End If
#End If
End Sub
 


'======================================================
' Sets system bar mode
' mode options: "light", "dark", "navdark"
' Works only on Android
'======================================================
Sub SetSystemBarsMode(mode As String)
#If B4A
	Dim jo As JavaObject
	jo.InitializeContext

	Dim window As JavaObject = jo.RunMethodJO("getWindow", Null)
	Dim decor As JavaObject = window.RunMethodJO("getDecorView", Null)

	Select mode.ToLowerCase
        
		Case "light"
			' Light mode, dark icons in the status bar
			Dim flags As Int = decor.RunMethod("getSystemUiVisibility", Null)
			flags = Bit.Or(flags, 0x00002000)
			decor.RunMethod("setSystemUiVisibility", Array(flags))

		Case "dark"
			' Dark mode, light icons in the status bar
			decor.RunMethod("setSystemUiVisibility", Array(0))

		Case "navdark"
			' Dark icons for the navigation bar
			Dim flags As Int
			flags = Bit.Or(flags, 0x00000010)
			decor.RunMethod("setSystemUiVisibility", Array(flags))
			
		Case "lightnav"
			' Light icons for the navigation bar (default behavior for dark backgrounds)
			Dim flags As Int
			' Para ícones claros, garantimos que a flag 0x10 (Light Nav Bar) NÃO esteja presente
			' Se estiver a usar outras flags (como fullscreen), mantenha-as, mas remova a 0x10
			flags = 0
			decor.RunMethod("setSystemUiVisibility", Array(flags))

	End Select
#End If
End Sub


'======================================================
' Generates menu items with title, icon, layout and image
'======================================================


'======================================================
' Sets corner radius individually for each corner
' Works in B4A, B4I and B4J using platform-specific methods
'======================================================
Public Sub SetPanelCornerRadius(View As B4XView, CornerRadius As Float, TopLeft As Boolean, TopRight As Boolean, BottomLeft As Boolean, BottomRight As Boolean)

#If B4I
	' iOS supports masked corners directly
    View.SetColorAndBorder(View.Color, 0, 0, CornerRadius)
    Dim CornerSum As Int = IIf(TopLeft,1,0) + IIf(TopRight,2,0) + IIf(BottomLeft,4,0) + IIf(BottomRight,8,0)
    View.As(NativeObject).GetField("layer").SetField("maskedCorners", CornerSum)

#Else If B4A
	' Android uses GradientDrawable corner radii array
	Dim cdw As ColorDrawable
	cdw.Initialize(View.Color, 0)
	View.As(View).Background = cdw

	Dim jo As JavaObject = View.As(View).Background
	If View.As(View).Background Is ColorDrawable Or View.As(View).Background Is GradientDrawable Then
		jo.RunMethod("setCornerRadii", Array As Object( _
            Array As Float( _
                IIf(TopLeft,CornerRadius,0), IIf(TopLeft,CornerRadius,0), _
                IIf(TopRight,CornerRadius,0), IIf(TopRight,CornerRadius,0), _
                IIf(BottomRight,CornerRadius,0), IIf(BottomRight,CornerRadius,0), _
                IIf(BottomLeft,CornerRadius,0), IIf(BottomLeft,CornerRadius,0) _
            ) _
        ))
	End If

#Else If B4J
	' Desktop JavaFX allows background radius via CSS
    Dim Corners As String = ""
    Corners = Corners & IIf(TopLeft, CornerRadius, 0) & " "
    Corners = Corners & IIf(TopRight, CornerRadius, 0) & " "
    Corners = Corners & IIf(BottomLeft, CornerRadius, 0) & " "
    Corners = Corners & IIf(BottomRight, CornerRadius, 0)
    CSSUtils.SetStyleProperty(View, "-fx-background-radius", Corners)
#End If

End Sub
 
Public Sub PageExists(PageID As String) As Boolean
	Dim Result As Boolean = True 
	Try
		B4XPages.GetPage(PageID)
	Catch
		Result = False
	End Try 
	Return Result
End Sub

'======================================================
' Rounds view corners (B4A / B4J)
'======================================================
Public Sub SetRectangleClip(pnl As B4XView, CornersRadius As Double)
	pnl.SetColorAndBorder(0, 0, 0, CornersRadius)
#If B4A
	' Android clip outline
	pnl.As(JavaObject).RunMethod("setClipToOutline", Array(CornersRadius > 0))
#End If

End Sub


'======================================================
' Converts #RRGGBB hex string to Int color with full alpha
'======================================================
Public Sub HexToColor(HexColor As String) As Int
	Dim res As Int
	If HexColor.StartsWith("#") Then
		res = Bit.ParseInt(HexColor.Replace("#", ""), 16)
		res = Bit.Or(res, 0xFF000000)
	Else
		res = 0
	End If
	Return res
End Sub
  
'  
'Sub fntSuperKids(size As Int) As B4XFont
'	Return xui.CreateFont(Typeface.LoadFromAssets("SuperKinds-q2yor.ttf"), size)
'End Sub
'  
  
' autor: @Abdullcadre (https://www.b4x.com/android/forum/members/abdull-cadre.115614/)
' Date: 08/04/2026
' Version: 1.0.0
' Description: Generates a unique list of characters based on a target word, 
' filling the remaining slots with random unique letters and adding control tags.

Sub GenerateLetterSalad(TargetWord As String) As List
	Dim salad As List
	salad.Initialize
    
	Dim upperTarget As String = TargetWord.ToUpperCase
	Dim alphabet As String = "ABCDEFGHIJKLMNOPQRSTUVWXYZ"
    
	' 1. Add unique letters from the target word
	For i = 0 To upperTarget.Length - 1
		Dim char1 As String = upperTarget.CharAt(i)
		If salad.IndexOf(char1) = -1 Then
			salad.Add(char1)
		End If
	Next
    
	' 2. Fill with unique random letters until size is 15
	Do While salad.Size < 15
		Dim randomLetter As String = alphabet.CharAt(Rnd(0, alphabet.Length))
		If salad.IndexOf(randomLetter) = -1 Then
			salad.Add(randomLetter)
		End If
	Loop
    
	' 3. Shuffle the 15 unique letters
	Dim shuffled As List
	shuffled.Initialize
	Do While salad.Size > 0
		Dim index As Int = Rnd(0, salad.Size)
		shuffled.Add(salad.Get(index))
		salad.RemoveAt(index)
	Loop
    
	' 4. Append control tags at the end
	shuffled.Add("Canc")
	shuffled.Add("ShiftLock")
    
	Return shuffled
End Sub
 
 'autor: @Abdullcadre (https://www.b4x.com/android/forum/members/abdull-cadre.115614/)
'Description: Removes accents and special characters from a string for file naming.
 Sub NormalizeFileName(Text As String) As String
	Dim res As String = Text.ToLowerCase
    
	' Mapeamento de caracteres comuns em Português
	Dim replacements As Map = CreateMap( _
        "á": "a", "à": "a", "â": "a", "ã": "a", _
        "é": "e", "ê": "e", _
        "í": "i", _
        "ó": "o", "ô": "o", "õ": "o", _
        "ú": "u", "ü": "u", _
        "ç": "c")
    
	For Each key As String In replacements.Keys
		res = res.Replace(key, replacements.Get(key))
	Next
    
	' Remove espaços ou caracteres que não sejam letras/números (opcional)
	res = Regex.Replace("[^a-z0-9]", res, "")
    
	Return res
End Sub
 
' autor: @Abdullcadre (https://www.b4x.com/android/forum/members/abdull-cadre.115614/)
' Date: 13/04/2026
' Version: 1.1.0
' Description: Refactored Sub to handle audio feedback based on KVS settings and file types.

Sub PlayFeedback(Target As Object, SoundFile As String)
	' Note: MediaPlayer should ideally be initialized globally to prevent memory leaks
	Dim mp As MediaPlayer
	mp.Initialize2("MP")
	
	' Retrieve settings once to improve performance and readability
	Dim volumeSetting As Float = Starter.kvs.GetDefault("volume", 100) / 100
	Dim fxEnabled As Boolean = Starter.kvs.GetDefault("fx", True)
	Dim musicEnabled As Boolean = Starter.kvs.GetDefault("music", True)
	
	Dim isWav As Boolean = SoundFile.ToLowerCase.EndsWith(".wav")
	Dim isMp3 As Boolean = SoundFile.ToLowerCase.EndsWith(".mp3")

	' Logic for Sound Effects (.wav)
	If isWav And fxEnabled Then
		mp.Load(File.DirAssets, SoundFile)
		mp.SetVolume(volumeSetting, volumeSetting)
		mp.Play
	End If
	
	' Logic for Music (.mp3)
	If isMp3 Then
		mp.Load(File.DirAssets, SoundFile)
		' If music is disabled, play at zero volume (matching original logic intent)
		If musicEnabled Then
			mp.SetVolume(volumeSetting, volumeSetting)
		Else
			mp.SetVolume(0, 0)
		End If
		mp.Play
	End If
End Sub
 
Private Sub MP_Complete 
	If SubExists(target1, "MP_Complete") Then
		CallSub(target1, "MP_Complete")
	End If
End Sub

 

''' <summary>
''' Applies a native hardware-accelerated blur effect to a view.
''' Supports Android 12+ (API 31).
''' </summary>
Public Sub ApplyNativeGlass(TargetView As B4XView, BlurRadius As Float)
	Dim jo As JavaObject = TargetView
	Dim sdkInt As Int = GetDeviceApiLevel
    
	' Standard glass styling
	Dim backgroundColor As Int = 0x33FFFFFF ' 20% White
	Dim borderColor As Int = 0x80FFFFFF     ' 50% White border
	Dim borderWidth As Int = DipToCurrent(1)
	Dim cornerRadius As Int = DipToCurrent(15)

	If sdkInt >= 31 Then
		Try
			Dim renderEffectClass As JavaObject
			renderEffectClass.InitializeStatic("android.graphics.RenderEffect")
            
			' Create a blur effect (X and Y radius)
			Dim blurEffect As JavaObject = renderEffectClass.RunMethod("createBlurEffect", _
                Array(BlurRadius, BlurRadius, "CLAMP"))
            
			' Apply the effect directly to the view
			jo.RunMethod("setRenderEffect", Array(blurEffect))
            
			' Set colors and borders
			TargetView.SetColorAndBorder(backgroundColor, borderWidth, borderColor, cornerRadius)
		Catch
			Log("Error applying Native RenderEffect: " & LastException.Message)
		End Try
	Else
		' Fallback for older devices: higher opacity to simulate the look
		TargetView.SetColorAndBorder(0xAAFFFFFF, borderWidth, borderColor, cornerRadius)
		Log("RenderEffect not supported on API < 31.")
	End If
End Sub

Private Sub GetDeviceApiLevel As Int
	Dim jo As JavaObject
	Return jo.InitializeStatic("android.os.Build$VERSION").GetField("SDK_INT")
End Sub


Public Sub GerarCertificado(category As String) As Bitmap
	Dim Fundo As Bitmap
	Fundo.Initialize(File.DirAssets, "certf.png")
	Dim textsize As Int = 30
	Dim data As String= DateTime.Date(DateTime.Now)
	' largura fixa
	Dim largura As Int = 1600
    
	' altura dinâmica proporcional ao fundo
	Dim altura As Int = (Fundo.Height / Fundo.Width) * largura
    
	' Criar bitmap final
	Dim bmp As Bitmap
	bmp.InitializeMutable(largura, altura)
    
	Dim cvs As Canvas
	cvs.Initialize2(bmp)
    
	' Fundo ajustado
	Dim r As Rect
	r.Initialize(0, 0, largura, altura)
	cvs.DrawBitmap(Fundo, Null, r)
    
	' Moldura
	Dim moldura As Rect
	moldura.Initialize(40, 40, largura - 40, altura - 40)
	cvs.DrawRect(moldura, Colors.RGB(255, 152, 0), False, 20)
    
	' Fonte
	Dim MyFont As Typeface
	MyFont = Typeface.LoadFromAssets("Fredoka.ttf")
    
	' Título
	cvs.DrawText("CERTIFICADO", largura / 2, altura * 0.20, MyFont, textsize + 10,0xff537F9E, "CENTER")
    
	' Fonte
	Dim Livvic As Typeface
	Livvic = Typeface.LoadFromAssets("Livvic-SemiBold.ttf")
'	cvs.DrawText("Este certificado é atribuído a:", largura / 2, altura * 0.27, Livvic, textsize - 10, 0xff2B356E, "CENTER")
    
	If Starter.kvs.Get("name")="menino" Then
		cvs.DrawText("Este certificado é atribuído ao:", largura / 2, altura * 0.27, Livvic, textsize - 10, 0xff2B356E, "CENTER")
    Else
		cvs.DrawText("Este certificado é atribuído a:", largura / 2, altura * 0.27, Livvic, textsize - 10, 0xff2B356E, "CENTER")
	End If
	' Subtítulo
	
	' Nome
	cvs.DrawText(Starter.kvs.Get("name"), largura / 2, altura * 0.38, Livvic, textsize + 10, 0xff537F9E, "CENTER")
'	Dim texto As String = "aprendeu e reconhece todas as letras do alfabeto de A a Z"
	' Curso
	
	Dim texto As String =GetTextoCategoria(category)
'	cvs.DrawText("Por completar com sucesso : " & Curso, largura / 2, altura * 0.50, Livvic, textsize - 10, Colors.DarkGray, "CENTER")
	cvs.DrawText(texto, largura / 2, altura * 0.50, Livvic, textsize - 10, Colors.DarkGray, "CENTER")

'    
'	' Assinatura
'	cvs.DrawText("_________", largura / 2, altura * 0.60, Typeface.DEFAULT, 40, Colors.Black, "CENTER")
'	cvs.DrawText("Assinatura", largura / 2, altura * 0.68,Livvic, textsize - 10, Colors.Black, "CENTER")
	
	' Assinatura esquerda
	cvs.DrawText("Abdul Cadre", largura * 0.32, altura * 0.78, Livvic, textsize - 15, 0xff537F9E, "CENTER")
	cvs.DrawText("Supervisor", largura * 0.32, altura * 0.82, Livvic, textsize - 15, Colors.DarkGray, "CENTER")
    
	' Assinatura direita
	cvs.DrawText("Julya", largura * 0.68, altura * 0.78, Livvic, textsize - 15, 0xff537F9E, "CENTER")
	cvs.DrawText("Professora", largura * 0.68, altura * 0.82, Livvic, textsize - 15, Colors.DarkGray, "CENTER")
	' Data
	cvs.DrawText("Data: " & data, largura / 2, altura * 0.89, Livvic, textsize - 15, Colors.Gray, "CENTER")
    
	Return bmp
End Sub


' Função para gerar texto baseado na categoria
Private Sub GetTextoCategoria(category As String) As String
	Select category
		Case "ALPHABET"
			Return "Por aprender todas as letras do alfabeto de A a Z"
		Case "NUMBERS"
			Return "Por aprender e reconhecer os números de 1-20"
		Case "FRUITS"
			Return "Por aprender a identificar diferentes frutas"
		Case "SHAPES"
			Return "Por aprender as formas geométricas"
		Case "ANIMALS"
			Return "pPr aprender a reconhecer os animais"
		Case "NATIONAL_CULTURE"
			Return "Por aprender sobre a cultura de Moçambique"
		Case "PROVINCE"
			Return "Por aprender as todas províncias de Moçambique"
		Case Else
			Return "Por completar a actividade com sucesso"
	End Select
End Sub


Sub AdjustImageView(Imv As ImageView,bmp As Bitmap)
'	Private bmp As Bitmap = LoadBitmap(Dir, FileName)
 
	Dim Delta, Height, Width As Int
	If bmp.Width / bmp.Height > Imv.Width / Imv.Height Then
		Height = bmp.Height / bmp.Width * Imv.Width
		Delta = (Imv.Height - Height) / 2
		Imv.Height = Height
		Imv.Top = Imv.Top + Delta
	Else
		Width = bmp.Width / bmp.Height * Imv.Height
		Delta = (Imv.Width - Width) / 2
		Imv.Width = Width
		Imv.Left = Imv.Left + Delta
	End If
	Imv.Gravity = Gravity.FILL
	Imv.Bitmap = bmp
End Sub

Sub OpenBrowser(URL As String)
	Dim pm As PackageManager
	Dim i As Intent
	i.Initialize(i.ACTION_VIEW, URL)
	i.SetType("text/html")
	i.AddCategory("android.intent.category.BROWSABLE")
	Dim activities As List = pm.QueryIntentActivities(i)
	For Each cn As String In activities
		i.SetComponent(cn)
		If cn == "com.android.browser/.BrowserActivity" Then
			Exit
		End If
	Next
	StartActivity(i)
End Sub

Sub HighlightProvince(bmp As Bitmap, cores() As Int, corDestaque As Int, tolerancia As Int, indiceDestaque As Int) As Bitmap
	Dim b As BitmapCreator
	b.Initialize(bmp.Width, bmp.Height)
	b.CopyPixelsFromBitmap(bmp)
    
	Dim clr As ARGBColor
	Dim alvo As ARGBColor
	Dim nova As ARGBColor
    
	Dim branco As Int = xui.Color_White
    
	For y = 0 To b.mHeight - 1
		For x = 0 To b.mWidth - 1
            
			b.GetARGB(x, y, clr)
            
			For i = 0 To cores.Length - 1
                
				b.ColorToARGB(cores(i), alvo)
                
				If Abs(clr.r - alvo.r) <= tolerancia And _
                   Abs(clr.g - alvo.g) <= tolerancia And _
                   Abs(clr.b - alvo.b) <= tolerancia Then
                    
					If i = indiceDestaque Then
						b.ColorToARGB(corDestaque, nova)
					Else
						b.ColorToARGB(branco, nova)
					End If
                    
					nova.a = clr.a
					b.SetARGB(x, y, nova)
                    
					Exit ' importante para performance
				End If
                
			Next
            
		Next
	Next
    
	Return b.Bitmap
End Sub


Sub PiscarView(v As B4XView) 
	Dim originalColor As Int = v.Color 
	For i = 0 To 3  
		v.SetColorAndBorder(v.Color, 3dip, Colors.Red, 5dip)
		Sleep(150) 
		v.SetColorAndBorder(originalColor, 0, Colors.Transparent, 5dip)
		Sleep(150) 
	Next
    
End Sub