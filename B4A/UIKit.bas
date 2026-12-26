B4A=true
Group=Default Group
ModulesStructureVersion=1
Type=Class
Version=14.2
@EndOfDesignText@
'Visual parts of the app: texts, icons, buttons, cards, dialogs and messages, always with the same look.
'When a part is clicked, the sub "Action" of the object "Target" is called with "Value".
'The names of the actions need an underscore, so that the obfuscator keeps them.
Sub Class_Globals
	Private xui As XUI
	Private Sheet As B4XBitmap
	Private Cache As Map
	Private Pictures As Map
	Private StrongFont As Typeface
	Private NormalFont As Typeface
	Private CanFit As Boolean
	Private GateAnswer As Int
	Private mRoot As B4XView
	Private DialogShade As B4XView
	Private DialogBox As B4XView
	Private DialogOpen As Boolean
	Private NameField As B4XView
	Private ToastBox As B4XView
	Private ToastNumber As Int
	Public Const TITLE_HEIGHT As Int = 56dip
End Sub

Public Sub Initialize
	Sheet = xui.LoadBitmap(File.DirAssets, "icons.png")
	Cache.Initialize
	Pictures.Initialize
	StrongFont = Typeface.LoadFromAssets("fredoka-semibold.ttf")
	NormalFont = Typeface.LoadFromAssets("fredoka-regular.ttf")
	Dim ph As Phone
	CanFit = ph.SdkVersion >= 26
End Sub

'The page being shown. Dialogs and messages open over everything inside it.
Public Sub SetRoot (RootView As B4XView)
	mRoot = RootView
	mRoot.Color = Theme.Background
	DialogOpen = False
	ToastNumber = ToastNumber + 1
End Sub

'Colour behind the system bars, and dark or light icons on them.
Public Sub PaintBars
	Dim jo As JavaObject = Me
	jo.RunMethod("setBars", Array(Theme.SideBack, Theme.Dark))
End Sub

'Opening effect: Part comes in from FromX, FromY (distances) while it appears. Delay is in milliseconds.
Public Sub SlideIn (Part As B4XView, FromX As Int, FromY As Int, Delay As Int)
	Dim jo As JavaObject = Me
	jo.RunMethod("slideIn", Array(Part, FromX, FromY, Delay))
End Sub

'Opening effect of cards and dialogs: Part grows to its size with a small bounce.
Public Sub PopIn (Part As B4XView, Delay As Int)
	Dim jo As JavaObject = Me
	jo.RunMethod("popIn", Array(Part, Delay))
End Sub

Public Sub FontOf (Bold As Boolean, Size As Float) As B4XFont
	If Bold Then Return xui.CreateFont(StrongFont, Size)
	Return xui.CreateFont(NormalFont, Size)
End Sub

#Region Texts and images
'AlignV: TOP, CENTER or BOTTOM. AlignH: LEFT, CENTER or RIGHT.
Public Sub CreateLabel (Text As String, Size As Float, Color As Int, Bold As Boolean, AlignV As String, AlignH As String) As B4XView
	Dim l As Label
	l.Initialize("")
	Dim x As B4XView = l
	x.Text = Text
	x.TextColor = Color
	x.Font = FontOf(Bold, Size)
	x.SetTextAlignment(AlignV, AlignH)
	'With the large letters of Android, the text gets smaller instead of being cut. The last number is the unit, sp
	Dim biggest As Int = Size
	Dim native As JavaObject = x
	If CanFit And biggest > 9 Then native.RunMethod("setAutoSizeTextTypeUniformWithConfiguration", Array(9, biggest, 1, 2))
	Return x
End Sub

Public Sub IconBitmap (Column As Int, Row As Int, Side As Int) As B4XBitmap
	Dim key As String = Column & "_" & Row & "_" & Side
	If Cache.ContainsKey(key) = False Then
		Dim cell As B4XBitmap = Sheet.Crop(Column * 96, Row * 96, 96, 96)
		Cache.Put(key, cell.Resize(Side, Side, True))
	End If
	Return Cache.Get(key)
End Sub

Public Sub CreateIcon (Column As Int, Row As Int, Side As Int) As B4XView
	Return ShowBitmap(IconBitmap(Column, Row, Side))
End Sub

Public Sub ShowBitmap (Picture As B4XBitmap) As B4XView
	Dim iv As ImageView
	iv.Initialize("")
	Dim x As B4XView = iv
	x.SetBitmap(Picture)
	'Android would show it in its own size and cut the rest
	iv.Gravity = Gravity.FILL
	Return x
End Sub

Public Sub CreateImage (FileName As String, Side As Int) As B4XView
	Return ShowBitmap(xui.LoadBitmapResize(File.DirAssets, FileName, Side, Side, True))
End Sub

'Picture of an item, from Files. Kept in memory while the app is open.
Public Sub PictureBitmap (Name As String, Side As Int) As B4XBitmap
	Dim key As String = Name & "_" & Side
	If Pictures.ContainsKey(key) = False Then
		If Pictures.Size > 120 Then Pictures.Clear
		Pictures.Put(key, xui.LoadBitmapResize(File.DirAssets, Name & ".png", Side, Side, True))
	End If
	Return Pictures.Get(key)
End Sub

Public Sub CreatePicture (Name As String, Side As Int) As B4XView
	Return ShowBitmap(PictureBitmap(Name, Side))
End Sub

'Picture in the middle of a panel.
Public Sub AddPicture (Parent As B4XView, Name As String, Side As Int) As B4XView
	Dim x As B4XView = CreatePicture(Name, Side)
	Parent.AddView(x, (Parent.Width - Side) / 2, (Parent.Height - Side) / 2, Side, Side)
	Return x
End Sub

'Row of three stars, Full of them in gold.
Public Sub AddStars (Parent As B4XView, Full As Int, Left As Int, Top As Int, Side As Int, Gap As Int)
	For i = 0 To 2
		Dim star As B4XView = CreateIcon(Theme.IC_STAR, Theme.ROW_GREY, Side)
		If i < Full Then star = CreateIcon(Theme.IC_STAR_FULL, Theme.ROW_GOLD, Side)
		Parent.AddView(star, Left + i * (Side + Gap), Top, Side, Side)
	Next
End Sub

'Name read by TalkBack for parts that only have an icon.
Public Sub Describe (Part As B4XView, Text As String) As B4XView
	Dim jo As JavaObject = Part
	jo.RunMethod("setContentDescription", Array(Text))
	Return Part
End Sub
#End Region

#Region Cards and buttons
Public Sub CreatePanel (Color As Int) As B4XView
	Dim p As B4XView = xui.CreatePanel("")
	p.Color = Color
	Return p
End Sub

Public Sub CreateCard (Color As Int, BorderColor As Int, Radius As Int) As B4XView
	Dim p As B4XView = xui.CreatePanel("")
	p.SetColorAndBorder(Color, 1dip, BorderColor, Radius)
	Return p
End Sub

Public Sub CreateClickable (Target As Object, Action As String, Value As Object, Color As Int, PressColor As Int, BorderColor As Int, Radius As Int) As B4XView
	Dim p As B4XView = xui.CreatePanel("Part")
	Dim m As Map
	m.Initialize
	m.Put("target", Target)
	m.Put("action", Action)
	m.Put("value", Value)
	m.Put("radius", Radius)
	p.Tag = m
	SetColors(p, Color, PressColor, BorderColor)
	Return p
End Sub

'Changes the colours of a part made with CreateClickable. The part answers to the finger with PressColor.
Public Sub SetColors (Part As B4XView, Color As Int, PressColor As Int, BorderColor As Int)
	Dim m As Map = Part.Tag
	Dim radius As Int = m.Get("radius")
	Dim size As Int = 1dip
	If BorderColor = Theme.CLEAR Then size = 0
	Dim normal As ColorDrawable
	normal.Initialize2(Color, radius, size, BorderColor)
	Dim pressed As ColorDrawable
	pressed.Initialize2(PressColor, radius, size, BorderColor)
	Dim states As StateListDrawable
	states.Initialize
	states.AddState(states.State_Pressed, pressed)
	states.AddCatchAllState(normal)
	Dim native As Panel = Part
	native.Background = states
End Sub

'Style: primary, soft or outline. Icon -1 means no icon.
Public Sub CreateButton (Target As Object, Action As String, Value As Object, Text As String, Icon As Int, Style As String, Width As Int, Height As Int) As B4XView
	Dim back As Int = Theme.AccentSoft
	Dim press As Int = Theme.AccentSoftHover
	Dim border As Int = Theme.CLEAR
	Dim color As Int = Theme.Accent
	Dim row As Int = Theme.RowAccent
	Select Style
		Case "primary"
			back = Theme.PRIMARY
			press = Theme.PRIMARY_HOVER
			color = Theme.WHITE
			row = Theme.ROW_WHITE
		Case "outline"
			back = Theme.Surface
			press = Theme.SurfaceHover
			border = Theme.Line
			color = Theme.TextMain
			row = Theme.RowText
	End Select
	Dim p As B4XView = CreateClickable(Target, Action, Value, back, press, border, 8dip)
	If Icon >= 0 Then
		p.AddView(CreateIcon(Icon, row, 18dip), 14dip, (Height - 18dip) / 2, 18dip, 18dip)
		p.AddView(CreateLabel(Text, 15, color, True, "CENTER", "LEFT"), 40dip, 0, Width - 46dip, Height)
	Else
		p.AddView(CreateLabel(Text, 16, color, True, "CENTER", "CENTER"), 6dip, 0, Width - 12dip, Height)
	End If
	Return p
End Sub

Public Sub CreateIconButton (Target As Object, Action As String, Value As Object, Column As Int, Row As Int, Text As String, Side As Int) As B4XView
	Dim p As B4XView = CreateClickable(Target, Action, Value, Theme.CLEAR, Theme.SurfaceHover, Theme.CLEAR, 8dip)
	p.AddView(CreateIcon(Column, Row, 22dip), (Side - 22dip) / 2, (Side - 22dip) / 2, 22dip, 22dip)
	Return Describe(p, Text)
End Sub

'Two or more options side by side in the same box. Options is a list of Array As String(value, text, icon).
Public Sub AddSegments (Parent As B4XView, Target As Object, Action As String, Options As List, Selected As String, Left As Int, Top As Int, Width As Int, Height As Int)
	Dim box As B4XView = CreateCard(Theme.SurfaceSoft, Theme.Line, 10dip)
	Parent.AddView(box, Left, Top, Width, Height)
	Dim itemWidth As Int = (Width - 8dip) / Options.Size
	For i = 0 To Options.Size - 1
		Dim item() As String = Options.Get(i)
		Dim active As Boolean = (item(0) = Selected)
		Dim back As Int = Theme.SurfaceSoft
		Dim color As Int = Theme.TextMuted
		Dim row As Int = Theme.ROW_GREY
		If active Then
			back = Theme.AccentSoft
			color = Theme.Accent
			row = Theme.RowAccent
		End If
		Dim p As B4XView = CreateClickable(Target, Action, item(0), back, Theme.SurfaceHover, Theme.CLEAR, 7dip)
		Dim icon As Int = item(2)
		If icon >= 0 Then
			p.AddView(CreateIcon(icon, row, 18dip), 10dip, (Height - 26dip) / 2, 18dip, 18dip)
			p.AddView(CreateLabel(item(1), 13, color, True, "CENTER", "LEFT"), 34dip, 0, itemWidth - 36dip, Height - 8dip)
		Else
			p.AddView(CreateLabel(item(1), IIf(Options.Size > 3, 12, 13), color, True, "CENTER", "CENTER"), 1dip, 0, itemWidth - 2dip, Height - 8dip)
		End If
		box.AddView(p, 4dip + i * itemWidth, 4dip, itemWidth, Height - 8dip)
	Next
End Sub

'Title bar with the back button. Returns the area below it.
Public Sub CreatePage (Target As Object, Title As String) As B4XView
	mRoot.RemoveAllViews
	Dim bar As B4XView = CreatePanel(Theme.SideBack)
	mRoot.AddView(bar, 0, 0, mRoot.Width, TITLE_HEIGHT)
	bar.AddView(CreatePanel(Theme.Line), 0, TITLE_HEIGHT - 1dip, mRoot.Width, 1dip)
	bar.AddView(CreateIconButton(Target, "Go_Back", "", Theme.IC_BACK, Theme.RowText, Lang.T("Back"), 48dip), 4dip, 4dip, 48dip, 48dip)
	bar.AddView(CreateLabel(Title, 17, Theme.TextMain, True, "CENTER", "LEFT"), 60dip, 0, mRoot.Width - 190dip, TITLE_HEIGHT - 1dip)
	Dim body As B4XView = CreatePanel(Theme.CLEAR)
	mRoot.AddView(body, 0, TITLE_HEIGHT, mRoot.Width, mRoot.Height - TITLE_HEIGHT)
	Return body
End Sub

'Area with vertical scrolling that fills Parent. Returns the panel that receives the content.
Public Sub AddScroll (Parent As B4XView, ContentHeight As Int) As B4XView
	Dim sv As ScrollView
	sv.Initialize(ContentHeight)
	Parent.AddView(sv, 0, 0, Parent.Width, Parent.Height)
	Dim x As B4XView = sv.Panel
	x.Color = Theme.CLEAR
	Return x
End Sub

Public Sub OpenLink (Url As String)
	Try
		Dim i As Intent
		i.Initialize(i.ACTION_VIEW, Url)
		StartActivity(i)
	Catch
		Log(LastException)
		ShowToast(Lang.T("There is no app to open this."))
	End Try
End Sub

Private Sub Part_Click
	Dim p As B4XView = Sender
	Dim m As Map = p.Tag
	CallSub2(m.Get("target"), m.Get("action"), m.Get("value"))
End Sub
#End Region

#Region Dialogs and messages
Public Sub OpenDialog (Width As Int, Height As Int) As B4XView
	CloseDialog
	DialogShade = CreateClickable(Me, "Ignore_Click", "", Theme.SHADE, Theme.SHADE, Theme.CLEAR, 0)
	mRoot.AddView(DialogShade, 0, 0, mRoot.Width, mRoot.Height)
	DialogBox = CreateCard(Theme.Surface, Theme.Line, 16dip)
	Dim left As Int = (mRoot.Width - Width) / 2
	Dim top As Int = (mRoot.Height - Height) / 2
	mRoot.AddView(DialogBox, left, top, Width, Height)
	SlideIn(DialogShade, 0, 0, 0)
	PopIn(DialogBox, 0)
	DialogOpen = True
	Return DialogBox
End Sub

'True if there was a dialog to close.
Public Sub CloseDialog As Boolean
	If DialogOpen = False Then Return False
	DialogOpen = False
	DialogBox.RemoveViewFromParent
	DialogShade.RemoveViewFromParent
	Return True
End Sub

Public Sub Ignore_Click (Value As Object)
End Sub

'Question with two answers and, when OptionText is not empty, a tick box.
'Calls Action of Target with a map: yes, ticked, value.
Public Sub Ask (Icon As Int, Title As String, Text As String, YesText As String, NoText As String, OptionText As String, Target As Object, Action As String, Value As Object)
	Dim w As Int = Min(440dip, mRoot.Width - 32dip)
	Dim extra As Int = 0
	If OptionText <> "" Then extra = 48dip
	Dim box As B4XView = OpenDialog(w, 206dip + extra)
	box.AddView(CreateIcon(Icon, Theme.RowAccent, 26dip), 24dip, 24dip, 26dip, 26dip)
	box.AddView(CreateLabel(Title, 17, Theme.TextMain, True, "CENTER", "LEFT"), 62dip, 14dip, w - 84dip, 46dip)
	box.AddView(CreateLabel(Text, 14, Theme.TextMuted, False, "TOP", "LEFT"), 24dip, 66dip, w - 48dip, 62dip)
	Dim choice As Map
	choice.Initialize
	choice.Put("target", Target)
	choice.Put("action", Action)
	choice.Put("value", Value)
	choice.Put("ticked", False)
	If OptionText <> "" Then
		Dim option As B4XView = CreateClickable(Me, "Toggle_Option", choice, Theme.Surface, Theme.SurfaceSoft, Theme.CLEAR, 8dip)
		box.AddView(option, 16dip, 130dip, w - 32dip, 48dip)
		Dim mark As B4XView = CreateIcon(Theme.IC_CHECKED, Theme.RowAccent, 22dip)
		option.AddView(mark, 8dip, 13dip, 22dip, 22dip)
		mark.Visible = False
		Dim empty As B4XView = CreateIcon(Theme.IC_SQUARE, Theme.ROW_GREY, 22dip)
		option.AddView(empty, 8dip, 13dip, 22dip, 22dip)
		option.AddView(CreateLabel(OptionText, 14, Theme.TextMain, False, "CENTER", "LEFT"), 40dip, 0, w - 80dip, 48dip)
		choice.Put("ticked_icon", mark)
		choice.Put("empty_icon", empty)
	End If
	Dim half As Int = (w - 58dip) / 2
	box.AddView(CreateButton(Me, "Answer_No", choice, NoText, -1, "outline", half, 44dip), 24dip, 142dip + extra, half, 44dip)
	box.AddView(CreateButton(Me, "Answer_Yes", choice, YesText, -1, "primary", half, 44dip), 34dip + half, 142dip + extra, half, 44dip)
End Sub

Private Sub Toggle_Option (Choice As Object)
	Dim m As Map = Choice
	Dim on As Boolean = Not(m.Get("ticked"))
	m.Put("ticked", on)
	Dim ticked As B4XView = m.Get("ticked_icon")
	Dim empty As B4XView = m.Get("empty_icon")
	ticked.Visible = on
	empty.Visible = Not(on)
End Sub

Private Sub Answer_Yes (Choice As Object)
	SendAnswer(Choice, True)
End Sub

Private Sub Answer_No (Choice As Object)
	SendAnswer(Choice, False)
End Sub

'Choice stays As Object: CallSub2 does not unwrap a variable declared As Map, and the other side could not read it.
Private Sub SendAnswer (Choice As Object, Yes As Boolean)
	CloseDialog
	Dim m As Map = Choice
	m.Put("yes", Yes)
	CallSub2(m.Get("target"), m.Get("action"), Choice)
End Sub

'Asks for the name of the child, which is only written on the certificates. It can stay empty.
'Calls Action of Target with Value when the dialog closes, with or without a name.
Public Sub AskName (Target As Object, Action As String, Value As Object)
	Dim w As Int = Min(400dip, mRoot.Width - 32dip)
	Dim box As B4XView = OpenDialog(w, 262dip)
	box.Top = Min(box.Top, 72dip) 'above the keyboard
	box.AddView(CreateIcon(Theme.IC_AWARD, Theme.RowAccent, 26dip), 24dip, 24dip, 26dip, 26dip)
	box.AddView(CreateLabel(Lang.T("What is your name?"), 19, Theme.TextMain, True, "CENTER", "LEFT"), 62dip, 14dip, w - 84dip, 46dip)
	box.AddView(CreateLabel(Lang.T("It is optional. The name is only used in the certificates and stays on this device."), 14, Theme.TextMuted, False, "TOP", "LEFT"), 24dip, 66dip, w - 48dip, 56dip)
	NameField = CreateNameField
	box.AddView(NameField, 24dip, 126dip, w - 48dip, 50dip)
	NameField.SetColorAndBorder(Theme.SurfaceSoft, 1dip, Theme.Line, 10dip)
	Dim choice As Map
	choice.Initialize
	choice.Put("target", Target)
	choice.Put("action", Action)
	choice.Put("value", Value)
	Dim half As Int = (w - 58dip) / 2
	box.AddView(CreateButton(Me, "Name_Skip", choice, Lang.T("Not now"), -1, "outline", half, 48dip), 24dip, 194dip, half, 48dip)
	box.AddView(CreateButton(Me, "Name_Save", choice, Lang.T("Save"), -1, "primary", half, 48dip), 34dip + half, 194dip, half, 48dip)
End Sub

'Text box with the name that is already saved. The colours are set after it is added.
Public Sub CreateNameField As B4XView
	Dim edit As EditText
	edit.Initialize("")
	edit.SingleLine = True
	edit.Padding = Array As Int(14dip, 0, 14dip, 0)
	Dim x As B4XView = edit
	x.Text = Prefs.GetValue("name", "")
	x.TextColor = Theme.TextMain
	x.Font = FontOf(False, 17)
	Return Describe(x, Lang.T("Name"))
End Sub

Private Sub Name_Save (Choice As Object)
	Prefs.PutValue("name", NameField.Text.Trim)
	CloseName(Choice)
End Sub

Private Sub Name_Skip (Choice As Object)
	CloseName(Choice)
End Sub

Private Sub CloseName (Choice As Object)
	Dim jo As JavaObject = Me
	jo.RunMethod("hideKeyboard", Null)
	CloseDialog
	Dim m As Map = Choice
	CallSub2(m.Get("target"), m.Get("action"), m.Get("value"))
End Sub

'Question that only a grown-up answers, before a certificate is shared or the stars are deleted.
'Calls Action of Target with Value when the answer is right.
Public Sub AskAdult (Target As Object, Action As String, Value As Object)
	Dim a As Int = Rnd(6, 10)
	Dim b As Int = Rnd(6, 10)
	GateAnswer = a * b
	Dim w As Int = Min(400dip, mRoot.Width - 32dip)
	Dim box As B4XView = OpenDialog(w, 268dip)
	box.AddView(CreateIcon(Theme.IC_ADULT, Theme.RowAccent, 26dip), 24dip, 24dip, 26dip, 26dip)
	box.AddView(CreateLabel(Lang.T("For grown-ups"), 18, Theme.TextMain, True, "CENTER", "LEFT"), 62dip, 14dip, w - 120dip, 46dip)
	box.AddView(CreateIconButton(Me, "Gate_Close", "", Theme.IC_CLOSE, Theme.RowText, Lang.T("Close"), 48dip), w - 58dip, 12dip, 48dip, 48dip)
	box.AddView(CreateLabel(Lang.F("To continue, answer: {1}", a & " × " & b & " = ?"), 17, Theme.TextMain, False, "CENTER", "LEFT"), 24dip, 64dip, w - 48dip, 48dip)
	Dim answers As List
	answers.Initialize
	answers.AddAll(Array As Int(GateAnswer, GateAnswer + a, GateAnswer - b, GateAnswer + 10, GateAnswer - 9, GateAnswer + 2))
	LearnItems.Shuffle(answers)
	Dim bw As Int = (w - 72dip) / 3
	For i = 0 To answers.Size - 1
		Dim m As Map
		m.Initialize
		m.Put("target", Target)
		m.Put("action", Action)
		m.Put("value", Value)
		m.Put("answer", answers.Get(i))
		box.AddView(CreateButton(Me, "Gate_Answer", m, answers.Get(i), -1, "outline", bw, 56dip), 24dip + (i Mod 3) * (bw + 12dip), 122dip + Floor(i / 3) * 66dip, bw, 56dip)
	Next
End Sub

Private Sub Gate_Close (Value As Object)
	CloseDialog
End Sub

Private Sub Gate_Answer (Choice As Object)
	CloseDialog
	Dim m As Map = Choice
	Dim answer As Int = m.Get("answer")
	If answer = GateAnswer Then
		CallSub2(m.Get("target"), m.Get("action"), m.Get("value"))
	Else
		ShowToast(Lang.T("Wrong answer. Ask a grown-up for help."))
	End If
End Sub

'Stars and praise over the title bar for two seconds, while the next level is already being played.
Public Sub ShowPraise (Stars As Int, Text As String)
	Dim w As Int = Min(340dip, mRoot.Width - 72dip)
	Dim h As Int = TITLE_HEIGHT - 8dip
	Dim box As B4XView = CreateCard(Theme.GoodSoft, Theme.GOOD, h / 2)
	mRoot.AddView(box, mRoot.Width - w - 12dip, 4dip, w, h)
	AddStars(box, Stars, 16dip, (h - 24dip) / 2, 24dip, 3dip)
	box.AddView(CreateLabel(Text, 17, Theme.TextMain, True, "CENTER", "LEFT"), 104dip, 0, w - 116dip, h)
	SlideIn(box, 0, -h, 0)
	Sleep(2200)
	'the page may have been drawn again meanwhile, which already removed it
	If box.Parent.IsInitialized Then box.RemoveViewFromParent
End Sub

'Short message at the bottom, which goes away by itself.
Public Sub ShowToast (Text As String)
	If ToastBox.IsInitialized Then
		If ToastBox.Parent.IsInitialized Then ToastBox.RemoveViewFromParent
	End If
	Dim w As Int = Min(520dip, mRoot.Width - 40dip)
	Dim h As Int = 50dip
	If Text.Length > 44 Then h = 66dip
	ToastBox = CreateCard(Theme.TOAST, Theme.TOAST, 12dip)
	ToastBox.AddView(CreateLabel(Text, 14, Theme.WHITE, False, "CENTER", "LEFT"), 18dip, 4dip, w - 36dip, h - 8dip)
	Dim left As Int = (mRoot.Width - w) / 2
	Dim top As Int = mRoot.Height - h - 84dip
	mRoot.AddView(ToastBox, left, top, w, h)
	ToastNumber = ToastNumber + 1
	Dim mine As Int = ToastNumber
	Dim duration As Int = 3000
	If Text.Length > 44 Then duration = 6000
	Sleep(duration)
	If mine <> ToastNumber Then Return
	ToastBox.Visible = False
End Sub
#End Region

#If JAVA
//Android moves and fades the views by itself, without drawing them again, so the effects are smooth.
public void slideIn(android.view.View v, int fromX, int fromY, int delay) {
	v.setAlpha(0f);
	v.setTranslationX(fromX);
	v.setTranslationY(fromY);
	v.animate().alpha(1f).translationX(0f).translationY(0f).setStartDelay(delay).setDuration(280)
		.setInterpolator(new android.view.animation.DecelerateInterpolator(2f)).start();
}

public void popIn(android.view.View v, int delay) {
	v.setAlpha(0f);
	v.setScaleX(0.8f);
	v.setScaleY(0.8f);
	v.animate().alpha(1f).scaleX(1f).scaleY(1f).setStartDelay(delay).setDuration(320)
		.setInterpolator(new android.view.animation.OvershootInterpolator(1.4f)).start();
}

public void hideKeyboard() {
	android.app.Activity a = getActivityBA().activity;
	android.view.inputmethod.InputMethodManager m = (android.view.inputmethod.InputMethodManager) a.getSystemService(android.content.Context.INPUT_METHOD_SERVICE);
	m.hideSoftInputFromWindow(a.getWindow().getDecorView().getWindowToken(), 0);
}

public void setBars(int color, boolean dark) {
	android.view.Window w = getActivityBA().activity.getWindow();
	w.getDecorView().setBackgroundColor(color);
	int light = android.view.View.SYSTEM_UI_FLAG_LIGHT_STATUS_BAR | android.view.View.SYSTEM_UI_FLAG_LIGHT_NAVIGATION_BAR;
	int now = w.getDecorView().getSystemUiVisibility();
	w.getDecorView().setSystemUiVisibility(dark ? now & ~light : now | light);
}
#End If
