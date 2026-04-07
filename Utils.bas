B4J=true
Group=Default Group
ModulesStructureVersion=1
Type=StaticCode
Version=10
@EndOfDesignText@
' Static utility code module
Sub Process_Globals
	Dim xui As XUI 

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

Public Sub GetMenus As List
	Dim items As List
	items.Initialize
	items.Add(CreateMenu("Home",     Chr(0xE88A), "menu.bal",    "home.png"))
	items.Add(CreateMenu("Maps",     Chr(0xE55B), "maps.bal",    "maps.png"))
	items.Add(CreateMenu("Contact",  Chr(0xE8A3), "contact.bal", "contact.png"))
'	items.Add(CreateMenu("Settings", Chr(0xE8B8), "settings.bal","settings.png"))
	Return items
End Sub

Private Sub CreateMenu(title As String, icon As String, layout As String, image As String) As Map
	Return CreateMap( _
        "title": title, _
        "icon": icon, _
        "layout": layout, _
        "image": image _
    )
End Sub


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
' Returns a random Material icon and random color
'======================================================
Public Sub GetRandomMaterialIconAndColor As Map
	Dim icons As List = Array As String( _
        Chr(0xE88A), _
        Chr(0xE55F), _
        Chr(0xE8B8), _
        Chr(0xE8CC), _
        Chr(0xE7FD), _
        Chr(0xE8A1), _
        Chr(0xE0B7), _
        Chr(0xE5D2) _
    )

	Dim Colorse As List = Array As Int( _
        0xFFCBAF64, _
        0xFF4E42C1, _
        0xFF84E2CC, _
        0xFF42A5F5, _
        0xFF26C6DA, _
        0xFF66BB6A, _
        0xFFFFCA28, _
        0xFFEC407A _
    )

	Dim icon As String = icons.Get(Rnd(0, icons.Size))
	Dim color As Int = Colorse.Get(Rnd(0, Colorse.Size))

	Return CreateMap("icon": icon, "color": color)
End Sub

'
''======================================================
'' Sets label line spacing (Android Only)
''======================================================
'Sub setLineSpacing(lbl As Label)
'	#IF B4A 
'	Dim Obj1 As Reflector
'	Obj1.Target = lbl
'	Obj1.RunMethod3("setLineSpacing", 1, "java.lang.float", 1.2, "java.lang.float")
'	#End If	
'End Sub


'======================================================
' Parses an events Map structure into a clean list
'======================================================
#Region ParseEvents
'======================================================
' ParseEvents
' Converts the XML <List> structure into a clean list of maps
' Keeps your original GPS parsing logic untouched
'======================================================
Public Sub ParseEvents(m As Map) As List
	Dim out As List
	out.Initialize
    
	' If no "List" node exists, return an empty list
	If m.ContainsKey("List") = False Then Return out
    
	Dim lst As List = m.Get("List")
    
	For Each item As Map In lst
        
		Dim event As Map
		event.Initialize
        
		' Basic fields with defaults
		event.Put("ID", item.GetDefault("ID", 0))
		event.Put("Icon", item.GetDefault("icon", ""))
		event.Put("RangeFrom", item.GetDefault("RangeFrom", ""))
		event.Put("RangeTo", item.GetDefault("RangeTo", ""))
		event.Put("Title", item.GetDefault("Title", ""))
		event.Put("Subtitle", item.GetDefault("Subtitle", ""))
        
        
		'======================================================
		' GPS comes as string: "lat, lon"
		' Your original parsing logic is kept exactly the same
		'======================================================
		Dim gpsRaw As String = item.GetDefault("GPS", "")
		Dim lat As Double = 0
		Dim lon As Double = 0
        
		If gpsRaw.Contains(",") Then
			Dim parts() As String = Regex.Split(",", gpsRaw)
			If parts.Length = 2 Then
				lat = parts(0).Trim
				lon = parts(1).Trim
			End If
		End If
        
		' Store parsed GPS values
		event.Put("Lat", lat)
		event.Put("Lon", lon)
        
		' Add the event into output list
		out.Add(event)
        
	Next
    
	Return out
End Sub
#End Region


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
  
 Sub GenerateLetterSalad(TargetWord As String) As List
	Dim salad As List
	salad.Initialize
	
	' 1. Adiciona as letras da palavra-chave
	For i = 0 To TargetWord.Length - 1 
		salad.Add(TargetWord.CharAt(i))
	Next
	
	' 2. Preenche o restante com letras aleatórias até ter 15 letras
	Dim alphabet As String = "ABCDEFGHIJKLMNOPQRSTUVWXYZ"
	Do While salad.Size < 15
		Dim randomLetter As String = alphabet.CharAt(Rnd(0, alphabet.Length))
		' Opcional: Evitar letras repetidas que já estão na salada
		If salad.IndexOf(randomLetter) = -1 Then
			salad.Add(randomLetter)
		End If
	Loop
	
	' 3. Embaralha as 15 letras
	Dim shuffled As List
	shuffled.Initialize
	Do While salad.Size > 0
		Dim index As Int = Rnd(0, salad.Size)
		shuffled.Add(salad.Get(index))
		salad.RemoveAt(index)
	Loop
	
	' 4. Adiciona obrigatoriamente o "Canc" na posição 16 (fim)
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
' Date: 06/04/2026
' Version: 1.0.0
' Description: Converts an animal name into its corresponding emoji representation.

#Region Logic
Public Sub GetAnimalEmoji(AnimalName As String) As String
	Dim Emoji As String
	
	Select AnimalName.ToUpperCase
		Case "GATO"
			Emoji = "🐱"
		Case "CÃO"
			Emoji = "🐶"
		Case "LEÃO"
			Emoji = "🦁"
		Case "TIGRE"
			Emoji = "🐯"
		Case "ZEBRA"
			Emoji = "🦓"
		Case "GIRAFA"
			Emoji = "🦒"
		Case "MACACO"
			Emoji = "🐒"
		Case "COELHO"
			Emoji = "🐰"
		Case "RATO"
			Emoji = "🐭"
		Case "PORCO"
			Emoji = "🐷"
		Case "VACA"
			Emoji = "🐮"
		Case "CAVALO"
			Emoji = "🐴"
		Case "ELEFANTE"
			Emoji = "🐘"
		Case "PATO"
			Emoji = "🦆"
		Case "GALINHA"
			Emoji = "🐔"
		Case "PERU"
			Emoji = "🦃"
		Case "OVELHA"
			Emoji = "🐑"
		Case "CABRA"
			Emoji = "🐐"
		Case "PEIXE"
			Emoji = "🐟"
		Case "COBRA"
			Emoji = "🐍"
		Case Else
			Emoji = "❓"
	End Select
	
	Return Emoji
End Sub
'
'Private Sub RefreshScoreDisplay(ShowEffect As Boolean, lblScore As Label, parent As B4XView)
'	Try 
'		Dim rain_effect As rain
'		rain_effect.Initialize(parent)
'		Dim completed As Int = Starter.sqlCurio.ExecQuerySingleResult("SELECT count(*) FROM animals WHERE vencido = 1")
'		If lblScore.IsInitialized Then lblScore.Text = completed
'		If ShowEffect Then
'			If lblScore.IsInitialized Then rain_effect.Celebrate2("+1", lblScore)
'		End If
'	Catch
'		Log("Error updating score: " & LastException.Message)
'	End Try
'End Sub
#End Region
 
#If B4J
#if Java
import java.lang.reflect.InvocationTargetException;
import java.lang.reflect.Method;
import javafx.scene.text.Font;
import javafx.scene.text.TextBoundsType;
public static double MeasureMultilineTextHeight(Font f, String text, double width) throws Exception {
  Method m = Class.forName("com.sun.javafx.scene.control.skin.Utils").getDeclaredMethod("computeTextHeight",
  Font.class, String.class, double.class, TextBoundsType.class);
  m.setAccessible(true);
  return (Double)m.invoke(null, f, text, width, TextBoundsType.LOGICAL_VERTICAL_CENTER);
  }
#End If
#End If