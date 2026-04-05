B4A=true
Group=Default Group
ModulesStructureVersion=1
Type=Class
Version=13.4
@EndOfDesignText@
Sub Class_Globals
	Private Root As B4XView 'ignore
	Private xui As XUI 'ignore
	Private CustomListView1 As CustomListView
	Private ImageView2 As ImageView
'	Private B4XImageView1 As B4XImageView
	Private ImageView1 As ImageView
	Private Label4 As Label
	Private Label5 As Label
	Private Label6 As Label
	Private Panel1 As Panel
	Private Panel2 As Panel
	Private Panel3 As Panel
	Private imgV2 As ImageView
	Private imgV1 As ImageView
	Private imgV3 As ImageView
	Private ImageView3 As ImageView
'	Private Activity As Activity
	Private Label1 As Label
	Private Label2 As Label
	Private Label3 As Label
	Public letra As String=""
	Private ASDraw1 As ASDraw
	
	Private recognizer As TextRecognizer
'	Private ImageView1logo As ImageView
'	Private ImageView1teste As ImageView 
	Dim Rain As rain
	Dim mp As MediaPlayer
	Private Label1Instruoces As Label
'	Private ImageView5Pontos As ImageView
	Private Label1pontos As B4XView
	Dim pontos As Int=0
	Private ImageView1back As ImageView
End Sub

'You can add more parameters here.
Public Sub Initialize As Object
	Return Me
End Sub
 
'This event will be called once, before the page becomes visible.
Private Sub B4XPage_Created (Root1 As B4XView)
	Root = Root1
	recognizer.Initialize
	Rain.Initialize(Root)
	Rain.DurationMs = 4000 ' 4 segundos de festa
	Dim mp As MediaPlayer 'should be done in Sub Process_Globals
	mp.Initialize2("MP")
End Sub


Sub openGame	
	Root.RemoveAllViews	
	Root.LoadLayout("draw")
End Sub
Sub parabsn
	Root.RemoveAllViews
	Root.LoadLayout("parabens")
End Sub

Private Sub B4XPage_Appear
	Utils.SetStatusNavBarColor(0xff4AB5FD,0xff237843)
	Utils.SetSystemBarsMode("light")
	Utils.SetSystemBarsMode("lightnav") 
	If ASDraw1.IsInitialized Then
		ASDraw1.Clear
	ASDraw1.StrokeWidth=8dip
	ASDraw1.setText(letra.ToUpperCase &" " &letra.ToLowerCase)
	Rain.ColorizeText(Label1Instruoces, "Siga os pontinhos e aprenda a escrever a letra "&letra) 
	End If
	
End Sub
 
Private Sub bottommenu_Click
	Dim clickedView As B4XView = Sender
	Dim viewTag As String = clickedView.Tag
	Log("Clicked view with Tag: " & viewTag)
	Dim mp As MediaPlayer 'should be done in Sub Process_Globals
	mp.Initialize2("MP")
	mp.Load(File.DirAssets, "click.wav")
	mp.Play 
	Select viewTag
		Case "pronto"
			Log(viewTag) 
			ASDraw1.l.Visible=True 
			Dim score As Double = recognizer.Compare(ASDraw1.l,ASDraw1.ImageComplete) 
			If score > 0.5 Then 
				mp.Load(File.DirAssets, "win.wav") 
				Rain.Celebrate(Rain.MODE_EXPLOSION)  
				Rain.Celebrate2("+1", Label1pontos)
				pontos=pontos+1 
				Label1pontos.TextSize=0
				Label1pontos.SetTextSizeAnimated(3000,15) 
				Label1pontos.Text=pontos
				Log(GetNextLetter(letra))  
				mp.Play
				
				If GetNextLetter(letra)="FINISHED" Then
					Log("FIM DA MISSAO")
					parabsn
					Rain.Celebrate(Rain.MODE_RAIN)
					Rain.Celebrate(Rain.MODE_RAIN)
					Rain.Celebrate(Rain.MODE_RAIN)
'					Rain.Celebrate2("+1", Label1pontos)
					Return
				End If
				
				letra=GetNextLetter(letra)
				ASDraw1.Clear
				ASDraw1.StrokeWidth=8dip
				ASDraw1.setText(letra.ToUpperCase &" " &letra.ToLowerCase)
				B4XPages.GetPage("grelhaLetras").As(GrelhaDeLetras).UnlockLetter1(letra)
				
				Else 
				mp.Load(File.DirAssets, "loser.wav")
				mp.Play
				Rain.Celebrate(Rain.MODE_DEFEAT) 
			End If 
'			mp.Play 
		Case "clear"
			Log(viewTag)
			ASDraw1.Clear
	End Select
End Sub
 
 
Public Sub GetNextLetter(Current As String) As String
	' Proteção contra strings vazias ou nulas
	If Current = "" Then Return "A"
	
	' Pega o primeiro caractere (garante que estamos tratando a letra correta)
	Dim firstLetter As String = Current.SubString2(0, 1)
	Dim code As Int = Asc(firstLetter)
	
	Select Case code
		Case 90 ' Z -> FIM DA MISSÃO (Maiúsculas)
			Return "FINISHED"
			
		Case 122 ' z -> FIM DA MISSÃO (Caso use minúsculas em algum momento)
			Return "FINISHED"
			
		Case Else
			' Segue para a próxima letra na tabela ASCII
			Return Chr(code + 1)
	End Select
End Sub

Private Sub ImageView1back_Click
	B4XPages.ClosePage(Me)
	Dim mp As MediaPlayer 'should be done in Sub Process_Globals
	mp.Initialize2("MP")
	mp.Load(File.DirAssets, "click.wav")
	mp.Play
End Sub

Private Sub ImageView2_Click
	Dim mp As MediaPlayer 'should be done in Sub Process_Globals
	mp.Initialize2("MP")
	mp.Load(File.DirAssets, "click.wav")
	mp.Play
End Sub