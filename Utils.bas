B4J=true
Group=Default Group
ModulesStructureVersion=1
Type=StaticCode
Version=10
@EndOfDesignText@
' Static utility code module
Sub Process_Globals
	Dim xui As XUI 
'	Dim ITEMS_PER_ROW As Int=3
	Private bc As BitmapCreator
	Private const MAX_SIZE As Int = 8
	Private const RANGE_START As Int = 1
	Private const RANGE_END As Int = 10 ' Rnd end is exclusive (1..9, para o 9 nao ser a unica opcao "diferente")
	Private mpMusic As MediaPlayer ' um unico leitor para .mp3 (evita fugas de memoria)
	Private mpMusicLoaded As Boolean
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
			' Dark icons for the navigation bar (mantem as restantes flags)
			Dim flags As Int = decor.RunMethod("getSystemUiVisibility", Null)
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
' Cores + icones das barras do sistema numa unica chamada.
' DarkStatusIcons/DarkNavIcons = icones escuros (para fundos claros).
'======================================================
Public Sub ApplySystemBars(StatusColor As Int, NavColor As Int, DarkStatusIcons As Boolean, DarkNavIcons As Boolean)
	SetStatusNavBarColor(StatusColor, NavColor)
#If B4A
	Dim p As Phone
	If p.SdkVersion < 23 Then Return
	Dim jo As JavaObject
	jo.InitializeContext
	Dim decor As JavaObject = jo.RunMethodJO("getWindow", Null).RunMethodJO("getDecorView", Null)
	Dim flags As Int = decor.RunMethod("getSystemUiVisibility", Null)
	flags = Bit.And(flags, Bit.Not(Bit.Or(0x00002000, 0x00000010)))
	If DarkStatusIcons Then flags = Bit.Or(flags, 0x00002000)
	If DarkNavIcons And p.SdkVersion >= 26 Then flags = Bit.Or(flags, 0x00000010)
	decor.RunMethod("setSystemUiVisibility", Array(flags))
#End If
End Sub

' Escolhe automaticamente icones claros ou escuros conforme a cor de fundo de cada barra.
Public Sub ApplySystemBarsAuto(StatusColor As Int, NavColor As Int)
	ApplySystemBars(StatusColor, NavColor, IsLightColor(StatusColor), IsLightColor(NavColor))
End Sub

' True se a cor for clara (luminancia percebida acima de ~60%).
Public Sub IsLightColor(Color As Int) As Boolean
	Dim r As Int = Bit.And(Bit.ShiftRight(Color, 16), 0xFF)
	Dim g As Int = Bit.And(Bit.ShiftRight(Color, 8), 0xFF)
	Dim b As Int = Bit.And(Color, 0xFF)
	Return (0.299 * r + 0.587 * g + 0.114 * b) > 155
End Sub


'======================================================
' Generates menu items with title, icon, layout and image
'======================================================


'======================================================
' Sets corner radius individually for each corner
' Works in B4A, B4I and B4J using platform-specific methods
'======================================================
Public Sub SetPanelCornerRadius(View As B4XView, CornerRadius As Float, TopLeft As Boolean, TopRight As Boolean, BottomLeft As Boolean, BottomRight As Boolean)
	CornerRadius=5dip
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
 

''' <summary>
''' Generates a list of 15 unique numbers including the target number.
''' Fillers are selected from the range 1-20.
''' </summary>
Public Sub GenerateNumberSalad(TargetNumber As Int) As List
	
	Log(TargetNumber)
	Dim salad As List
	salad.Initialize
    
	' 1. Add the target number first to ensure it exists
	salad.Add(TargetNumber)
    
	' 2. Fill with unique random numbers (1-20) until size is 15
	' Note: If TargetNumber is between 1-20, it won't be repeated due to IndexOf check
	Do While salad.Size < MAX_SIZE
		Dim randomNumber As Int = Rnd(RANGE_START, RANGE_END)
        
		If salad.IndexOf(randomNumber) = -1 Then
			salad.Add(randomNumber)
		End If
	Loop
    
	' 3. Shuffle the list
	Dim shuffled1 As List = ShuffleList1(salad)
    
'	' 4. Append control tags
'	shuffled1.Add("Canc")
'	shuffled1.Add("ShiftLock")
    
	Return shuffled1
End Sub

' Gera uma conta aleatoria com o mesmo operador do nivel (ex.: "2 + 5" -> "+").
' O resultado fica sempre entre 1 e 9, para caber no teclado numerico.
Public Sub GenerateMathQuestion(LevelExpression As String) As String
	Dim parts() As String = Regex.Split("\s+", LevelExpression.Trim)
	Dim op As String = "+"
	If parts.Length >= 3 Then op = parts(1).ToLowerCase
	Dim a, b As Int
	Select op
		Case "-"
			a = Rnd(2, 10)        ' 2..9
			b = Rnd(1, a)         ' resultado 1..8
		Case "x", "*"
			Dim pares() As String = Array As String("1x2","1x3","2x2","2x3","2x4","3x3","1x4","1x5","1x6","1x7","1x8","1x9","3x2","4x2")
			Dim par() As String = Regex.Split("x", pares(Rnd(0, pares.Length)))
			a = par(0) : b = par(1)
			op = "x"
		Case "/"
			b = Rnd(1, 5)         ' divisor 1..4
			Dim maxQ As Int = Min(9, Floor(20 / b)) ' dividendo ate 20
			Dim quociente As Int = Rnd(1, maxQ + 1)
			a = quociente * b
		Case Else
			a = Rnd(1, 9)
			b = Rnd(1, 10 - a)    ' soma ate 9
			op = "+"
	End Select
	Return a & " " & op & " " & b
End Sub

' Returns a new list with the same items in random order (the original list is not changed).
Public Sub ShuffledCopy(Items As List) As List
	Dim source As List
	source.Initialize
	source.AddAll(Items)
	Return ShuffleList1(source)
End Sub

Private Sub ShuffleList1(InpuList As List) As List
	Dim result As List
	result.Initialize
    
	Do While InpuList.Size > 0
		Dim index As Int = Rnd(0, InpuList.Size)
		result.Add(InpuList.Get(index))
		InpuList.RemoveAt(index)
	Loop
    
	Return result
End Sub
  
 
Sub GenerateLetterSalad(TargetWord As String) As List
	Dim salad As List
	salad.Initialize
    
	Dim upperTarget As String = TargetWord.ToUpperCase
	Dim alphabet As String = "ABCDEFGHIJKLMNOPQRSTUVWXYZ"
    
	' 1. Add unique letters from the target word
	For i = 0 To upperTarget.Length - 1
		Dim char1 As String = upperTarget.CharAt(i)
		If Regex.IsMatch("[\s\-']", char1) Then Continue ' espacos/hifens nao sao teclas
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
	' Target mantido por compatibilidade com as chamadas existentes.
	If SoundFile.ToLowerCase.EndsWith(".wav") Then
		Starter.PlayFx(SoundFile) ' SoundPool: rapido e sem criar um MediaPlayer por clique
		Return
	End If
	' Musica (.mp3): um unico MediaPlayer reutilizado
	If Starter.kvs.GetDefault("music", True) = False Then Return
	Try
		If mpMusicLoaded Then
			mpMusic.Stop
			mpMusic.Release
		End If
		mpMusic.Initialize
		mpMusicLoaded = True
		mpMusic.Load(File.DirAssets, SoundFile)
		Dim vol As Float = Starter.kvs.GetDefault("volume", 100) / 100
		mpMusic.SetVolume(vol, vol)
		mpMusic.Play
	Catch
		Log("PlayFeedback: " & LastException)
	End Try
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
	Dim Fundo As Bitmap = LoadBitmap(File.DirAssets, "certf.png")
	Dim textsize As Int = 30 ' Aumentado para visibilidade em 1600px
	Dim dataStr As String = DateTime.Date(DateTime.Now)
    
	Dim largura As Int = 1600
	Dim altura As Int = (Fundo.Height / Fundo.Width) * largura
    
	Dim bmp As Bitmap
	bmp.InitializeMutable(largura, altura)
	Dim cvs As Canvas
	cvs.Initialize2(bmp)
    
	' Desenhar Fundo e Moldura
	Dim r As Rect
	r.Initialize(0, 0, largura, altura)
	cvs.DrawBitmap(Fundo, Null, r)
    
	' Moldura (Laranja Material Design)
	Dim moldura As Rect
	moldura.Initialize(40, 40, largura - 40, altura - 40)
	cvs.DrawRect(moldura, 0xFFFF9800, False, 20)
    
	Dim MyFont As Typeface = Typeface.LoadFromAssets("Fredoka.ttf")
    
	' 1. Título do Certificado
	cvs.DrawText(Starter.loc.Localize("cert_title"), largura / 2, altura * 0.20, MyFont, textsize + 20, 0xff537F9E, "CENTER")
    
	' 2. Atribuição (Lógica de Género Localizada)
	Dim introKey As String = "cert_assigned_to"
	' Se tiveres salvo o género no KVS, usas aqui. Ex: "M" para menino
	If Starter.kvs.GetDefault("gender", "") = "menino" Then introKey = "cert_assigned_to_m"
	cvs.DrawText(Starter.loc.Localize(introKey), largura / 2, altura * 0.28, MyFont, textsize - 10, 0xff2B356E, "CENTER")
    
	' 3. Nome do Aluno
	Dim kidName As String = Starter.kvs.GetDefault("name", "")
	If kidName.Trim = "" Then kidName = "---"
	cvs.DrawText(kidName, largura / 2, altura * 0.40, MyFont, textsize + 9, 0xff537F9E, "CENTER")
    
	' 4. Razão da Conquista (GetTextoCategoria já localizado)
	Dim textoConquista As String = GetTextoCategoria(category)
	cvs.DrawText(textoConquista, largura / 2, altura * 0.52, MyFont, textsize - 10, Colors.DarkGray, "CENTER")
    
	' 5. Nome do App
	Dim appInfo As String = Starter.loc.Localize("cert_app_label") & " " & Application.LabelName
	cvs.DrawText(appInfo, largura / 2, altura * 0.58, MyFont, textsize - 10, Colors.DarkGray, "CENTER")
    
	' 6. Assinaturas
	' Esquerda: Supervisor
	cvs.DrawText("Abdul Cadre", largura * 0.30, altura * 0.80, MyFont, textsize - 10, 0xff537F9E, "CENTER")
	cvs.DrawText(Starter.loc.Localize("cert_supervisor"), largura * 0.30, altura * 0.84, MyFont, textsize - 10, Colors.DarkGray, "CENTER")
    
	' Direita: App Info
	cvs.DrawText("Oficial", largura * 0.70, altura * 0.80, MyFont, textsize - 10, 0xff537F9E, "CENTER")
	cvs.DrawText(Application.LabelName, largura * 0.70, altura * 0.84, MyFont, textsize - 10, Colors.DarkGray, "CENTER")
    
	' 7. Data
	cvs.DrawText(Starter.loc.Localize("cert_date") & " " & dataStr, largura / 2, altura * 0.92, MyFont, textsize - 10, Colors.Gray, "CENTER")
    
	Return bmp
End Sub


'
'Public Sub GerarCertificado(category As String) As Bitmap
'	Dim Fundo As Bitmap
'	Fundo.Initialize(File.DirAssets, "certf.png")
'	Dim textsize As Int = 30
'	Dim data As String= DateTime.Date(DateTime.Now)
'	' largura fixa
'	Dim largura As Int = 1600
'    
'	' altura dinâmica proporcional ao fundo
'	Dim altura As Int = (Fundo.Height / Fundo.Width) * largura
'    
'	' Criar bitmap final
'	Dim bmp As Bitmap
'	bmp.InitializeMutable(largura, altura)
'    
'	Dim cvs As Canvas
'	cvs.Initialize2(bmp)
'    
'	' Fundo ajustado
'	Dim r As Rect
'	r.Initialize(0, 0, largura, altura)
'	cvs.DrawBitmap(Fundo, Null, r)
'    
'	' Moldura
'	Dim moldura As Rect
'	moldura.Initialize(40, 40, largura - 40, altura - 40)
'	cvs.DrawRect(moldura, Colors.RGB(255, 152, 0), False, 20)
'    
'	' Fonte
'	Dim MyFont As Typeface
'	MyFont = Typeface.LoadFromAssets("Fredoka.ttf")
'    
'	' Título
'	cvs.DrawText("CERTIFICADO", largura / 2, altura * 0.20, MyFont, textsize + 10,0xff537F9E, "CENTER")
'    
'	' Fonte
''	Dim Livvic As Typeface
''	Livvic = Typeface.LoadFromAssets("Livvic-SemiBold.ttf")
''	cvs.DrawText("Este certificado é atribuído a:", largura / 2, altura * 0.27, Livvic, textsize - 10, 0xff2B356E, "CENTER")
'    
'	If Starter.kvs.Get("name")="menino" Then
'		cvs.DrawText("Este certificado é atribuído ao:", largura / 2, altura * 0.27, MyFont, textsize - 10, 0xff2B356E, "CENTER")
'    Else
'		cvs.DrawText("Este certificado é atribuído a:", largura / 2, altura * 0.27, MyFont, textsize - 10, 0xff2B356E, "CENTER")
'	End If
'	' Subtítulo
'	
'	' Nome
'	cvs.DrawText(Starter.kvs.Get("name"), largura / 2, altura * 0.38, MyFont, textsize + 10, 0xff537F9E, "CENTER")
''	Dim texto As String = "aprendeu e reconhece todas as letras do alfabeto de A a Z"
'	' Curso
'	
'	Dim texto As String =GetTextoCategoria(category)
''	cvs.DrawText("Por completar com sucesso : " & Curso, largura / 2, altura * 0.50, Livvic, textsize - 10, Colors.DarkGray, "CENTER")
'	cvs.DrawText(texto, largura / 2, altura * 0.50, MyFont, textsize - 10, Colors.DarkGray, "CENTER")
'	cvs.DrawText("No aplicativo "&Application.LabelName, largura / 2, altura * 0.55, MyFont, textsize - 12, Colors.DarkGray, "CENTER")
'
''    
''	' Assinatura
''	cvs.DrawText("_________", largura / 2, altura * 0.60, Typeface.DEFAULT, 40, Colors.Black, "CENTER")
''	cvs.DrawText("Assinatura", largura / 2, altura * 0.68,Livvic, textsize - 10, Colors.Black, "CENTER")
'	
'	' Assinatura esquerda
'	cvs.DrawText("Abdul Cadre", largura * 0.32, altura * 0.78, MyFont, textsize - 15, 0xff537F9E, "CENTER")
'	cvs.DrawText("Supervisor", largura * 0.32, altura * 0.82, MyFont, textsize - 15, Colors.DarkGray, "CENTER")
'    
'	' Assinatura direita
'	cvs.DrawText("Aplicativo", largura * 0.68, altura * 0.78, MyFont, textsize - 15, 0xff537F9E, "CENTER")
'	cvs.DrawText(Application.LabelName, largura * 0.68, altura * 0.82, MyFont, textsize - 15, Colors.DarkGray, "CENTER")
'	' Data
'	cvs.DrawText("Data: " & data, largura / 2, altura * 0.89, MyFont, textsize - 15, Colors.Gray, "CENTER")
'    
'	Return bmp
'End Sub
' 
Sub GetTextoCategoria(category As String) As String
	Select category
		Case "ALPHABET"
			Return Starter.loc.Localize("achieve_alphabet")
		Case "NUMBERS"
			Return Starter.loc.Localize("achieve_numbers")
		Case "FRUITS"
			Return Starter.loc.Localize("achieve_fruits")
		Case "SHAPES"
			Return Starter.loc.Localize("achieve_shapes")
		Case "ANIMALS"
			Return Starter.loc.Localize("achieve_animals")
		Case "NATIONAL_CULTURE"
			Return Starter.loc.Localize("achieve_culture")
		Case "PROVINCE"
			Return Starter.loc.Localize("achieve_province")
		Case "MATH"
			Return Starter.loc.Localize("achieve_math")
		Case "COLORS", "COUNTING", "MEMORY"
			Return Starter.loc.Localize("achieve_" & category.ToLowerCase)
		Case Else
			Return Starter.loc.Localize("achieve_generic")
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

'Sub OpenBrowser(URL As String)
'	Dim pm As PackageManager
'	Dim i As Intent
'	i.Initialize(i.ACTION_VIEW, URL)
'	i.SetType("text/html")
'	i.AddCategory("android.intent.category.BROWSABLE")
'	Dim activities As List = pm.QueryIntentActivities(i)
'	For Each cn As String In activities
'		i.SetComponent(cn)
'		If cn == "com.android.browser/.BrowserActivity" Then
'			Exit
'		End If
'	Next
'	StartActivity(i)
'End Sub

Sub PiscarView(v As B4XView) 
	Dim originalColor As Int = v.Color 
	For i = 0 To 3  
		v.SetColorAndBorder(v.Color, 3dip, Colors.Red, 5dip)
		Sleep(150) 
		v.SetColorAndBorder(originalColor, 0, Colors.Transparent, 5dip)
		Sleep(150)
	Next
    
End Sub


 'autor: @Abdullcadre (https://www.b4x.com/android/forum/members/abdull-cadre.115614/)
'Date: 26/04/2026
'Version: 1.2.0
'Description: Simplified utility to apply a halo/pulse effect directly to any B4XView.

Sub Class_Globals
	Private xui As XUI
End Sub

Public Sub Initialize
End Sub

''' <summary>
''' Applies a pulse effect centered on the provided View.
''' </summary>
''' <param name="Target">The View (Button, Panel, etc.) to apply the effect on.</param>
''' <param name="Color">The color of the pulse.</param>
Public Sub ApplyHalo(Target As B4XView, Color As Int)
	' Calculate center of the target view
	Dim centerX As Int = Target.Left + (Target.Width / 2)
	Dim centerY As Int = Target.Top + (Target.Height / 2)
	Dim parentView As B4XView = Target.Parent
    
	' Standard pulse parameters
	Dim radius As Int = 100dip
	Dim pulseCount As Int = 3
    
	Dim bmp As B4XBitmap = CreateCircleBitmap(Color, radius)
    
	' Trigger the sequences
	For i = 1 To pulseCount
		ExecuteAnimation(parentView, bmp, centerX, centerY, radius)
		Sleep(600)
	Next
End Sub

Private Sub CreateCircleBitmap(Color As Int, Radius As Int) As B4XBitmap
	Dim p As B4XView = xui.CreatePanel("")
	p.SetLayoutAnimated(0, 0, 0, Radius * 2, Radius * 2)
	Dim cvs As B4XCanvas
	cvs.Initialize(p)
	cvs.DrawCircle(cvs.TargetRect.CenterX, cvs.TargetRect.CenterY, Radius, Color, True, 0)
	Return cvs.CreateBitmap
End Sub

Private Sub ExecuteAnimation(Parent As B4XView, Bmp As B4XBitmap, X As Float, Y As Float, MaxRadius As Int)
	Dim iv As ImageView
	iv.Initialize("")
	Dim p As B4XView = iv
	p.SetBitmap(Bmp)
    
	' Add to parent at center with 0 size
	Parent.AddView(p, X, Y, 0, 0)
    
	Dim duration As Int = 2000
	p.SetLayoutAnimated(duration, X - MaxRadius, Y - MaxRadius, 2 * MaxRadius, 2 * MaxRadius)
	p.SetVisibleAnimated(duration, False)
    
	Sleep(duration)
	p.RemoveViewFromParent
End Sub
 

#Region Class Members

 ' autor: @Abdullcadre (https://www.b4x.com/android/forum/members/abdull-cadre.115614/)
' Date: 26/04/2026
' Version: 1.3.0
' Description: Unique color palette for educational games, optimized for white backgrounds.

'Sub FillGameList As List
'	Dim GamesList As List
'	GamesList.Initialize
'    
'	' Format: CreateItemMap(Image, Title, Subtitle, CardBackgroundColor, TextColor)
'
'	' 1. Letras
'	GamesList.Add(CreateItemMap("1.png", "Letras", "Traça e aprende as letras", 0xFFFFE0B2, 0xFFE65100))
'
'	' 2. Números
'	GamesList.Add(CreateItemMap("2.png", "Números", "Escreve e reconhece números", 0xFFBBDEFB, 0xFF0D47A1))
'
'	' 3. Formas
'	GamesList.Add(CreateItemMap("3.png", "Formas", "Desenha e identifica formas", 0xFFC8E6C9, 0xFF1B5E20))
'
'	' 4. Províncias
'	GamesList.Add(CreateItemMap("4.png", "Províncias", "Descobre o mapa de Moçambique", 0xFFFFF9C4, 0xFFF57F17))
'
'	' 5. Cultura
'	GamesList.Add(CreateItemMap("5.png", "Cultura", "Aprende costumes e tradições", 0xFFE1BEE7, 0xFF4A148C))
'
'	' 6. Frutas
'	GamesList.Add(CreateItemMap("6.png", "Frutas", "Reconhece e escreve frutas", 0xFFFFCDD2, 0xFFB71C1C))
'
'	' 7. Animais
'	GamesList.Add(CreateItemMap("7.png", "Animais", "Identifica e aprende animais", 0xFFD7CCC8, 0xFF3E2723))
'
'	' 8. Matemática
'	GamesList.Add(CreateItemMap("8.png", "Matemática", "Resolve contas simples", 0xFFB2EBF2, 0xFF006064))
'
'	' 9. Pontuação
'	GamesList.Add(CreateItemMap("9.png", "Pontuação", "Aprende sinais de pontuação", 0xFFF8BBD0, 0xFF880E4F))
'
'	Return GamesList
'End Sub

Sub FillGameList As List
	Dim GamesList As List
	GamesList.Initialize

'	' 1. Letras
'	GamesList.Add(CreateItemMap("1.png", "Letras", "Traça e aprende letras", "ALPHABET", "GRID", 0xFFFFE0B2, 0xFFE65100))
''	GamesList.Add(CreateItemMap("1.png", "Letras", "Traça e aprende letras", "ALPHABET", "GRID", 0xFFFFE0B2, 0xFFE65100))
'	
'	' 2. Números
'	GamesList.Add(CreateItemMap("2.png", "Números", "Traça e aprende números", "NUMBERS", "GRID", 0xFFBBDEFB, 0xFF0D47A1))
'
'	' 3. Formas
'	GamesList.Add(CreateItemMap("3.png", "Formas", "Identifique formas", "SHAPES", "CHOICE", 0xFFC8E6C9, 0xFF1B5E20))
'
'	' 4. Províncias
'	GamesList.Add(CreateItemMap("4.png", "Províncias", "Descobre Moçambique", "PROVINCE", "MAP", 0xFFFFF9C4, 0xFFF57F17))
'
'	' 5. Cultura
'	GamesList.Add(CreateItemMap("5.png", "Cultura", "Aprende costumes e tradições", "NATIONAL_CULTURE", "CHOICE", 0xFFE1BEE7, 0xFF4A148C))
'
'	' 6. Frutas
'	GamesList.Add(CreateItemMap("6.png", "Frutas", "Reconhece frutas", "FRUITS", "CHOICE", 0xFFFFCDD2, 0xFFB71C1C))
'
'	' 7. Animais
'	GamesList.Add(CreateItemMap("7.png", "Animais", "Identifica animais", "ANIMALS", "SPELLING", 0xFFD7CCC8, 0xFF3E2723))
'
'	' 8. Matemática
'	GamesList.Add(CreateItemMap("8.png", "Matemática", "Resolve contas simples", "MATH", "CHOICE", 0xFFB2EBF2, 0xFF006064))
'
'	' 9. Pontuação
	''	GamesList.Add(CreateItemMap("9.png", "Pontuação", "Aprende sinais de pontuação", "PUNCTUATION", "CHOICE", 0xFFF8BBD0, 0xFF880E4F))



	'autor: @Abdullcadre (https://www.b4x.com/android/forum/members/abdull-cadre.115614/)
	'Date: 12/05/2026
	'Version: 1.0.2
	'Description: GamesList initialized with localization keys.

	' 1. Letras
	GamesList.Add(CreateItemMap("1.png", Starter.loc.Localize("game_letters_title"), Starter.loc.Localize("game_letters_desc"), "ALPHABET", "GRID", 0xFFFFE0B2, 0xFFE65100))

	' 2. Números
	GamesList.Add(CreateItemMap("2.png", Starter.loc.Localize("game_numbers_title"), Starter.loc.Localize("game_numbers_desc"), "NUMBERS", "GRID", 0xFFBBDEFB, 0xFF0D47A1))

	' 3. Formas
	GamesList.Add(CreateItemMap("3.png", Starter.loc.Localize("game_shapes_title"), Starter.loc.Localize("game_shapes_desc"), "SHAPES", "CHOICE", 0xFFC8E6C9, 0xFF1B5E20))

	' 4. Províncias
	GamesList.Add(CreateItemMap("4.png", Starter.loc.Localize("game_provinces_title"), Starter.loc.Localize("game_provinces_desc"), "PROVINCE", "MAP", 0xFFFFF9C4, 0xFFF57F17))

	' 5. Cultura
	GamesList.Add(CreateItemMap("5.png", Starter.loc.Localize("game_culture_title"), Starter.loc.Localize("game_culture_desc"), "NATIONAL_CULTURE", "CHOICE", 0xFFE1BEE7, 0xFF4A148C))

	' 6. Frutas
	GamesList.Add(CreateItemMap("6.png", Starter.loc.Localize("game_fruits_title"), Starter.loc.Localize("game_fruits_desc"), "FRUITS", "CHOICE", 0xFFFFCDD2, 0xFFB71C1C))

	' 7. Animais
	GamesList.Add(CreateItemMap("7.png", Starter.loc.Localize("game_animals_title"), Starter.loc.Localize("game_animals_desc"), "ANIMALS", "SPELLING", 0xFFD7CCC8, 0xFF3E2723))

	' 8. Matemática
	GamesList.Add(CreateItemMap("8.png", Starter.loc.Localize("game_math_title"), Starter.loc.Localize("game_math_desc"), "MATH", "CHOICE", 0xFFB2EBF2, 0xFF006064))

	' Code-built games (GameShell)
	GamesList.Add(CreateItemMap("capulana.png", Starter.loc.Localize("game_colors_title"), Starter.loc.Localize("game_colors_desc"), "COLORS", "CODE", 0xFFFFE0B2, 0xFFBF360C))
	GamesList.Add(CreateItemMap("uva.png", Starter.loc.Localize("game_counting_title"), Starter.loc.Localize("game_counting_desc"), "COUNTING", "CODE", 0xFFC5CAE9, 0xFF1A237E))
	GamesList.Add(CreateItemMap("9.png", Starter.loc.Localize("game_memory_title"), Starter.loc.Localize("game_memory_desc"), "MEMORY", "CODE", 0xFFE1BEE7, 0xFF4A148C))

	Return GamesList
End Sub

Private Sub CreateItemMap(Image As String, Title As String, Subtitle As String, Category As String, GameType As String, BgColor As Int, TextColor As Int) As Map
	Return CreateMap("img": Image, "title": Title, "sub": Subtitle, "category": Category, "game_type": GameType, "color": BgColor, "text_color": TextColor)
End Sub
#End Region


' autor: @Abdullcadre (https://www.b4x.com/android/forum/members/abdull-cadre.115614/)
' Date: 26/04/2026
' Version: 1.0.0
' Description: Adds a typewriter typing effect to any B4XView or Label.

#Region Typewriter Animation
' Example usage: AC_Typewriter(lblGameTitle, "Bem-vindo ao Dyondza u Tlanga", 100)
Public Sub AC_Typewriter(TargetLabel As B4XView, FullText As String, IntervalMs As Int)
	TargetLabel.Text = ""
	For i = 1 To FullText.Length
		' Extract the substring up to the current character
		TargetLabel.Text = FullText.SubString2(0, i)
		' Wait for the specified interval before showing the next character
		Sleep(IntervalMs)
	Next
End Sub
#End Region
 

''' Replaces TargetColor with NewColor within the provided Bitmap
Public Sub ReplaceColor(SourceBmp As B4XBitmap, TargetColor As Int, NewColor As Int) As B4XBitmap
    ' Initialize BitmapCreator with source dimensions
    bc.Initialize(SourceBmp.Width, SourceBmp.Height)
    bc.CopyPixelsFromBitmap(SourceBmp)
    
    ' Convert Int colors to ARGB format for comparison
    Dim target As ARGBColor = IntToARGB(TargetColor)
    Dim replacement As ARGBColor = IntToARGB(NewColor)
    
    ' Iterate through every pixel
    For x = 0 To bc.mWidth - 1
        For y = 0 To bc.mHeight - 1
            Dim current As ARGBColor
            bc.GetARGB(x, y, current)
            
            ' Precise match check (ignoring Alpha if necessary, or checking all)
            If current.R = target.R And current.G = target.G And current.B = target.B Then
                bc.SetARGB(x, y, replacement)
            End If
        Next
    Next
    
    Return bc.Bitmap
End Sub

' Internal helper to parse 0xFFRRGGBB to ARGB structure
Private Sub IntToARGB(Color As Int) As ARGBColor
    Dim res As ARGBColor
    res.A = Bit.UnsignedShiftRight(Bit.And(Color, 0xFF000000), 24)
    res.R = Bit.UnsignedShiftRight(Bit.And(Color, 0x00FF0000), 16)
    res.G = Bit.UnsignedShiftRight(Bit.And(Color, 0x0000FF00), 8)
	res.B = Bit.And(Color, 0x000000FF)
	Return res
End Sub
'
' 
'Sub Class_Globals
'    Private Root As B4XView
'    Private xui As XUI
'    Private ImageView1 As B4XView
'End Sub
'
'Public Sub Initialize
''    B4XPages.GetManager.LogEvents = True
'End Sub

''This event will be called once, before the page becomes visible.
'Private Sub B4XPage_Created (Root1 As B4XView)
'    Root = Root1
'    Root.LoadLayout("MainPage")
'    Dim bmp As B4XBitmap = DrawRectRound(ImageView1.Width, ImageView1.Height, 30, xui.Color_White, xui.Color_Blue, 4)
'    XUIViewsUtils.SetBitmapAndFill(ImageView1, bmp)
'End Sub

'Sub DrawRectRound(Width As Int, Height As Int, Radius As Int, FillColor As Int, StrokeColor As Int, StrokeWidth As Int) As B4XBitmap
'    Dim r As B4XRect
'    r.Initialize(5, 5, Width - 10, Height - 10)
'    Dim bc1, bc2 As BitmapCreator
'    bc1.Initialize(Width, Height)
'    bc2.Initialize(Width, Height)
'    bc1.DrawRectRounded(r, FillColor, True, 0, Radius)
'    
'    Dim StartAngle = 0, SweepAngle = 6 As Float
'    Dim cx = r.CenterX, cy = r.CenterY As Float
'    Dim MaskRadius As Float = Max(r.Width, r.Height) / 2 * 1.5
'    Do While StartAngle < 360
'        Dim p As BCPath
'        p.Initialize(cx, cy)
'        p.LineTo(cx + MaskRadius * CosD(StartAngle), cy + MaskRadius * SinD(StartAngle))
'        p.LineTo(cx + MaskRadius * CosD(StartAngle + SweepAngle), cy + MaskRadius * SinD(StartAngle + SweepAngle))
'        bc2.DrawPath(p, StrokeColor, True, 0)
'        StartAngle = StartAngle + SweepAngle * 2
'    Loop
'    Dim mask As BCBrush = bc1.CreateBrushFromBitmapCreator(bc2)
'    bc1.DrawRectRounded2(r, mask, False,  StrokeWidth, Radius)
'	Return bc1.Bitmap
'End Sub


 
' Changes the progress (indicator) and background (track) colors of a native ProgressBar
Public Sub SetNativeColors(Bar As ProgressBar, ProgressColor As Int, BackgroundColor As Int)
	Try
		Dim jo As JavaObject = Bar
        
		' Set Progress Color (The actual bar)
		Dim ColorStateList As JavaObject
		ColorStateList = ColorStateList.InitializeStatic("android.content.res.ColorStateList").RunMethod("valueOf", Array(ProgressColor))
		jo.RunMethod("setProgressTintList", Array(ColorStateList))
        
		' Set Background Color (The track)
		Dim BackgroundStateList As JavaObject
		BackgroundStateList = BackgroundStateList.InitializeStatic("android.content.res.ColorStateList").RunMethod("valueOf", Array(BackgroundColor))
		jo.RunMethod("setProgressBackgroundTintList", Array(BackgroundStateList))
        
	Catch
		Log("Error setting native progressbar colors: " & LastException.Message)
	End Try
End Sub


''' <summary>
''' Increases the thickness (height) of the ProgressBar using vertical scaling.
''' </summary>
Public Sub SetThickness(Bar As ProgressBar, ScaleY As Float)
	Try
		Dim jo As JavaObject = Bar
		' Default scale is 1.0. Increase (e.g., 2.0, 3.5) to make it thicker.
		jo.RunMethod("setScaleY", Array(ScaleY))
	Catch
		Log("Error setting thickness: " & LastException.Message)
	End Try
End Sub

' ' autor: @Abdullcadre (https://www.b4x.com/android/forum/members/abdull-cadre.115614/)
'' Date: 03/05/2026
'' Version: 1.0.0
'' Description: Utility class to handle UI effects and native Android enhancements.
'
'Sub Class_Globals
'    Private nativeMe As JavaObject
'End Sub
'
'Public Sub Initialize
'    nativeMe = Me
'End Sub

' Applies a native Ripple effect to any view.
' TargetView: The view that will receive the effect.
' Color: The color of the ripple (should include transparency).
Public Sub AC_SetRipple(TargetView As View, Color As Int)
    Dim jo As JavaObject
    Dim states(1, 0) As Int
    Dim Colors1() As Int = Array As Int(Color)
    
    Dim colorStateList As JavaObject
    colorStateList = jo.InitializeStatic("android.content.res.ColorStateList").RunMethod("new", Array(states, Colors1))
    
    Dim rippleDrawable As JavaObject
    ' We pass TargetView.Background so the ripple is layered over the existing background
    rippleDrawable.InitializeNewInstance("android.graphics.drawable.RippleDrawable", Array(colorStateList, TargetView.Background, Null))
    
    TargetView.Background = rippleDrawable
End Sub


'Sub parabens(missao As String) As CSBuilder
'	Dim cs As CSBuilder
'	cs.Initialize
'	cs.size(23).Color(0xFF2ECC71).Bold.Append("Parabéns "&Starter.kvs.Get("name")&"!").PopAll
'	cs.Append(CRLF & CRLF)
'	'cs.Color(0xFF333333).Append("Você completou o desafio de ").Pop
'	cs.Color(0xFF3498DB).Bold.Append(missao&".").PopAll
'	cs.Color(0xFF333333).Append(CRLF & CRLF &"Agora pode partilhar a sua experiência com os amigos ou jogar novamente para aumentar ainda mais o seu nível de inteligência.").PopAll
' Return cs
'End Sub

'autor: @Abdullcadre (https://www.b4x.com/android/forum/members/abdull-cadre.115614/)
'Date: 13/05/2026
'Version: 1.2.2
'Description: Returns a localized and formatted CSBuilder for the congratulations message.

Sub parabens(missao As String) As CSBuilder
	Dim cs As CSBuilder
	Dim userName As String = Starter.kvs.GetDefault("name", "")
    
	' Localiza a frase e substitui o marcador pelo nome do utilizador
	Dim localizedTitle As String = Starter.loc.Localize("congrats_user").Replace("{NAME}", userName)
	Dim localizedFooter As String = Starter.loc.Localize("congrats_share")
    
	cs.Initialize
	' Título com cor verde esmeralda
	cs.Size(23).Color(0xFF2ECC71).Bold.Append(localizedTitle).PopAll
	cs.Append(CRLF & CRLF)
    
	' Missão/Categoria em destaque azul
	cs.Color(0xFF3498DB).Bold.Append(missao).PopAll
    
	' Mensagem final em cinza escuro para melhor leitura (UI UX)
	cs.Append(CRLF & CRLF)
	cs.Size(16).Color(0xFF333333).Append(localizedFooter).PopAll
    
	Return cs
End Sub