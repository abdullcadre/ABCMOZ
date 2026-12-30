B4A=true
Group=Default Group
ModulesStructureVersion=1
Type=Class
Version=14.2
@EndOfDesignText@
'Shares a challenge as a video: the challenge or, after it was found, the answer.
'The name of the child is never in the video or in the text.
Sub Class_Globals
	Private Root As B4XView
	Private xui As XUI
	Private Main1 As B4XMainPage
	Private Kit As UIKit
	Private Provider As FileProvider
	Private GameId As String
	Private Level As Int
	Private Seed As Int
	Private Found As Boolean
	Private Mode As String 'challenge or answer
	Private Preview As B4XView
	Private Poster As Object
	Private Clock As Timer
	Private Showing As Boolean
	Private Elapsed As Int
	Private LastTick As Long
	Private Making As Boolean
	Private VideoName As String
	Private BarFill As B4XView
	Private BarWidth As Int
	Private lblPercent As B4XView
End Sub

Public Sub Initialize As Object
	Return Me
End Sub

'Called before the page is shown.
Public Sub Prepare (NewGameId As String, NewLevel As Int, NewSeed As Int, WasFound As Boolean)
	GameId = NewGameId
	Level = NewLevel
	Seed = NewSeed
	Found = WasFound
	Mode = "challenge"
End Sub

Private Sub B4XPage_Created (Root1 As B4XView)
	Root = Root1
	Main1 = B4XPages.MainPage
	Kit = Main1.Kit
	Provider.Initialize
	Clock.Initialize("Clock", 33)
End Sub

Private Sub B4XPage_Appear
	Showing = True
	DrawPage
End Sub

Private Sub B4XPage_Disappear
	Showing = False
	Clock.Enabled = False
	StopVideo
End Sub

'The video goes on being made while the app is behind another; it is shared when the app comes back.
Private Sub B4XPage_Background
	Clock.Enabled = False
End Sub

Private Sub B4XPage_Foreground
	If Showing = False Then Return
	LastTick = DateTime.Now
	Clock.Enabled = True
End Sub

'The back key stops the video before leaving the page.
Private Sub B4XPage_CloseRequest As ResumableSub
	If Making Then
		Cancel_Video("")
		Return False
	End If
	Return True
End Sub

Private Sub DrawPage
	Kit.SetRoot(Root)
	Kit.PaintBars
	Dim act As Activity = B4XPages.GetNativeParent(Me)
	act.Color = Theme.SideBack
	Dim host As B4XView = Kit.CreatePage(Me, Lang.T("Share"))
	Dim w As Int = host.Width - 32dip
	Dim options As List
	options.Initialize
	options.Add(Array As String("challenge", Lang.T("Challenge"), Theme.IC_SEARCH))
	options.Add(Array As String("answer", Lang.T("Answer"), IIf(Found, Theme.IC_OK, Theme.IC_LOCK)))
	Kit.AddSegments(host, Me, "Choose_Mode", options, Mode, 16dip, 10dip, w, 48dip)

	'the preview has the shape of the video, 9 x 16
	Dim top As Int = 68dip
	Dim buttonsTop As Int = host.Height - 130dip
	Dim ph As Int = Min(buttonsTop - top - 10dip, w * 16 / 9)
	Dim pw As Int = ph * 9 / 16
	Dim frame As B4XView = Kit.CreateCard(Theme.Surface, Theme.Line, 0)
	host.AddView(frame, (host.Width - pw) / 2 - 1dip, top + (buttonsTop - top - 10dip - ph) / 2 - 1dip, pw + 2dip, ph + 2dip)
	Preview = Kit.CreatePanel(Theme.CLEAR)
	frame.AddView(Preview, 1dip, 1dip, pw, ph)
	Poster = CreatePoster
	ChallengeVideo.ShowIn(Preview, Poster)

	host.AddView(Kit.CreateButton(Me, "Make_Video", "", Lang.T("Share video"), Theme.IC_SHARE, "primary", w, 56dip), 16dip, buttonsTop, w, 56dip)
	host.AddView(Kit.CreateButton(Me, "Copy_Text", "", Lang.T("Copy text"), -1, "outline", w, 48dip), 16dip, buttonsTop + 66dip, w, 48dip)
	Elapsed = 0
	LastTick = DateTime.Now
	Clock.Enabled = True
End Sub

'Always in the light colours, so that every video has the same look.
Private Sub CreatePoster As Object
	Dim scene As Object = ChallengeScene.Create(GameId, Level, Seed, False)
	Dim text As String = ChallengeScene.QuestionOf(GameId, Level)
	If Mode = "answer" Then text = Lang.F("It was number {1}!", ChallengeScene.LabelOf(scene, ChallengeScene.AnswerOf(scene)))
	Dim logo As B4XBitmap = xui.LoadBitmapResize(File.DirAssets, "abcmoz.png", 192, 192, True)
	Return ChallengeVideo.CreatePoster(scene, TitleOfVideo, text, Lang.T("Game available on Google Play"), logo, Mode = "answer")
End Sub

'Before the child finds it, the video only has the question.
Private Sub TitleOfVideo As String
	If Mode = "answer" Then Return Lang.T("Did you find it too?")
	If Found Then Return Lang.T("I found it! Now it is your turn.")
	Return ""
End Sub

Private Sub TextToShare As String
	Dim s As String = ChallengeScene.QuestionOf(GameId, Level)
	If TitleOfVideo <> "" Then s = TitleOfVideo & CRLF & s
	Return s & CRLF & CRLF & "ABCMOZ. " & Lang.T("Game available on Google Play") & ":" & CRLF & Theme.STORE_PAGE
End Sub

Private Sub Choose_Mode (Value As Object)
	If Making Or Value = Mode Then Return
	If Value = "answer" And Found = False Then
		Sounds.Play("bad")
		Kit.ShowToast(Lang.T("Find the answer first."))
		Return
	End If
	Sounds.Play("tap")
	Mode = Value
	'delayed, so that the button ends its click before the page is drawn again
	CallSubDelayed(Me, "Draw_Again")
End Sub

Private Sub Draw_Again
	DrawPage
End Sub

Private Sub Clock_Tick
	Dim now As Long = DateTime.Now
	Elapsed = Elapsed + Max(0, Min(100, now - LastTick))
	LastTick = now
	If Making Then
		FollowVideo
	Else
		ChallengeVideo.SetTime(Preview, Poster, Elapsed)
	End If
End Sub

Private Sub Copy_Text (Value As Object)
	ChallengeVideo.CopyText(TextToShare)
	Kit.ShowToast(Lang.T("Text copied."))
End Sub

#Region Video
Private Sub Make_Video (Value As Object)
	If Making Then Return
	Sounds.Play("tap")
	Try
		'only the last file is kept
		For Each old As String In File.ListFiles(Provider.SharedFolder)
			File.Delete(Provider.SharedFolder, old)
		Next
	Catch
		Log(LastException)
	End Try
	VideoName = "abcmoz_" & GameId & "_" & DateTime.Now & ".mp4"
	Making = True
	OpenProgress
	ChallengeVideo.Start(CreatePoster, File.Combine(Provider.SharedFolder, VideoName))
End Sub

Private Sub OpenProgress
	Dim w As Int = Min(360dip, Root.Width - 40dip)
	Dim box As B4XView = Kit.OpenDialog(w, 186dip)
	box.AddView(Kit.CreateLabel(Lang.T("Making the video..."), 19, Theme.TextMain, True, "CENTER", "LEFT"), 24dip, 18dip, w - 118dip, 36dip)
	lblPercent = Kit.CreateLabel("0%", 17, Theme.Accent, True, "CENTER", "RIGHT")
	box.AddView(lblPercent, w - 94dip, 18dip, 70dip, 36dip)
	BarWidth = w - 48dip
	box.AddView(Kit.CreateCard(Theme.Line, Theme.Line, 5dip), 24dip, 70dip, BarWidth, 10dip)
	BarFill = Kit.CreateCard(Theme.PRIMARY, Theme.PRIMARY, 5dip)
	box.AddView(BarFill, 24dip, 70dip, 10dip, 10dip)
	box.AddView(Kit.CreateButton(Me, "Cancel_Video", "", Lang.T("Cancel"), -1, "outline", BarWidth, 48dip), 24dip, 112dip, BarWidth, 48dip)
End Sub

Private Sub FollowVideo
	Dim state As Int = ChallengeVideo.State
	If state = ChallengeVideo.STATE_WORKING Then
		Dim percent As Int = ChallengeVideo.Percent
		lblPercent.Text = percent & "%"
		BarFill.Width = Max(10dip, BarWidth * percent / 100)
		Return
	End If
	Making = False
	Kit.CloseDialog
	If state = ChallengeVideo.STATE_DONE Then
		SendVideo
	Else If state = ChallengeVideo.STATE_FAILED Then
		Kit.ShowToast(Lang.T("This phone could not make the video. Free some space and try again."))
	End If
End Sub

Private Sub Cancel_Video (Value As Object)
	StopVideo
	Kit.CloseDialog
End Sub

Private Sub StopVideo
	If Making = False Then Return
	Making = False
	ChallengeVideo.Cancel
End Sub

Private Sub SendVideo
	Try
		Dim in1 As Intent
		in1.Initialize(in1.ACTION_SEND, "")
		in1.SetType("video/mp4")
		in1.PutExtra("android.intent.extra.STREAM", Provider.GetFileUri(VideoName))
		in1.PutExtra("android.intent.extra.TEXT", TextToShare)
		in1.Flags = 1 'FLAG_GRANT_READ_URI_PERMISSION
		StartActivity(in1)
	Catch
		Log(LastException)
		Kit.ShowToast(Lang.T("There is no app to open this."))
	End Try
End Sub
#End Region

Private Sub Go_Back (Value As Object)
	B4XPages.ClosePage(Me)
End Sub
