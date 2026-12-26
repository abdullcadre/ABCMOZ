B4A=true
Group=Default Group
ModulesStructureVersion=1
Type=Class
Version=14.2
@EndOfDesignText@
'Settings: name of the child, language, theme, sounds, voice and starting again.
Sub Class_Globals
	Private Root As B4XView
	Private Main1 As B4XMainPage
	Private Kit As UIKit
	Private Content As B4XView
	Private txtName As B4XView
End Sub

Public Sub Initialize As Object
	Return Me
End Sub

Private Sub B4XPage_Created (Root1 As B4XView)
	Root = Root1
	Main1 = B4XPages.MainPage
	Kit = Main1.Kit
End Sub

Private Sub B4XPage_Appear
	Build
	Kit.SlideIn(Content, 56dip, 0, 0)
End Sub

Private Sub B4XPage_Disappear
	KeepName
End Sub

Private Sub B4XPage_Background
	KeepName
End Sub

Private Sub KeepName
	If txtName.IsInitialized = False Then Return
	Dim name As String = txtName.Text.Trim
	If name <> Prefs.GetValue("name", "") Then Prefs.PutValue("name", name)
End Sub

Private Sub Build
	Kit.SetRoot(Root)
	Kit.PaintBars
	Dim act As Activity = B4XPages.GetNativeParent(Me)
	act.Color = Theme.SideBack
	Dim host As B4XView = Kit.CreatePage(Me, Lang.T("Settings"))
	Content = Kit.AddScroll(host, 862dip)
	Dim w As Int = Root.Width - 32dip

	Dim c As B4XView = NewCard(16dip, 140dip, Lang.T("Name"), Lang.T("Appears in the greeting and in the certificates."))
	Dim edit As EditText
	edit.Initialize("Name")
	edit.SingleLine = True
	txtName = edit
	txtName.Text = Prefs.GetValue("name", "")
	txtName.TextColor = Theme.TextMain
	txtName.Font = Kit.FontOf(False, 17)
	c.AddView(Kit.Describe(txtName, Lang.T("Name")), 20dip, 78dip, w - 40dip, 48dip)
	txtName.SetColorAndBorder(Theme.SurfaceSoft, 1dip, Theme.Line, 10dip)
	edit.Padding = Array As Int(14dip, 0, 14dip, 0)

	Dim languages As List
	languages.Initialize
	languages.Add(Array As String("pt", "Português", "-1"))
	languages.Add(Array As String("en", "English", "-1"))
	languages.Add(Array As String("fr", "Français", "-1"))
	languages.Add(Array As String("ch", "Changana", "-1"))
	AddChoice(172dip, Lang.T("Language"), Lang.T("Language of the app and of the voice."), "Set_Language", languages, Lang.Code)

	Dim themes As List
	themes.Initialize
	themes.Add(Array As String("light", Lang.T("Light"), Theme.IC_SUN))
	themes.Add(Array As String("dark", Lang.T("Dark"), Theme.IC_MOON))
	Dim current As String = "light"
	If Theme.Dark Then current = "dark"
	AddChoice(328dip, Lang.T("Theme"), Lang.T("Colours of the app."), "Set_Theme", themes, current)

	Dim onOff As List
	onOff.Initialize
	onOff.Add(Array As String("on", Lang.T("On"), Theme.IC_VOICE))
	onOff.Add(Array As String("off", Lang.T("Off"), Theme.IC_MUTE))
	AddChoice(484dip, Lang.T("Voice"), Lang.T("Reads the questions and the words aloud."), "Set_Voice", onOff, Prefs.GetValue("voice", "on"))
	AddChoice(640dip, Lang.T("Sounds"), Lang.T("Effects and music of the games."), "Set_Sounds", onOff, Prefs.GetValue("sounds", "on"))
	Content.AddView(Kit.CreateButton(Me, "Ask_Reset", "", Lang.T("Delete stars and start again"), Theme.IC_TRASH, "outline", w, 50dip), 16dip, 796dip, w, 50dip)
End Sub

Private Sub NewCard (Top As Int, Height As Int, Title As String, Text As String) As B4XView
	Dim w As Int = Root.Width - 32dip
	Dim c As B4XView = Kit.CreateCard(Theme.Surface, Theme.Line, 14dip)
	Content.AddView(c, 16dip, Top, w, Height)
	c.AddView(Kit.CreateLabel(Title, 17, Theme.TextMain, True, "CENTER", "LEFT"), 20dip, 12dip, w - 40dip, 26dip)
	c.AddView(Kit.CreateLabel(Text, 14, Theme.TextMuted, False, "TOP", "LEFT"), 20dip, 41dip, w - 40dip, 34dip)
	Return c
End Sub

Private Sub AddChoice (Top As Int, Title As String, Text As String, Action As String, Options As List, Selected As String)
	Dim c As B4XView = NewCard(Top, 140dip, Title, Text)
	Kit.AddSegments(c, Me, Action, Options, Selected, 20dip, 80dip, c.Width - 40dip, 46dip)
End Sub

Private Sub Apply (Key As String, Value As String)
	KeepName
	Prefs.PutValue(Key, Value)
	Prefs.Load
	Sounds.Play("tap")
	Build
End Sub

Private Sub Set_Language (Value As Object)
	Apply("language", Value)
End Sub

Private Sub Set_Theme (Value As Object)
	Apply("theme", Value)
End Sub

Private Sub Set_Voice (Value As Object)
	Sounds.Hush
	Apply("voice", Value)
End Sub

Private Sub Set_Sounds (Value As Object)
	Apply("sounds", Value)
End Sub

Private Sub Ask_Reset (Value As Object)
	Kit.AskAdult(Me, "Reset_Stars", "")
End Sub

Private Sub Reset_Stars (Value As Object)
	Progress.Reset
	Kit.ShowToast(Lang.T("The stars were deleted."))
End Sub

Private Sub Go_Back (Value As Object)
	B4XPages.ClosePage(Me)
End Sub
