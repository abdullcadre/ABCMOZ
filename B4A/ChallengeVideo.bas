B4A=true
Group=Default Group
ModulesStructureVersion=1
Type=StaticCode
Version=14.2
@EndOfDesignText@
'Makes the video of a challenge on the phone, without internet: 720 x 1280, 30 frames per second, 12 seconds that repeat.
'The work is done in another thread. The page asks for the progress with its own timer.
Sub Process_Globals
	Private Native As JavaObject
	Public Const STATE_WORKING As Int = 0
	Public Const STATE_DONE As Int = 1
	Public Const STATE_FAILED As Int = 2
	Public Const STATE_STOPPED As Int = 3
End Sub

'What the video shows. With ShowAnswer it has a circle in the answer.
Public Sub CreatePoster (Scene As Object, Title As String, Text As String, StoreText As String, Logo As B4XBitmap, ShowAnswer As Boolean) As Object
	If Native.IsInitialized = False Then Native.InitializeStatic(Application.PackageName & ".challengevideo")
	Dim strong As Typeface = Typeface.LoadFromAssets("fredoka-semibold.ttf")
	Dim normal As Typeface = Typeface.LoadFromAssets("fredoka-regular.ttf")
	Return Native.RunMethod("createPoster", Array(Scene, Title, Text, StoreText, Logo, strong, normal, ShowAnswer))
End Sub

Public Sub ShowIn (Part As B4XView, Poster As Object)
	Native.RunMethod("showPoster", Array(Part, Poster))
End Sub

Public Sub SetTime (Part As B4XView, Poster As Object, Milliseconds As Int)
	Native.RunMethod("setTime", Array(Part, Poster, Milliseconds))
End Sub

'Poster must not be on the screen: the thread uses it alone.
Public Sub Start (Poster As Object, FullPath As String)
	Native.RunMethod("startVideo", Array(Poster, FullPath))
End Sub

Public Sub State As Int
	Dim value As Int = Native.RunMethod("videoState", Null)
	Return value
End Sub

'From 0 to 100.
Public Sub Percent As Int
	Dim value As Int = Native.RunMethod("videoPercent", Null)
	Return value
End Sub

Public Sub Cancel
	Native.RunMethod("cancelVideo", Null)
End Sub

Public Sub CopyText (Text As String)
	Native.RunMethod("copyText", Array(Text))
End Sub

#If JAVA
import android.graphics.Bitmap;
import android.graphics.Canvas;
import android.graphics.ColorFilter;
import android.graphics.Paint;
import android.graphics.PixelFormat;
import android.graphics.Rect;
import android.graphics.RectF;
import android.graphics.Typeface;
import android.graphics.drawable.Drawable;
import android.media.Image;
import android.media.MediaCodec;
import android.media.MediaCodecInfo;
import android.media.MediaFormat;
import android.media.MediaMuxer;
import android.view.View;
import java.io.File;
import java.nio.ByteBuffer;

private static final int WIDTH = 720;
private static final int HEIGHT = 1280;
private static final int FPS = 30;
private static volatile Job job;

public static Poster createPoster(challengescene.Scene scene, String title, String question, String store, Bitmap logo, Typeface strong, Typeface normal, boolean showAnswer) {
	return new Poster(scene, title, question, store, logo, strong, normal, showAnswer);
}

public static void showPoster(View part, Poster poster) {
	part.setBackground(new PosterDrawable(poster));
}

public static void setTime(View part, Poster poster, int ms) {
	poster.time = ms;
	part.invalidate();
}

public static void startVideo(Poster poster, String path) {
	cancelVideo();
	job = new Job(poster, path);
	Thread t = new Thread(job, "video");
	t.setPriority(Thread.NORM_PRIORITY - 1); //the progress bar keeps moving
	t.start();
}

public static int videoState() {
	return job == null ? 3 : job.state;
}

public static int videoPercent() {
	return job == null ? 0 : job.percent;
}

public static void cancelVideo() {
	if (job != null) job.stop = true;
}

public static void copyText(String text) {
	android.content.ClipboardManager m = (android.content.ClipboardManager) anywheresoftware.b4a.BA.applicationContext.getSystemService(android.content.Context.CLIPBOARD_SERVICE);
	m.setPrimaryClip(android.content.ClipData.newPlainText("ABCMOZ", text));
}

//One frame of 720 x 1280. The top and the bottom stay free, because Instagram puts its buttons there.
public static class Poster {
	int time;
	private final challengescene.Scene scene;
	private final String title, question, store;
	private final Bitmap logo;
	private final Typeface strong, normal;
	private final boolean showAnswer;
	private final RectF card = new RectF(36, 300, 684, 968);
	private final RectF area = new RectF(48, 310, 672, 958);
	private final Paint paint = new Paint(Paint.ANTI_ALIAS_FLAG | Paint.FILTER_BITMAP_FLAG);

	Poster(challengescene.Scene scene, String title, String question, String store, Bitmap logo, Typeface strong, Typeface normal, boolean showAnswer) {
		this.scene = scene;
		this.title = title;
		this.question = question;
		this.store = store;
		this.logo = logo;
		this.strong = strong;
		this.normal = normal;
		this.showAnswer = showAnswer;
		//the errors already tried never go to the video
		java.util.Arrays.fill(scene.marks, 0);
		if (showAnswer) scene.marks[scene.answer] = 3;
	}

	void draw(Canvas c, int ms) {
		drawBack(c);
		drawScene(c, ms);
	}

	void drawScene(Canvas c, int ms) {
		scene.draw(c, area, ms, showAnswer);
	}

	//What does not change from frame to frame.
	void drawBack(Canvas c) {
		c.drawColor(0xFFF5F5FA);
		paint.setStyle(Paint.Style.FILL);
		paint.setColor(0xFFDE3A1F);
		c.drawRoundRect(new RectF(36, 140, 684, 280), 28, 28, paint);
		write(c, title, 360, 202, 44, strong, 0xFFFFFFFF, 600);
		write(c, question, 360, 254, 33, normal, 0xFFFFFFFF, 600);
		paint.setColor(scene.ground);
		c.drawRoundRect(card, 28, 28, paint);
		//watermark, behind the pictures, so that it cannot be cut out
		c.save();
		c.clipRect(card);
		c.rotate(-24, 360, 634);
		for (int row = -1; row <= 1; row++) write(c, "ABCMOZ", 360, 674 + row * 230, 130, strong, 0x11000000, 640);
		c.restore();
		//brand, in the middle
		paint.setTypeface(strong);
		paint.setTextSize(42);
		float name = paint.measureText("ABCMOZ");
		paint.setTypeface(normal);
		paint.setTextSize(27);
		float w = Math.min(520, Math.max(name, paint.measureText(store)));
		float x = 360 - (84 + 18 + w) / 2;
		c.drawBitmap(logo, null, new RectF(x, 984, x + 84, 1068), paint);
		float center = x + 84 + 18 + w / 2;
		write(c, "ABCMOZ", center, 1022, 42, strong, 0xFFCF3318, w);
		write(c, store, center, 1057, 27, normal, 0xFF26262B, w);
	}

	//Centred text, smaller when it does not fit in max.
	private void write(Canvas c, String text, float x, float y, float size, Typeface face, int color, float max) {
		paint.setTypeface(face);
		paint.setTextAlign(Paint.Align.CENTER);
		paint.setTextSize(size);
		float w = paint.measureText(text);
		if (w > max) paint.setTextSize(size * max / w);
		paint.setColor(color);
		c.drawText(text, x, y, paint);
		paint.setColor(0xFFFFFFFF);
		paint.setTextAlign(Paint.Align.LEFT);
	}
}

private static class PosterDrawable extends Drawable {
	private final Poster poster;

	PosterDrawable(Poster poster) {
		this.poster = poster;
	}

	@Override
	public void draw(Canvas c) {
		Rect r = getBounds();
		c.save();
		c.clipRect(r);
		c.scale(r.width() / (float) WIDTH, r.height() / (float) HEIGHT);
		poster.draw(c, poster.time);
		c.restore();
	}

	@Override
	public void setAlpha(int alpha) {
	}

	@Override
	public void setColorFilter(ColorFilter filter) {
	}

	@Override
	public int getOpacity() {
		return PixelFormat.OPAQUE;
	}
}

private static class Job implements Runnable {
	volatile int state = 0;
	volatile int percent = 0;
	volatile boolean stop;
	private final Poster poster;
	private final String path;
	private int track = -1;
	private boolean muxing;

	Job(Poster poster, String path) {
		this.poster = poster;
		this.path = path;
	}

	@Override
	public void run() {
		int result = 2;
		try {
			encode();
			result = stop ? 3 : 1;
		} catch (Throwable t) {
			android.util.Log.e("B4A", "video", t);
		}
		if (result != 1) new File(path).delete();
		state = result;
	}

	private void encode() throws Exception {
		MediaCodec codec = null;
		MediaMuxer muxer = null;
		try {
			codec = openCodec();
			muxer = new MediaMuxer(path, MediaMuxer.OutputFormat.MUXER_OUTPUT_MPEG_4);
			FramePainter painter = new FramePainter(poster);
			MediaCodec.BufferInfo info = new MediaCodec.BufferInfo();
			int total = FPS * challengescene.Scene.LOOP / 1000;
			int frame = 0;
			boolean ended = false;
			long lastMove = System.currentTimeMillis();
			while (!ended && !stop) {
				if (frame <= total) {
					int in = codec.dequeueInputBuffer(5000);
					if (in >= 0) {
						long at = frame * 1000000L / FPS;
						if (frame == total) {
							codec.queueInputBuffer(in, 0, 0, at, MediaCodec.BUFFER_FLAG_END_OF_STREAM);
						} else {
							Image image = codec.getInputImage(in);
							if (image == null) throw new Exception("no input image");
							painter.paint(frame * 1000 / FPS);
							Image.Plane[] p = image.getPlanes();
							painter.write(p[0].getBuffer(), p[0].getRowStride(), p[0].getPixelStride(),
								p[1].getBuffer(), p[1].getRowStride(), p[1].getPixelStride(),
								p[2].getBuffer(), p[2].getRowStride(), p[2].getPixelStride());
							codec.queueInputBuffer(in, 0, WIDTH * HEIGHT * 3 / 2, at, 0);
							percent = frame * 100 / total;
						}
						frame++;
						lastMove = System.currentTimeMillis();
					}
				}
				int out;
				while ((out = codec.dequeueOutputBuffer(info, frame > total ? 10000 : 0)) != MediaCodec.INFO_TRY_AGAIN_LATER) {
					if (out == MediaCodec.INFO_OUTPUT_FORMAT_CHANGED) {
						track = muxer.addTrack(codec.getOutputFormat());
						muxer.start();
						muxing = true;
					} else if (out >= 0) {
						ByteBuffer data = codec.getOutputBuffer(out);
						if ((info.flags & MediaCodec.BUFFER_FLAG_CODEC_CONFIG) != 0) info.size = 0;
						if (info.size > 0 && muxing) {
							data.position(info.offset);
							data.limit(info.offset + info.size);
							muxer.writeSampleData(track, data, info);
						}
						codec.releaseOutputBuffer(out, false);
						lastMove = System.currentTimeMillis();
						if ((info.flags & MediaCodec.BUFFER_FLAG_END_OF_STREAM) != 0) {
							ended = true;
							break;
						}
					}
				}
				if (System.currentTimeMillis() - lastMove > 15000) throw new Exception("the encoder stopped");
			}
			if (!stop) {
				if (!muxing) throw new Exception("no video");
				muxer.stop();
				percent = 100;
			}
		} finally {
			if (codec != null) codec.release();
			if (muxer != null) {
				try {
					muxer.release();
				} catch (Exception e) {
					android.util.Log.e("B4A", "muxer", e);
				}
			}
		}
	}

	//Some phones refuse the description of the colours, so there is a second try without it.
	private MediaCodec openCodec() throws Exception {
		for (int attempt = 0; ; attempt++) {
			MediaFormat f = MediaFormat.createVideoFormat("video/avc", WIDTH, HEIGHT);
			f.setInteger(MediaFormat.KEY_COLOR_FORMAT, MediaCodecInfo.CodecCapabilities.COLOR_FormatYUV420Flexible);
			f.setInteger(MediaFormat.KEY_BIT_RATE, 5000000);
			f.setInteger(MediaFormat.KEY_FRAME_RATE, FPS);
			f.setInteger(MediaFormat.KEY_I_FRAME_INTERVAL, 1);
			if (attempt == 0) {
				f.setInteger(MediaFormat.KEY_COLOR_STANDARD, MediaFormat.COLOR_STANDARD_BT709);
				f.setInteger(MediaFormat.KEY_COLOR_RANGE, MediaFormat.COLOR_RANGE_LIMITED);
				f.setInteger(MediaFormat.KEY_COLOR_TRANSFER, MediaFormat.COLOR_TRANSFER_SDR_VIDEO);
			}
			MediaCodec codec = MediaCodec.createEncoderByType("video/avc");
			try {
				codec.configure(f, null, null, MediaCodec.CONFIGURE_FLAG_ENCODE);
				codec.start();
				return codec;
			} catch (Exception e) {
				codec.release();
				if (attempt == 1) throw e;
			}
		}
	}
}

//Draws the frames in memory and changes their colours to the format of the video (BT.709).
static class FramePainter {
	private final Poster poster;
	private final Bitmap back, page;
	private final Canvas canvas;
	private final int[] pixels = new int[WIDTH * HEIGHT];
	private final byte[] line = new byte[WIDTH];

	FramePainter(Poster poster) {
		this.poster = poster;
		poster.scene.fit(poster.area);
		back = Bitmap.createBitmap(WIDTH, HEIGHT, Bitmap.Config.ARGB_8888);
		poster.drawBack(new Canvas(back));
		page = Bitmap.createBitmap(WIDTH, HEIGHT, Bitmap.Config.ARGB_8888);
		canvas = new Canvas(page);
	}

	void paint(int ms) {
		canvas.drawBitmap(back, 0, 0, null);
		poster.drawScene(canvas, ms);
		page.getPixels(pixels, 0, WIDTH, 0, 0, WIDTH, HEIGHT);
	}

	void write(ByteBuffer y, int yRow, int yStep, ByteBuffer u, int uRow, int uStep, ByteBuffer v, int vRow, int vStep) {
		for (int j = 0; j < HEIGHT; j++) {
			int at = j * WIDTH;
			for (int i = 0; i < WIDTH; i++) {
				int p = pixels[at + i];
				line[i] = (byte) ((47 * ((p >> 16) & 255) + 157 * ((p >> 8) & 255) + 16 * (p & 255) + 4224) >> 8);
			}
			if (yStep == 1) {
				y.position(j * yRow);
				y.put(line, 0, WIDTH);
			} else {
				for (int i = 0; i < WIDTH; i++) y.put(j * yRow + i * yStep, line[i]);
			}
		}
		//one colour for each square of four pixels
		for (int j = 0; j < HEIGHT / 2; j++) {
			int at = j * 2 * WIDTH;
			for (int i = 0; i < WIDTH / 2; i++) {
				int a = pixels[at + 2 * i], b = pixels[at + 2 * i + 1], c = pixels[at + WIDTH + 2 * i], d = pixels[at + WIDTH + 2 * i + 1];
				int red = ((a >> 16) & 255) + ((b >> 16) & 255) + ((c >> 16) & 255) + ((d >> 16) & 255);
				int green = ((a >> 8) & 255) + ((b >> 8) & 255) + ((c >> 8) & 255) + ((d >> 8) & 255);
				int blue = (a & 255) + (b & 255) + (c & 255) + (d & 255);
				u.put(j * uRow + i * uStep, (byte) ((-26 * red - 86 * green + 112 * blue + 131584) >> 10));
				v.put(j * vRow + i * vStep, (byte) ((112 * red - 102 * green - 10 * blue + 131584) >> 10));
			}
		}
	}
}
#End If
