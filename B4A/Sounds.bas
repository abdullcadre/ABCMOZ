B4A=true
Group=Default Group
ModulesStructureVersion=1
Type=StaticCode
Version=14.2
@EndOfDesignText@
'Short sounds and voice. Both respect the choices in Settings.
Sub Process_Globals
	Private Native As JavaObject
	Private Ready As Boolean
	Private Const SOUND_FILES As String = "tap,good,bad,win,pop,star,flip,whistle,boom,wood,timbila,piano,drum1,drum2,drum3,drum4"
End Sub

Public Sub Load
	If Ready Then Return
	Ready = True
	Native.InitializeStatic(Application.PackageName & ".sounds")
	Native.RunMethod("fxInit", Null)
	For Each name As String In Regex.Split(",", SOUND_FILES)
		Dim fileName As String = "snd_" & name & ".wav"
		Try
			If File.Exists(File.DirInternal, fileName) = False Then File.Copy(File.DirAssets, fileName, File.DirInternal, fileName)
			Native.RunMethod("fxLoad", Array(name, File.Combine(File.DirInternal, fileName)))
		Catch
			Log(LastException)
		End Try
	Next
	Native.RunMethod("ttsInit", Null)
End Sub

Public Sub Play (Name As String)
	PlayRate(Name, 1)
End Sub

'Rate 1 is the normal pitch, 2 is one octave higher.
Public Sub PlayRate (Name As String, Rate As Float)
	If Prefs.GetValue("sounds", "on") = "off" Then Return
	Native.RunMethod("fxPlay", Array(Name, Rate))
End Sub

'Android has no voice in Changana, so it uses the Portuguese one.
Public Sub Speak (Text As String)
	If Prefs.GetValue("voice", "on") = "off" Then Return
	Dim code As String = Lang.Code
	Dim country As String = "PT"
	If code = "en" Then country = "GB"
	If code = "fr" Then country = "FR"
	If code = "ch" Then code = "pt"
	Native.RunMethod("ttsSpeak", Array(Text.ToLowerCase, code, country))
End Sub

Public Sub Hush
	Native.RunMethod("ttsStop", Null)
End Sub

#If JAVA
import android.media.AudioAttributes;
import android.media.SoundPool;
import android.speech.tts.TextToSpeech;
import java.util.HashMap;
import java.util.Locale;

private static SoundPool pool;
private static final HashMap<String, Integer> soundIds = new HashMap<String, Integer>();
private static TextToSpeech tts;
private static boolean ttsReady;
private static String ttsLocale = "";
private static String[] waiting;

public static void fxInit() {
	if (pool != null) return;
	AudioAttributes attrs = new AudioAttributes.Builder()
		.setUsage(AudioAttributes.USAGE_GAME)
		.setContentType(AudioAttributes.CONTENT_TYPE_SONIFICATION)
		.build();
	pool = new SoundPool.Builder().setMaxStreams(8).setAudioAttributes(attrs).build();
}

public static void fxLoad(String key, String path) {
	soundIds.put(key, pool.load(path, 1));
}

public static void fxPlay(String key, float rate) {
	Integer id = soundIds.get(key);
	if (pool != null && id != null) pool.play(id, 1f, 1f, 1, 0, rate);
}

public static void ttsInit() {
	if (tts != null) return;
	tts = new TextToSpeech(anywheresoftware.b4a.BA.applicationContext, new TextToSpeech.OnInitListener() {
		@Override
		public void onInit(int status) {
			ttsReady = (status == TextToSpeech.SUCCESS);
			if (ttsReady && waiting != null) ttsSpeak(waiting[0], waiting[1], waiting[2]);
			waiting = null;
		}
	});
}

public static void ttsSpeak(String text, String lang, String country) {
	if (tts == null) return;
	if (!ttsReady) {
		waiting = new String[] {text, lang, country};
		return;
	}
	String key = lang + "_" + country;
	if (!key.equals(ttsLocale)) {
		int r = tts.setLanguage(new Locale(lang, country));
		if (r < 0 && lang.equals("pt")) tts.setLanguage(new Locale("pt", "BR"));
		tts.setSpeechRate(0.85f); //a little slower, better for children
		ttsLocale = key;
	}
	tts.speak(text, TextToSpeech.QUEUE_FLUSH, null, "abcmoz");
}

public static void ttsStop() {
	waiting = null;
	if (tts != null && ttsReady) tts.stop();
}
#End If
