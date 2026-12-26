B4A=true
Group=Default Group
ModulesStructureVersion=1
Type=Class
Version=14.2
@EndOfDesignText@
'Talking parrot: listens to the child and repeats with a funny voice.
'The voice stays in the memory of the phone while it is repeated. It is never saved or sent.
Sub Class_Globals
	Private Root As B4XView
	Private Main1 As B4XMainPage
	Private Kit As UIKit
	Private Shell As GameShell
	Private rp As RuntimePermissions
	Private Native As JavaObject
	Private Parrot As B4XView
	Private Side As Int
	Private ParrotLeft, ParrotTop As Int
	Private lblState As B4XView
	Private Voice As Int = 1
	Private Listening As Boolean
	Private Showing As Boolean
	Private VoiceBar As B4XView
End Sub

Public Sub Initialize As Object
	Return Me
End Sub

Private Sub B4XPage_Created (Root1 As B4XView)
	Root = Root1
	Main1 = B4XPages.MainPage
	Kit = Main1.Kit
	Shell.Initialize(Me)
	Native = Me
End Sub

Private Sub B4XPage_Appear
	Showing = True
	Start_Level
End Sub

Private Sub B4XPage_Disappear
	Showing = False
	StopListening
End Sub

Private Sub B4XPage_Background
	StopListening
End Sub

Private Sub B4XPage_Foreground
	If Showing Then ShowState("ask")
End Sub

Public Sub Start_Level
	Shell.Start(Root, 0)
	Dim body As B4XView = Shell.Body
	Side = Min(body.Width * 0.72, (body.Height - 260dip) * 0.76)
	ParrotLeft = (body.Width - Side) / 2
	ParrotTop = Side * 0.16
	Dim circle As B4XView = Kit.CreateCard(Theme.AccentSoft, Theme.AccentSoft, Side * 0.6)
	body.AddView(circle, (body.Width - Side * 1.2) / 2, ParrotTop - Side * 0.1, Side * 1.2, Side * 1.2)
	Parrot = Kit.CreatePicture("parrot", Side)
	body.AddView(Parrot, ParrotLeft, ParrotTop, Side, Side)
	lblState = Kit.CreateLabel("", 21, Theme.TextMain, True, "CENTER", "CENTER")
	body.AddView(lblState, 24dip, ParrotTop + Side * 1.14, body.Width - 48dip, 60dip)
	VoiceBar = Kit.CreatePanel(Theme.CLEAR)
	body.AddView(VoiceBar, 16dip, body.Height - 144dip, body.Width - 32dip, 56dip)
	DrawVoices
	body.AddView(Kit.CreateButton(Me, "Ask_Listen", "", Lang.T("Talk to the parrot"), Theme.IC_MIC, "primary", body.Width - 32dip, 56dip), 16dip, body.Height - 76dip, body.Width - 32dip, 56dip)
	ShowState("ask")
End Sub

Private Sub DrawVoices
	VoiceBar.RemoveAllViews
	Dim voices As List
	voices.Initialize
	voices.Add(Array As String("0", Lang.T("Deep"), "-1"))
	voices.Add(Array As String("1", Lang.T("Parrot"), "-1"))
	voices.Add(Array As String("2", Lang.T("Very high"), "-1"))
	Kit.AddSegments(VoiceBar, Me, "Choose_Voice", voices, Voice, 0, 0, VoiceBar.Width, 52dip)
End Sub

Private Sub Choose_Voice (Value As Object)
	Voice = Value
	Sounds.Play("tap")
	DrawVoices
	Native.RunMethod("setRate", Array(VoiceRate))
End Sub

Private Sub VoiceRate As Float
	Dim rates() As Float = Array As Float(0.78, 1.45, 1.9)
	Return rates(Voice)
End Sub

Private Sub Ask_Listen (Value As Object)
	If Listening Then
		StopListening
		ShowState("ask")
		Return
	End If
	rp.CheckAndRequest(rp.PERMISSION_RECORD_AUDIO)
	Wait For B4XPage_PermissionResult (Permission As String, Result As Boolean)
	If Showing = False Then Return
	If Result = False Then
		Kit.ShowToast(Lang.T("The parrot needs the microphone to hear you."))
		Return
	End If
	Sounds.Hush
	Listening = True
	Native.RunMethod("startTalk", Array(VoiceRate))
	ShowState("listen")
End Sub

Private Sub StopListening
	If Listening = False Then Return
	Listening = False
	Native.RunMethod("stopTalk", Null)
End Sub

'States sent by the Java code: listen, hear, talk, error.
Private Sub Talk_State (State As String)
	If Showing = False Or Listening = False Then Return
	If State = "error" Then
		StopListening
		Kit.ShowToast(Lang.T("The microphone is being used by another app."))
		ShowState("ask")
		Return
	End If
	ShowState(State)
End Sub

Private Sub ShowState (State As String)
	If Parrot.IsInitialized = False Then Return
	Dim grow As Int = 0
	Select State
		Case "ask"
			lblState.Text = Lang.T("Tap the button and say something")
		Case "listen"
			lblState.Text = Lang.T("I am listening...")
		Case "hear"
			lblState.Text = Lang.T("Go on...")
			grow = 6dip
		Case "talk"
			lblState.Text = Lang.T("Now it is my turn!")
			grow = 14dip
	End Select
	Parrot.SetLayoutAnimated(120, ParrotLeft - grow, ParrotTop - grow, Side + 2 * grow, Side + 2 * grow)
End Sub

#If JAVA
import android.media.AudioAttributes;
import android.media.AudioFormat;
import android.media.AudioRecord;
import android.media.AudioTrack;
import android.media.MediaRecorder;

private static final int RATE = 16000;
private static final int MAX_SAMPLES = RATE * 8;
private volatile int session = 0;
private volatile float rate = 1.45f;

private void state(String name) {
	ba.raiseEventFromDifferentThread(this, null, 0, "talk_state", false, new Object[] {name});
}

public void setRate(float value) {
	rate = value;
}

public void stopTalk() {
	session++;
}

public void startTalk(float value) {
	rate = value;
	final int mine = ++session;
	new Thread(new Runnable() { public void run() {
		try {
			short[] voice = new short[MAX_SAMPLES];
			while (mine == session) {
				int size = listen(mine, voice);
				if (size > 0 && mine == session) {
					state("talk");
					repeat(mine, voice, size);
					if (mine == session) state("listen");
				}
			}
		} catch (Throwable t) {
			anywheresoftware.b4a.BA.LogError("talk: " + t);
			if (mine == session) state("error");
		}
	}}).start();
}

//Waits for a voice, records it until a short silence and returns the number of samples.
private int listen(int mine, short[] voice) throws Exception {
	int min = AudioRecord.getMinBufferSize(RATE, AudioFormat.CHANNEL_IN_MONO, AudioFormat.ENCODING_PCM_16BIT);
	AudioRecord rec = new AudioRecord(MediaRecorder.AudioSource.MIC, RATE, AudioFormat.CHANNEL_IN_MONO,
		AudioFormat.ENCODING_PCM_16BIT, Math.max(min, 8192));
	try {
		if (rec.getState() != AudioRecord.STATE_INITIALIZED) throw new Exception("microphone not available");
		rec.startRecording();
		short[] block = new short[800]; //50 ms
		short[] before = new short[800];
		double noise = 300;
		int size = 0, silent = 0, loud = 0, blocks = 0;
		while (mine == session) {
			int n = rec.read(block, 0, block.length);
			if (n < 0) throw new Exception("read " + n);
			if (n == 0) continue;
			double sum = 0;
			for (int i = 0; i < n; i++) sum += block[i] * (double) block[i];
			double level = Math.sqrt(sum / n);
			blocks++;
			if (blocks < 4) continue; //the first blocks may have the click of the start
			boolean speaking = level > Math.max(700, noise * 3);
			if (size == 0) {
				if (!speaking) {
					noise = noise * 0.9 + level * 0.1;
					System.arraycopy(block, 0, before, 0, n);
					continue;
				}
				System.arraycopy(before, 0, voice, 0, before.length); //the start of the word
				size = before.length;
				state("hear");
			}
			int room = Math.min(n, voice.length - size);
			System.arraycopy(block, 0, voice, size, room);
			size += room;
			if (speaking) { silent = 0; loud++; } else silent++;
			if (silent >= 14 || size >= voice.length) {
				if (loud >= 3) return size;
				size = 0; silent = 0; loud = 0; //only a noise
				state("listen");
			}
		}
		return 0;
	} finally {
		rec.release();
	}
}

//Plays the voice faster or slower, which also changes its pitch.
private void repeat(int mine, short[] voice, int size) throws Exception {
	int peak = 1;
	for (int i = 0; i < size; i++) peak = Math.max(peak, Math.abs((int) voice[i]));
	float gain = Math.min(6f, 28000f / peak);
	for (int i = 0; i < size; i++) voice[i] = (short) (voice[i] * gain);
	int out = Math.round(RATE * rate);
	int min = AudioTrack.getMinBufferSize(out, AudioFormat.CHANNEL_OUT_MONO, AudioFormat.ENCODING_PCM_16BIT);
	AudioTrack track = new AudioTrack.Builder()
		.setAudioAttributes(new AudioAttributes.Builder().setUsage(AudioAttributes.USAGE_GAME)
			.setContentType(AudioAttributes.CONTENT_TYPE_SPEECH).build())
		.setAudioFormat(new AudioFormat.Builder().setEncoding(AudioFormat.ENCODING_PCM_16BIT)
			.setSampleRate(out).setChannelMask(AudioFormat.CHANNEL_OUT_MONO).build())
		.setBufferSizeInBytes(Math.max(min, 8192))
		.setTransferMode(AudioTrack.MODE_STREAM).build();
	try {
		track.play();
		int done = 0;
		while (done < size && mine == session) {
			int n = track.write(voice, done, Math.min(1600, size - done));
			if (n <= 0) break;
			done += n;
		}
		if (mine != session) return;
		track.stop(); //plays what is still in the buffer
		long wait = size * 1000L / out + 400;
		long start = System.currentTimeMillis();
		while (mine == session && track.getPlaybackHeadPosition() < size && System.currentTimeMillis() - start < wait) Thread.sleep(20);
		Thread.sleep(150);
	} finally {
		track.release();
	}
}
#End If
