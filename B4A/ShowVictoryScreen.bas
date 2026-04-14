B4A=true
Group=Default Group
ModulesStructureVersion=1
Type=Class
Version=13.4
@EndOfDesignText@
Sub Class_Globals
	Private Root As B4XView 'ignore
	Private xui As XUI 'ignore 
	Dim category As String
	Private ImageView1 As ImageView
	Dim ParticleEffect As AC_VisualEffects
	Private Button1share As Button
	Private Button1saveCer As Button
	Dim FileName As String = "cert.png"
	Public Provider As FileProvider
End Sub

'You can add more parameters here.
Public Sub Initialize As Object
	Return Me
End Sub

'This event will be called once, before the page becomes visible.
Private Sub B4XPage_Created (Root1 As B4XView) 
	Root = Root1 
	Root.RemoveAllViews
	Root.LoadLayout("parabens")  
	ParticleEffect.Initialize(Root)
	Provider.Initialize
End Sub


Private Sub B4XPage_Appear 
	Utils.AdjustImageView(ImageView1,Utils.GerarCertificado(category))
	ParticleEffect.Celebrate(ParticleEffect.MODE_RAIN)
	FileName=category&".png"
End Sub
'You can see the list of page related events in the B4XPagesManager object. The event name is B4XPage.

Private Sub ImageView1back_Click
	Utils.PlayFeedback(Me,"click.wav")
	B4XPages.ShowPage("home")
	B4XPages.ClosePage(Me)
End Sub

Private Sub Button1saveCer_Click
	Utils.PlayFeedback(Me,"click.wav") 
End Sub 

Private Sub Button1share_Click
	Utils.PlayFeedback(Me, "click.wav") 
	
	Dim Out As OutputStream
	Out = File.OpenOutput(Provider.SharedFolder, FileName, False)
	Utils.GerarCertificado(category).WriteToStream(Out, 100, "PNG")
	Out.Close 
	' --- Construção da Mensagem Personalizada ---
	Dim ApplicationLabel As String = Application.LabelName
	Dim PackageName As String = Application.PackageName
	Dim PlayStoreUrl As String = "https://play.google.com/store/apps/details?id=" & PackageName 
	' Usamos CRLF para quebrar linhas e tornar o texto legível no WhatsApp/Telegram
	Dim ShareMessage As String
	ShareMessage = "Confira o meu certificado que consegui " & Utils.GetTextoCategoria(category) & " no jogo " & ApplicationLabel & "!" & CRLF & CRLF & _
	               "Baixe o jogo, aprenda e conquiste seu certificado também:" & CRLF & _
	               PlayStoreUrl
	
	Dim in As Intent
	in.Initialize(in.ACTION_SEND, "")
	in.SetType("image/png")
	
	' Adiciona a Imagem e o Texto
	in.PutExtra("android.intent.extra.TITLE", "Certificado de Conquista")
	in.PutExtra("android.intent.extra.STREAM", Provider.GetFileUri(FileName))
	in.PutExtra("android.intent.extra.TEXT", ShareMessage) 
	in.Flags = 1 ' FLAG_GRANT_READ_URI_PERMISSION 
	' Uso do JavaObject para evitar o erro de "Unknown member: createchooser"
	Dim jo As JavaObject
	Dim chooser As Intent = jo.InitializeStatic("android.content.Intent").RunMethod("createChooser", Array(in, "Partilhar Certificado"))
	StartActivity(chooser)
End Sub