B4A=true
Group=Default Group
ModulesStructureVersion=1
Type=StaticCode
Version=14.2
@EndOfDesignText@
'Colours, icon positions and links. The palette is the one of LoteDoc.
Sub Process_Globals
	Public Const APP_VERSION As String = "3.1.0"

	'Set by Apply; different in the light and dark themes
	Public Dark As Boolean
	Public Background As Int
	Public SideBack As Int
	Public Surface As Int
	Public SurfaceSoft As Int
	Public SurfaceHover As Int
	Public Line As Int
	Public TextMain As Int
	Public TextMuted As Int
	Public Accent As Int
	Public AccentSoft As Int
	Public AccentSoftHover As Int
	Public GoodSoft As Int
	Public RowText As Int
	Public RowAccent As Int

	'The same in both themes
	Public Const PRIMARY As Int = 0xFFDE3A1F
	Public Const PRIMARY_HOVER As Int = 0xFFC73119
	Public Const GOOD As Int = 0xFF1FA855
	Public Const GOLD As Int = 0xFFF4B400
	Public Const WHITE As Int = 0xFFFFFFFF
	Public Const SHADE As Int = 0x73101418
	Public Const CLEAR As Int = 0x00FFFFFF
	Public Const TOAST As Int = 0xFF2A2D33

	'Column of each icon in icons.png (96 x 96 each), from Lucide
	Public Const IC_MENU As Int = 0
	Public Const IC_BACK As Int = 1
	Public Const IC_SETTINGS As Int = 2
	Public Const IC_ABOUT As Int = 3
	Public Const IC_HOME As Int = 4
	Public Const IC_PLAY As Int = 5
	Public Const IC_FUN As Int = 6
	Public Const IC_LEARN As Int = 7
	Public Const IC_AWARD As Int = 8
	Public Const IC_VOICE As Int = 9
	Public Const IC_MUTE As Int = 10
	Public Const IC_MUSIC As Int = 11
	Public Const IC_STAR As Int = 12
	Public Const IC_STAR_FULL As Int = 13
	Public Const IC_LOCK As Int = 14
	Public Const IC_AGAIN As Int = 15
	Public Const IC_NEXT As Int = 16
	Public Const IC_OK As Int = 17
	Public Const IC_CLOSE As Int = 18
	Public Const IC_SHARE As Int = 19
	Public Const IC_EXTERNAL As Int = 20
	Public Const IC_MAIL As Int = 21
	Public Const IC_LANGUAGE As Int = 22
	Public Const IC_SUN As Int = 23
	Public Const IC_MOON As Int = 24
	Public Const IC_USER As Int = 25
	Public Const IC_LIGHTBULB As Int = 26
	Public Const IC_START As Int = 27
	Public Const IC_ERASER As Int = 28
	Public Const IC_TRASH As Int = 29
	Public Const IC_MIC As Int = 30
	Public Const IC_PALETTE As Int = 31
	Public Const IC_UNDO As Int = 32
	Public Const IC_WEB As Int = 33
	Public Const IC_SQUARE As Int = 34
	Public Const IC_CHECKED As Int = 35
	Public Const IC_WARNING As Int = 36
	Public Const IC_TROPHY As Int = 37
	Public Const IC_ADULT As Int = 38
	Public Const IC_DELETE As Int = 39
	Public Const IC_PENCIL As Int = 40
	Public Const IC_STICKER As Int = 41
	Public Const IC_TREND As Int = 42
	Public Const IC_LEVELS As Int = 43
	Public Const IC_OPEN As Int = 44
	Public Const IC_SEARCH As Int = 45

	'Row of icons.png: the colour of the icon
	Public Const ROW_DARK As Int = 0
	Public Const ROW_WHITE As Int = 1
	Public Const ROW_RED As Int = 2
	Public Const ROW_SALMON As Int = 3
	Public Const ROW_GREY As Int = 4
	Public Const ROW_GOLD As Int = 5

	Public Const STORE_PAGE As String = "https://play.google.com/store/apps/details?id=com.abdullcadre.abcmoz"
	Public Const AUTHOR_NAME As String = "Abdul Cadre"
	Public Const AUTHOR_SITE As String = "https://abdullcadre.github.io/"
	Public Const AUTHOR_LINKEDIN As String = "https://www.linkedin.com/in/abdullcadre"
	Public Const AUTHOR_EMAIL As String = "abdullcadre@gmail.com"
	Public Const SITE_PAGE As String = "https://abdullcadre.github.io/abcmoz/en/"
	Public Const SITE_PAGE_PT As String = "https://abdullcadre.github.io/abcmoz/"
	Public Const PRIVACY_PAGE As String = "https://abdullcadre.github.io/abcmoz/en/privacy.html"
	Public Const PRIVACY_PAGE_PT As String = "https://abdullcadre.github.io/abcmoz/privacidade.html"
End Sub

Public Sub Apply (UseDark As Boolean)
	Dark = UseDark
	If Dark Then
		Background = 0xFF16191D
		SideBack = 0xFF1D2125
		Surface = 0xFF282D33
		SurfaceSoft = 0xFF333940
		SurfaceHover = 0xFF3E454D
		Line = 0xFF3B4249
		TextMain = 0xFFF5F6F7
		TextMuted = 0xFFB1B8C0
		Accent = 0xFFFF7A45
		AccentSoft = 0xFF42322C
		AccentSoftHover = 0xFF523C33
		GoodSoft = 0xFF1F3D2B
		RowText = ROW_WHITE
		RowAccent = ROW_SALMON
	Else
		Background = 0xFFF5F5FA
		SideBack = 0xFFFFFFFF
		Surface = 0xFFFFFFFF
		SurfaceSoft = 0xFFF3F3F6
		SurfaceHover = 0xFFE9E9F1
		Line = 0xFFE3E3EC
		TextMain = 0xFF26262B
		TextMuted = 0xFF5F5F6B
		Accent = 0xFFCF3318
		AccentSoft = 0xFFFFE9E4
		AccentSoftHover = 0xFFFFDAD1
		GoodSoft = 0xFFDFF5E7
		RowText = ROW_DARK
		RowAccent = ROW_RED
	End If
End Sub

'Strong colours for balloons, bars and pencils.
Public Sub Bright (Index As Int) As Int
	Dim list1() As Int = Array As Int(0xFFE53935, 0xFFFB8C00, 0xFFFDD835, 0xFF43A047, 0xFF00ACC1, 0xFF1E88E5, 0xFF8E24AA, 0xFFD81B60)
	Return list1(Index Mod list1.Length)
End Sub
