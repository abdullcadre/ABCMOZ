B4A=true
Group=Default Group
ModulesStructureVersion=1
Type=Class
Version=13.4
@EndOfDesignText@
Sub Class_Globals
	Private ParticleEffect As rain
	Dim MP As MediaPlayer 'should be done in Sub Process_Globals
	Dim target1 As Object
End Sub

'Initializes the object. You can add parameters to this method if needed.
Public Sub Initialize(parent As B4XView) 
	MP.Initialize2("MP")
	ParticleEffect.Initialize(parent)
	ParticleEffect.DurationMs = 4000
End Sub



Sub PlayFeedback(target As Object,SoundFile As String)
	target1=target 
	MP.Load(File.DirAssets,SoundFile)
	MP.Play
End Sub




Sub Celebrate2(target As Object,parent As B4XView,view As B4XView, loser As String)
	target1=target 
	Log(view)
	If view.IsInitialized Then	ParticleEffect.Celebrate2("+1", view) 
	If loser="loser" Then
		PlayFeedback(target,"loser.wav")
		ParticleEffect.Celebrate(ParticleEffect.MODE_DEFEAT)
	End If
	If loser="win" Then
		PlayFeedback(target,"win.wav")
		ParticleEffect.Celebrate(ParticleEffect.MODE_EXPLOSION)
	End If
End Sub


Private Sub MP_Complete
	If SubExists(target1, "mp_Complete") Then
		CallSub(target1, "mp_Complete")
	End If
End Sub