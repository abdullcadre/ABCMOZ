B4A=true
Group=Default Group
ModulesStructureVersion=1
Type=StaticCode
Version=14.2
@EndOfDesignText@
'The challenges: many things together, and only one that is different. This module has their levels, texts and drawing.
'Everything depends on the seed and on the time, and repeats every 12 seconds, so the video shows the same challenge again.
Sub Process_Globals
	Private xui As XUI
	Private Native As JavaObject
	Private Pictures As Map
	Public Const MARK_WRONG As Int = 1
	Public Const MARK_REMOVED As Int = 2
	Public Const MARK_FOUND As Int = 3
End Sub

'The same Seed always gives the same challenge.
Public Sub Create (GameId As String, Level As Int, Seed As Int, Dark As Boolean) As Object
	If Native.IsInitialized = False Then Native.InitializeStatic(Application.PackageName & ".challengescene")
	Dim size() As String = Regex.Split("x", GridOf(GameId, Level))
	Dim columns As Int = size(0)
	Dim rows As Int = size(1)
	Dim list1 As List
	list1.Initialize
	Dim names As String = PicturesOf(GameId)
	If names <> "" Then
		For Each name As String In Regex.Split(",", names)
			Dim bmp As B4XBitmap = PictureOf(name)
			list1.Add(bmp)
		Next
	End If
	Dim face As Typeface = Typeface.LoadFromAssets("fredoka-semibold.ttf")
	Return Native.RunMethod("createScene", Array(GameId, columns, rows, Level, Seed, list1, face, Dark, Lang.T("BEFORE"), Lang.T("AFTER")))
End Sub

Private Sub PictureOf (Name As String) As B4XBitmap
	If Pictures.IsInitialized = False Then Pictures.Initialize
	If Pictures.ContainsKey(Name) = False Then Pictures.Put(Name, xui.LoadBitmapResize(File.DirAssets, Name & ".png", 288, 288, True))
	Return Pictures.Get(Name)
End Sub

'Columns x rows. The games that move have from 42 to 54, so that it is hard to find and each one still has space for the finger of a child.
Private Sub GridOf (GameId As String, Level As Int) As String
	Select GameId
		Case "gifts"
			If Level <= 3 Then Return "3x1"
			If Level <= 7 Then Return "4x1"
			Return "5x1"
		Case "missing"
			'the same number again in the picture below, without one
			If Level <= 3 Then Return "7x3"
			If Level <= 7 Then Return "6x4"
			Return "7x4"
		Case "illusions"
			Dim grids() As String = Array As String("2x3", "1x6", "4x5", "1x8", "3x3", "1x7", "5x6", "1x9", "3x4", "1x8")
			Return grids(Level - 1)
		Case "patterns"
			Return "3x2"
	End Select
	If Level <= 3 Then Return "6x7"
	If Level <= 6 Then Return "6x8"
	Return "6x9"
End Sub

'The other games draw their own figures.
Private Sub PicturesOf (GameId As String) As String
	Select GameId
		Case "frogs"
			Return "frog"
		Case "balls"
			Return "ball"
		Case "stars"
			Return "star"
		Case "butterflies"
			Return "butterfly"
		Case "fish"
			Return "fish"
		Case "gifts"
			Return "gift,ball"
		Case "missing"
			Return "chicken,elephant,butterfly,turtle,parrot,duck,sheep,monkey,cat,zebra,lion,rabbit,dog,cow,goat,horse,fish,bee,frog,mouse,tiger,giraffe,hippo,crocodile,buffalo,snake,turkey,car"
	End Select
	Return ""
End Sub

Public Sub QuestionOf (GameId As String, Level As Int) As String
	Select GameId
		Case "frogs"
			Return Lang.T("Which frog is not jumping?")
		Case "balls"
			Return Lang.T("Which ball is not spinning?")
		Case "stars"
			Return Lang.T("Which star spins to the left?")
		Case "butterflies"
			Return Lang.T("Which butterfly is not flapping its wings?")
		Case "fish"
			Return Lang.T("Which fish goes the other way?")
		Case "missing"
			Return Lang.T("Who vanished in the picture below?")
		Case "gifts"
			Return Lang.T("Which box has the ball?")
		Case "patterns"
			Return Lang.T("Which number is missing?")
		Case "illusions"
			'the same order as in the Java code
			Dim list1() As String = Array As String("Which ball in the middle is bigger?", "Which line is longer?", "Which grey square is lighter?", "Which line is crooked?")
			Return Lang.T(list1((Level - 1) Mod 4))
	End Select
	Return Lang.T("Which one is different?")
End Sub

Public Sub WrongTextOf (GameId As String) As String
	Select GameId
		Case "frogs"
			Return Lang.T("This one jumps. Try another!")
		Case "balls"
			Return Lang.T("This one spins. Try another!")
		Case "stars"
			Return Lang.T("This one spins to the right. Try another!")
		Case "butterflies"
			Return Lang.T("This one flaps its wings. Try another!")
		Case "fish"
			Return Lang.T("This one goes with the others. Try another!")
		Case "missing"
			Return Lang.T("This one is still below. Try another!")
		Case "gifts"
			Return Lang.T("It is not in this one. Try another!")
		Case "patterns"
			Return Lang.T("It is not this number. Try another!")
		Case "illusions"
			Return Lang.T("Your eyes were tricked. Try another!")
	End Select
	Return Lang.T("This one is like the others. Try another!")
End Sub

'The boxes stop at the end, and wait for the answer. The other games never stop, and this returns 0.
Public Sub HoldTime (Scene As Object) As Int
	Dim ms As Int = Native.RunMethod("holdTime", Array(Scene))
	Return ms
End Sub

'The scene becomes the background of Part, so there is only one view for all the pictures.
Public Sub ShowIn (Part As B4XView, Scene As Object, Radius As Int)
	Native.RunMethod("showScene", Array(Part, Scene, Radius))
End Sub

Public Sub SetTime (Part As B4XView, Scene As Object, Milliseconds As Int)
	Native.RunMethod("setTime", Array(Part, Scene, Milliseconds))
End Sub

'Number of the answer. The numbers start at 1.
Public Sub AnswerOf (Scene As Object) As Int
	Dim number As Int = Native.RunMethod("answerOf", Array(Scene))
	Return number
End Sub

'What is written in the place Number: the number itself or, in the number patterns, the value of the card.
Public Sub LabelOf (Scene As Object, Number As Int) As String
	Dim text As String = Native.RunMethod("labelOf", Array(Scene, Number))
	Return text
End Sub

'Number of the place touched, on the ground, or 0.
Public Sub NumberAt (Part As B4XView, Scene As Object, X As Float, Y As Float) As Int
	Dim number As Int = Native.RunMethod("numberAt", Array(Part, Scene, X, Y))
	Return number
End Sub

Public Sub MarkOf (Scene As Object, Number As Int) As Int
	Dim mark As Int = Native.RunMethod("markOf", Array(Scene, Number))
	Return mark
End Sub

Public Sub SetMark (Scene As Object, Number As Int, Mark As Int)
	Native.RunMethod("setMark", Array(Scene, Number, Mark))
End Sub

'Takes away half of the wrong ones that are left.
Public Sub RemoveHalf (Scene As Object)
	Native.RunMethod("removeHalf", Array(Scene))
End Sub

#If JAVA
import android.graphics.Bitmap;
import android.graphics.Canvas;
import android.graphics.ColorFilter;
import android.graphics.LinearGradient;
import android.graphics.Matrix;
import android.graphics.Paint;
import android.graphics.Path;
import android.graphics.PixelFormat;
import android.graphics.RectF;
import android.graphics.Shader;
import android.graphics.Typeface;
import android.graphics.drawable.Drawable;
import android.view.View;
import java.util.ArrayList;
import java.util.Collections;
import java.util.Random;

public static Scene createScene(String kind, int columns, int rows, int level, int seed, java.util.List pictures, Typeface font, boolean dark, String before, String after) {
	return new Scene(kind, columns, rows, level, seed, pictures, font, dark, before, after);
}

public static void showScene(View part, Scene scene, int radius) {
	part.setBackground(new SceneDrawable(scene, radius));
}

public static void setTime(View part, Scene scene, int ms) {
	scene.time = ms;
	part.invalidate();
}

public static int holdTime(Scene scene) {
	return scene.kind == Scene.GIFTS ? Scene.HOLD : 0;
}

public static int answerOf(Scene scene) {
	return scene.answer + 1;
}

public static String labelOf(Scene scene, int number) {
	return scene.labelOf(number - 1);
}

public static int numberAt(View part, Scene scene, float x, float y) {
	return scene.indexAt(x, y, part.getWidth(), part.getHeight()) + 1;
}

public static int markOf(Scene scene, int number) {
	return scene.marks[number - 1];
}

public static void setMark(Scene scene, int number, int mark) {
	scene.marks[number - 1] = mark;
}

public static void removeHalf(Scene scene) {
	scene.removeHalf();
}

public static class Scene {
	public static final int LOOP = 12000; //every movement fits a whole number of times in it
	static final int FROGS = 0, BALLS = 1, STARS = 2, BUTTERFLIES = 3, FISH = 4, STRANGE = 5, MISSING = 6, GIFTS = 7, ILLUSIONS = 8, PATTERNS = 9;
	static final int SWAPS_FROM = 1900, SWAPS_TO = 9500, HOLD = 9800; //times of the boxes
	private static final int GOOD = 0xFF1FA855;
	private static final int WRONG = 0xFFDE3A1F;

	final int kind, columns, rows, count, seed;
	int answer;
	final int[] marks;
	int time;
	final int ground;
	private final int ink;
	private final Bitmap[] pictures;
	private final RectF[] parts; //the part of each picture that is not empty
	private final int[] look; //picture of each item
	private int[] below; //items of the second picture, in their new places
	private final float[][] jumps; //when each jump starts
	private final float[] air; //how long each jump takes
	private final float[] high; //height of the jump, in rows
	private final int[] turns; //turns, or flaps, in each loop; negative goes to the left
	private final float[] phase; //from 0 to 1
	private int[][] slots; //place of each box after each change
	private int ballBox;
	private int trick, hard; //kind of illusion and how hard it is, from 0 to 2
	private boolean[] flag; //which of the two traps each figure of the illusion has
	private int[] terms, options; //number pattern
	private int gap; //place of the missing number
	private final String before, after;
	private final float head; //free space above the first row, in rows
	private final Paint image = new Paint(Paint.ANTI_ALIAS_FLAG | Paint.FILTER_BITMAP_FLAG);
	private final Paint shape = new Paint(Paint.ANTI_ALIAS_FLAG);
	private final Paint text = new Paint(Paint.ANTI_ALIAS_FLAG);
	private final RectF box = new RectF();
	//sizes of the last drawing
	private float left, top, cellW, cellH, itemW, itemH, number;

	Scene(String name, int columns, int rows, int level, int seed, java.util.List list, Typeface font, boolean dark, String before, String after) {
		kind = java.util.Arrays.asList("frogs", "balls", "stars", "butterflies", "fish", "strange", "missing", "gifts", "illusions", "patterns").indexOf(name);
		this.columns = columns;
		this.rows = rows;
		this.seed = seed;
		this.before = before;
		this.after = after;
		count = columns * rows;
		boolean figures = kind == STRANGE;
		pictures = new Bitmap[figures ? 2 : list.size()];
		parts = new RectF[pictures.length];
		for (int i = 0; i < pictures.length; i++) {
			pictures[i] = figures ? figure(level, seed, i == 1) : (Bitmap) list.get(i);
			//the figures keep their margins, because one of them can be smaller
			parts[i] = figures ? new RectF(0.04f, 0.04f, 0.96f, 0.96f) : visiblePart(pictures[i]);
		}
		marks = new int[count];
		look = new int[count];
		jumps = new float[count][];
		air = new float[count];
		high = new float[count];
		turns = new int[count];
		phase = new float[count];
		head = kind == FROGS ? 0.16f : 0.08f;
		int[] lightColors = {0xFFDDF1FF, 0xFFCDE8B5, 0xFFE9E6FB, 0xFFE3F3D9, 0xFFCFEDF6, 0xFFFFF1E0, 0xFFE6F3DC, 0xFFFFF1E0, 0xFFF4F4F8, 0xFFE9E6FB};
		int[] darkColors = {0xFF1B2A3A, 0xFF23331F, 0xFF28243F, 0xFF23331F, 0xFF12303A, 0xFF3A2F24, 0xFF23331F, 0xFF3A2F24, 0xFF282D33, 0xFF28243F};
		ground = dark ? darkColors[kind] : lightColors[kind];
		ink = dark ? 0xFFF5F6F7 : 0xFF26262B;
		text.setTypeface(font);
		text.setTextAlign(Paint.Align.CENTER);
		text.setStrokeJoin(Paint.Join.ROUND);
		shape.setStrokeCap(Paint.Cap.ROUND);
		Random r = new Random(seed);
		answer = r.nextInt(count);
		for (int i = 0; i < count; i++) {
			//in the last levels they jump and turn less, so it takes longer to be sure
			int jumpCount = 6 - (level - 1) / 4 + r.nextInt(2);
			float period = LOOP / (float) jumpCount;
			float first = r.nextFloat() * LOOP;
			jumps[i] = new float[jumpCount];
			for (int j = 0; j < jumpCount; j++) jumps[i][j] = (first + (j + r.nextFloat() * 0.35f) * period) % LOOP;
			air[i] = 380 + r.nextInt(160);
			high[i] = 0.1f + r.nextFloat() * 0.08f; //only a little, or the still one is easy to see
			phase[i] = r.nextFloat();
			boolean toLeft = r.nextBoolean();
			if (kind == STARS) {
				turns[i] = (level <= 3 ? 3 : 2) + r.nextInt(3);
				if (i == answer) turns[i] = -turns[i];
			} else if (kind == BUTTERFLIES) {
				turns[i] = 9 + r.nextInt(6);
			} else {
				turns[i] = ((level <= 3 ? 3 : 2) + r.nextInt(4)) * (toLeft ? -1 : 1);
			}
			if (kind == STRANGE && i == answer) look[i] = 1;
		}
		if (kind == MISSING) chooseAnimals(r, level);
		if (kind == GIFTS) mixBoxes(r, 8 + level * 12 / 10);
		if (kind == ILLUSIONS) {
			trick = (level - 1) % 4;
			hard = (level - 1) / 4;
			flag = new boolean[count];
			for (int i = 0; i < count; i++) flag[i] = i % 2 == 0;
			//the right one always has the trap that hides it
			if (trick == 0) flag[answer] = true;
		}
		if (kind == PATTERNS) makePattern(r, level);
	}

	//All different above. Below they are the same, without one; from level 4 they also change places.
	private void chooseAnimals(Random r, int level) {
		ArrayList<Integer> all = new ArrayList<Integer>();
		for (int i = 0; i < pictures.length; i++) all.add(i);
		Collections.shuffle(all, r);
		ArrayList<Integer> rest = new ArrayList<Integer>();
		for (int i = 0; i < count; i++) {
			look[i] = all.get(i);
			if (i != answer) rest.add(i);
		}
		if (level > 3) Collections.shuffle(rest, r);
		below = new int[count - 1];
		for (int i = 0; i < below.length; i++) below[i] = rest.get(i);
	}

	private void makePattern(Random r, int level) {
		int n = level == 7 || level == 10 ? 6 : 5;
		terms = new int[n];
		int step = 1;
		int first = 1 + r.nextInt(5);
		switch (level) {
			case 1: step = 1 + r.nextInt(2); break;
			case 2: step = new int[] {2, 5, 10}[r.nextInt(3)]; first = step; break;
			case 3: step = 3 + r.nextInt(2); break;
			case 4: step = -1 - r.nextInt(3); first = 16 + r.nextInt(10); break;
			case 5: first = 1 + r.nextInt(3); break;
			case 8: first = 1 + r.nextInt(3); break;
			case 9: first = 1 + r.nextInt(3); break;
			case 10: first = 1 + r.nextInt(3); break;
		}
		int stepB = 1 + r.nextInt(2), stepA = stepB + 1 + r.nextInt(2);
		int second = first + r.nextInt(3);
		for (int i = 0; i < n; i++) {
			int last = i == 0 ? 0 : terms[i - 1];
			if (i == 0) terms[i] = level == 9 ? first * first : first;
			else if (level <= 4) terms[i] = last + step;
			else if (level == 5) terms[i] = last * 2;
			else if (level == 6) terms[i] = last + i;
			else if (level == 7) terms[i] = last + (i % 2 == 1 ? stepA : stepB);
			else if (level == 8) terms[i] = last * 2 + 1;
			else if (level == 9) terms[i] = (first + i) * (first + i);
			else terms[i] = i == 1 ? second : last + terms[i - 2];
		}
		gap = 2 + r.nextInt(n - 2);
		int right = terms[gap];
		ArrayList<Integer> near = new ArrayList<Integer>();
		int apart = Math.max(1, Math.abs(terms[gap] - terms[gap - 1]));
		for (int d : new int[] {1, -1, 2, -2, 3, apart, -3, 4, 5, 6, 7}) {
			int v = right + d;
			boolean seen = false;
			for (int t : terms) if (t == v) seen = true;
			if (v > 0 && !seen && !near.contains(v) && near.size() < count - 1) near.add(v);
		}
		for (int v = right + 8; near.size() < count - 1; v++) if (!near.contains(v)) near.add(v);
		near.add(right);
		Collections.shuffle(near, r);
		options = new int[count];
		for (int i = 0; i < count; i++) options[i] = near.get(i);
		answer = near.indexOf(right);
	}

	String labelOf(int i) {
		return String.valueOf(kind == PATTERNS ? options[i] : i + 1);
	}

	//Two figures of the same colour, almost equal. In each level they differ in another way.
	private static Bitmap figure(int level, int seed, boolean odd) {
		boolean second = odd == (seed % 2 == 0);
		int[] colors = {0xFFE53935, 0xFF1E88E5, 0xFF43A047, 0xFF8E24AA, 0xFFFB8C00, 0xFF00897B};
		int color = colors[(seed / 2) % colors.length];
		Bitmap b = Bitmap.createBitmap(288, 288, Bitmap.Config.ARGB_8888);
		Canvas c = new Canvas(b);
		Paint p = new Paint(Paint.ANTI_ALIAS_FLAG);
		if (level == 7 && second) color = mix(color, 0xFFFFFFFF, 0.22f);
		p.setShader(new LinearGradient(60, 20, 220, 270, mix(color, 0xFFFFFFFF, 0.28f), mix(color, 0xFF000000, 0.16f), Shader.TileMode.CLAMP));
		p.setStrokeJoin(Paint.Join.ROUND);
		switch (level) {
			case 1: c.drawPath(polygon(second ? 5 : 4, 1f), p); break;
			case 2: c.drawPath(polygon(second ? 12 : 10, 0.5f), p); break;
			case 3:
				p.setStyle(Paint.Style.STROKE);
				p.setStrokeWidth(46);
				c.drawArc(new RectF(48, 48, 240, 240), second ? 300 : 30, 300, false, p);
				break;
			case 4: die(c, p, second ? 5 : 4); break;
			case 5: c.drawOval(second ? new RectF(18, 42, 270, 246) : new RectF(18, 18, 270, 270), p); break;
			case 6: c.drawPath(polygon(second ? 6 : 5, 1f), p); break;
			case 7: c.drawRoundRect(new RectF(24, 24, 264, 264), 60, 60, p); break;
			case 8: die(c, p, second ? 6 : 5); break;
			case 9: c.drawPath(polygon(second ? 16 : 14, 0.62f), p); break;
			default: c.drawCircle(144, 144, second ? 111 : 126, p);
		}
		return b;
	}

	private static int mix(int a, int b, float part) {
		int red = Math.round(((a >> 16) & 255) * (1 - part) + ((b >> 16) & 255) * part);
		int green = Math.round(((a >> 8) & 255) * (1 - part) + ((b >> 8) & 255) * part);
		int blue = Math.round((a & 255) * (1 - part) + (b & 255) * part);
		return 0xFF000000 | red << 16 | green << 8 | blue;
	}

	//With inner below 1, every other corner is nearer to the centre, which makes a star.
	private static Path polygon(int corners, float inner) {
		Path path = new Path();
		for (int i = 0; i < corners; i++) {
			double a = 2 * Math.PI * i / corners - Math.PI / 2 + (corners == 4 ? Math.PI / 4 : 0);
			float r = 130 * (i % 2 == 1 ? inner : 1f);
			float x = 144 + r * (float) Math.cos(a), y = 144 + r * (float) Math.sin(a);
			if (i == 0) path.moveTo(x, y);
			else path.lineTo(x, y);
		}
		path.close();
		return path;
	}

	private static void die(Canvas c, Paint p, int dots) {
		c.drawRoundRect(new RectF(22, 22, 266, 266), 46, 46, p);
		Paint white = new Paint(Paint.ANTI_ALIAS_FLAG);
		white.setColor(0xFFFFFFFF);
		int[][] at = {{82, 82}, {206, 206}, {206, 82}, {82, 206}, {144, 144}};
		if (dots == 6) at = new int[][] {{82, 78}, {82, 144}, {82, 210}, {206, 78}, {206, 144}, {206, 210}};
		for (int i = 0; i < dots; i++) c.drawCircle(at[i][0], at[i][1], 25, white);
	}

	private void mixBoxes(Random r, int changes) {
		slots = new int[changes + 1][count];
		for (int i = 0; i < count; i++) slots[0][i] = i;
		int lastA = -1, lastB = -1;
		ballBox = r.nextInt(count);
		for (int c = 1; c <= changes; c++) {
			int a, b;
			//never the same two boxes twice in a row
			do {
				a = r.nextInt(count);
				b = r.nextInt(count);
			} while (a == b || (a == lastA && b == lastB) || (a == lastB && b == lastA));
			lastA = a;
			lastB = b;
			slots[c] = slots[c - 1].clone();
			slots[c][a] = slots[c - 1][b];
			slots[c][b] = slots[c - 1][a];
		}
		answer = slots[changes][ballBox];
	}

	private static RectF visiblePart(Bitmap b) {
		int w = b.getWidth(), h = b.getHeight();
		int[] line = new int[w];
		int x1 = w, x2 = -1, y1 = h, y2 = -1;
		for (int y = 0; y < h; y++) {
			b.getPixels(line, 0, w, 0, y, w, 1);
			for (int x = 0; x < w; x++) {
				if ((line[x] >>> 24) < 128) continue;
				if (x < x1) x1 = x;
				if (x > x2) x2 = x;
				if (y < y1) y1 = y;
				y2 = y;
			}
		}
		if (x2 < 0) return new RectF(0, 0, 1, 1);
		return new RectF(x1 / (float) w, y1 / (float) h, (x2 + 1) / (float) w, (y2 + 1) / (float) h);
	}

	//From 0, on the ground, to 1, at the top of the jump.
	float lift(int i, int ms) {
		if (kind != FROGS || i == answer) return 0f;
		float now = ms % LOOP;
		for (float start : jumps[i]) {
			float u = ((now - start + LOOP) % LOOP) / air[i];
			if (u < 1f) return 4f * u * (1f - u);
		}
		return 0f;
	}

	//Goes from -1 to 1 and back, times in each loop.
	private float wave(int i, int times, int ms) {
		return (float) Math.sin(2 * Math.PI * (phase[i] + times * (ms % LOOP) / (double) LOOP));
	}

	float angleOf(int i, int ms) {
		switch (kind) {
			case BALLS:
				if (i == answer) return phase[i] * 360f;
			case STARS:
				return (phase[i] * 360f + 360f * turns[i] * (ms % LOOP) / LOOP) % 360f;
			case FISH:
				return 7f * wave(i, Math.abs(turns[i]) + 2, ms);
			case MISSING:
				return 4f * wave(i, Math.abs(turns[i]) + 1, ms);
			case STRANGE:
				return 8f * wave(i, Math.abs(turns[i]) + 1, ms);
			default:
				return 0f;
		}
	}

	//How open the wings are, from 0.3 to 1.
	float wingsOf(int i, int ms) {
		if (kind != BUTTERFLIES || i == answer) return 1f;
		return 0.65f + 0.35f * wave(i, turns[i], ms);
	}

	private void measure(RectF area) {
		left = area.left;
		cellW = area.width() / columns;
		if (kind == GIFTS) {
			number = area.width() * 0.07f;
			itemW = Math.min(cellW * 0.86f, area.height() * 0.4f);
			itemH = itemW;
			cellH = itemH * 1.9f + number * 1.5f;
			top = area.centerY() - cellH * 0.55f;
			return;
		}
		if (kind == PATTERNS) {
			top = area.top + area.height() * 0.44f;
			cellH = Math.min((area.bottom - top) / rows, cellW * 0.95f);
			itemH = cellH * 0.8f;
			itemW = cellW * 0.86f;
			number = itemH * 0.5f;
			return;
		}
		if (kind == MISSING) {
			//two pictures, each one with its title
			cellH = (area.height() / 2f - labelH(area)) / rows;
			top = area.top + labelH(area);
		} else {
			cellH = area.height() / (rows + head);
			top = area.top + cellH * head;
		}
		number = Math.max(area.width() * 0.032f, Math.min(area.width() * 0.05f, cellH * 0.24f));
		itemH = Math.min(cellH - number * 1.05f, cellW);
		itemW = cellW * 0.92f;
		if (kind != MISSING && kind != STRANGE && kind != ILLUSIONS) {
			float shapeOf = parts[0].width() / parts[0].height();
			itemH = Math.min(itemH, itemW / shapeOf);
			itemW = itemH * shapeOf;
		}
	}

	private float labelH(RectF area) {
		return area.width() * 0.085f;
	}

	//Smaller copies of the pictures, with the size they have in area. The video is drawn much faster with them.
	void fit(RectF area, float scale) {
		measure(area);
		for (int i = 0; i < pictures.length; i++) {
			int side = (int) Math.ceil(sideOf(i) * scale);
			if (side < pictures[i].getWidth()) pictures[i] = Bitmap.createScaledBitmap(pictures[i], side, side, true);
		}
	}

	private float sideOf(int picture) {
		return Math.min(itemW / parts[picture].width(), itemH / parts[picture].height());
	}

	private float centerX(int i) {
		return left + (i % columns + 0.5f) * cellW;
	}

	//Where the item touches the ground. Item and number stay together in the middle of the cell.
	private float groundY(int i) {
		if (kind == GIFTS) return top + cellH - number * 1.6f;
		float spare = cellH - itemH - number * 1.05f;
		return top + (i / columns + 1) * cellH - number * 1.05f - spare / 2f;
	}

	//Draws the moment ms inside area. Without marks, nothing shows the answer or what was already tried.
	public void draw(Canvas c, RectF area, int ms, boolean withMarks) {
		measure(area);
		boolean found = withMarks && marks[answer] == 3;
		if (kind == GIFTS) {
			drawBoxes(c, ms, withMarks, found);
			return;
		}
		if (kind == PATTERNS) {
			drawPattern(c, area, ms, withMarks, found);
			return;
		}
		if (kind == ILLUSIONS) {
			drawIllusion(c, area, ms, withMarks, found);
			return;
		}
		if (kind == MISSING) drawBelow(c, area, ms);
		for (int i = 0; i < count; i++) drawShadow(c, i, i, 0f, ms, alphaOf(i, withMarks, found));
		for (int i = 0; i < count; i++) drawItem(c, i, i, 0f, ms, alphaOf(i, withMarks, found));
		for (int i = 0; i < count; i++) drawNumber(c, i, alphaOf(i, withMarks, found));
		if (!withMarks) return;
		for (int i = 0; i < count; i++) if (marks[i] == 1) drawCross(c, i);
		if (found) drawRing(c, area, answer, ms);
	}

	//The second picture, without the answer and without numbers.
	private void drawBelow(Canvas c, RectF area, int ms) {
		float half = area.height() / 2f;
		shape.setStyle(Paint.Style.FILL);
		shape.setColor(ink);
		shape.setAlpha(20);
		box.set(area.left, area.top + half + labelH(area) * 0.02f, area.right, area.bottom);
		c.drawRoundRect(box, area.width() * 0.03f, area.width() * 0.03f, shape);
		drawTitle(c, area, area.top, before, GOOD);
		drawTitle(c, area, area.top + half + labelH(area) * 0.12f, after, WRONG);
		for (int i = 0; i < below.length; i++) drawShadow(c, below[i], i, half + number * 0.6f, ms, 255);
		for (int i = 0; i < below.length; i++) drawItem(c, below[i], i, half + number * 0.6f, ms, 255);
	}

	private void drawTitle(Canvas c, RectF area, float y, String s, int color) {
		float h = labelH(area) * 0.8f;
		text.setTextSize(h * 0.66f);
		text.setStyle(Paint.Style.FILL);
		float w = text.measureText(s) / 2f + h * 0.5f;
		shape.setStyle(Paint.Style.FILL);
		shape.setColor(color);
		box.set(area.centerX() - w, y, area.centerX() + w, y + h);
		c.drawRoundRect(box, h / 2f, h / 2f, shape);
		text.setColor(0xFFFFFFFF);
		c.drawText(s, area.centerX(), y + h * 0.73f, text);
	}

	private int alphaOf(int i, boolean withMarks, boolean found) {
		if (!withMarks) return 255;
		if (marks[i] == 1 || marks[i] == 2) return 45;
		if (found && i != answer) return 110;
		return 255;
	}

	//Item i in the place cell, moved down by lower.
	private void drawShadow(Canvas c, int i, int cell, float lower, int ms, int alpha) {
		if (kind == STARS || kind == BUTTERFLIES || kind == FISH || kind == STRANGE) return;
		oval(c, centerX(cell), groundY(cell) + lower - itemH * 0.03f, 1f - lift(i, ms), alpha);
	}

	private void oval(Canvas c, float x, float y, float near, int alpha) {
		float size = 0.6f + 0.4f * near;
		float w = Math.min(itemW, itemH * 1.2f) * 0.42f * size;
		float h = itemH * 0.09f * size;
		shape.setStyle(Paint.Style.FILL);
		shape.setColor(0xFF000000);
		shape.setAlpha(Math.round(70 * size * alpha / 255f));
		box.set(x - w, y - h, x + w, y + h);
		c.drawOval(box, shape);
	}

	private void drawItem(Canvas c, int i, int cell, float lower, int ms, int alpha) {
		int p = look[i];
		RectF part = parts[p];
		float side = sideOf(p);
		float x = centerX(cell);
		float y = groundY(cell) + lower;
		if (kind == FROGS) y -= Math.min(high[i], i < columns ? head : 1f) * cellH * lift(i, ms);
		if (kind == FISH) x += cellW * 0.07f * wave(i, Math.abs(turns[i]) + 1, ms);
		if (kind == FISH || kind == BUTTERFLIES) y += cellH * 0.04f * wave(i, Math.abs(turns[i]) % 5 + 2, ms);
		image.setAlpha(alpha);
		c.save();
		//the origin is the middle of what is seen; a star turns around its own centre, which is a little below
		float middle = kind == STARS ? 0.553f : 0.5f;
		if (kind == MISSING) middle = 1f;
		c.translate(x, y - part.height() * side * (1f - middle));
		c.rotate(angleOf(i, ms));
		if (kind == BUTTERFLIES) c.scale(wingsOf(i, ms), 1f);
		if (kind == FISH && i == answer) c.scale(-1f, 1f);
		float l = -(part.left + part.width() / 2f) * side;
		float t = -(part.top + part.height() * middle) * side;
		box.set(l, t, l + side, t + side);
		c.drawBitmap(pictures[p], null, box, image);
		c.restore();
	}

	//The outline keeps the number readable over the pictures.
	private void drawNumber(Canvas c, int i, int alpha) {
		outlined(c, String.valueOf(i + 1), centerX(i), groundY(i) + number * (kind == GIFTS ? 1.2f : 0.9f), number * 1.1f, alpha);
	}

	private void outlined(Canvas c, String s, float x, float y, float size, int alpha) {
		text.setTextSize(size);
		text.setStyle(Paint.Style.STROKE);
		text.setStrokeWidth(size * 0.27f);
		text.setColor(ground);
		text.setAlpha(alpha);
		c.drawText(s, x, y, text);
		text.setStyle(Paint.Style.FILL);
		text.setColor(ink);
		text.setAlpha(alpha);
		c.drawText(s, x, y, text);
	}

	//The row of numbers with one missing, and the cards to choose from.
	private void drawPattern(Canvas c, RectF area, int ms, boolean withMarks, boolean found) {
		int n = terms.length;
		float w = area.width() / n;
		float side = Math.min(w * 0.88f, area.height() * 0.26f);
		float y = area.top + area.height() * 0.22f;
		float beat = (float) Math.sin(ms % 1500 * Math.PI / 750);
		for (int i = 0; i < n; i++) {
			float x = area.left + (i + 0.5f) * w;
			boolean hole = i == gap;
			float size = side * (hole ? 1.02f + 0.05f * beat : 1f);
			card(c, x, y, size, size, hole ? (found ? GOOD : WRONG) : 0xFF1E88E5, 255);
			centred(c, hole && !found ? "?" : String.valueOf(terms[i]), x, y, size * 0.5f, size * 0.86f, 0xFFFFFFFF, 255);
		}
		for (int i = 0; i < count; i++) {
			float x = centerX(i);
			float cy = top + (i / columns + 0.5f) * cellH;
			int alpha = alphaOf(i, withMarks, found);
			boolean right = found && i == answer;
			card(c, x, cy, itemW, itemH, right ? GOOD : 0xFFFFFFFF, alpha);
			centred(c, labelOf(i), x, cy, number, itemW * 0.86f, right ? 0xFFFFFFFF : 0xFF26262B, alpha);
			if (withMarks && marks[i] == 1) cross(c, x, cy, itemH * 0.3f);
		}
	}

	private void card(Canvas c, float x, float y, float w, float h, int color, int alpha) {
		float r = Math.min(w, h) * 0.2f;
		shape.setStyle(Paint.Style.FILL);
		shape.setColor(0xFF000000);
		shape.setAlpha(40 * alpha / 255);
		box.set(x - w / 2f, y - h / 2f + h * 0.05f, x + w / 2f, y + h / 2f + h * 0.05f);
		c.drawRoundRect(box, r, r, shape);
		shape.setColor(color);
		shape.setAlpha(alpha);
		box.offset(0f, -h * 0.05f);
		c.drawRoundRect(box, r, r, shape);
	}

	//Text in the middle of a card, smaller when it does not fit in max.
	private void centred(Canvas c, String s, float x, float y, float size, float max, int color, int alpha) {
		text.setStyle(Paint.Style.FILL);
		text.setTextSize(size);
		float w = text.measureText(s);
		if (w > max) text.setTextSize(size * max / w);
		text.setColor(color);
		text.setAlpha(alpha);
		c.drawText(s, x, y - (text.ascent() + text.descent()) / 2f, text);
	}

	//Four illusions. After the right answer the trap fades, and everybody sees that the others are equal.
	private void drawIllusion(Canvas c, RectF area, int ms, boolean withMarks, boolean found) {
		float trap = found ? 0.1f : 1f;
		if (trick == 2) drawGreys(c, area, ms, found);
		for (int i = 0; i < count; i++) {
			int alpha = withMarks && (marks[i] == 1 || marks[i] == 2) ? 45 : 255;
			float x = centerX(i);
			float y = top + (i / columns + 0.5f) * cellH;
			if (trick == 0) drawRound(c, i, x, y - number * 0.5f, ms, alpha, trap);
			if (trick == 1) drawArrows(c, i, x + cellW * 0.05f, y, ms, alpha, trap);
			if (trick == 2) drawGrey(c, i, x, y, alpha);
			if (trick == 3) drawHatched(c, i, x + cellW * 0.05f, y, ms, alpha, trap);
			if (trick == 0) outlined(c, labelOf(i), x, top + (i / columns + 1) * cellH - number * 0.4f, number * 1.1f, alpha);
			if (trick == 1 || trick == 3) outlined(c, labelOf(i), left + cellW * 0.05f, y + number * 0.4f, number * 1.1f, alpha);
			if (withMarks && marks[i] == 1) cross(c, x, y, Math.min(cellW, cellH) * 0.2f);
		}
		if (!found) return;
		shape.setStyle(Paint.Style.STROKE);
		shape.setColor(GOOD);
		shape.setStrokeWidth(area.width() * 0.012f);
		float x = left + answer % columns * cellW, y = top + answer / columns * cellH, m = area.width() * 0.008f;
		box.set(x + m, y + m, x + cellW - m, y + cellH - m);
		c.drawRoundRect(box, m * 4f, m * 4f, shape);
	}

	//Balls in the middle of others: near large ones they look smaller, near small ones they look bigger.
	private void drawRound(Canvas c, int i, float x, float y, int ms, int alpha, float trap) {
		float unit = Math.min(cellW, cellH - number * 1.3f) * 0.5f / 3.95f;
		float r = unit * (i == answer ? 1.24f - 0.05f * hard : 1f);
		boolean large = flag[i];
		int n = large ? 6 : 9;
		float far = unit * (large ? 2.75f : 1.75f), small = unit * (large ? 1.15f : 0.38f);
		shape.setStyle(Paint.Style.FILL);
		shape.setColor(0xFF1E88E5);
		shape.setAlpha(Math.round(alpha * trap));
		double turn = 2 * Math.PI * (ms % LOOP) / LOOP * (i % 2 == 0 ? 1 : -1);
		for (int k = 0; k < n; k++) {
			double a = turn + 2 * Math.PI * k / n;
			c.drawCircle(x + far * (float) Math.cos(a), y + far * (float) Math.sin(a), small, shape);
		}
		shape.setColor(0xFFFB8C00);
		shape.setAlpha(alpha);
		c.drawCircle(x, y, r, shape);
	}

	//Lines with moving tips: open tips make the line look longer, closed ones make it look shorter.
	private void drawArrows(Canvas c, int i, float x, float y, int ms, int alpha, float trap) {
		float half = cellW * 0.27f * (i == answer ? 1.13f - 0.025f * hard : 1f);
		x += cellW * 0.05f * (phase[i] * 2f - 1f);
		float tip = Math.min(cellH * 0.3f, cellW * 0.09f);
		float open = tip * wave(i, 2 + i % 3, ms);
		shape.setStyle(Paint.Style.STROKE);
		shape.setStrokeWidth(cellW * 0.012f);
		shape.setColor(WRONG);
		shape.setAlpha(Math.round(alpha * trap));
		for (int end = -1; end <= 1; end += 2) {
			float ex = x + end * half;
			c.drawLine(ex, y, ex + end * open, y - tip, shape);
			c.drawLine(ex, y, ex + end * open, y + tip, shape);
		}
		shape.setColor(ink);
		shape.setAlpha(alpha);
		c.drawLine(x - half, y, x + half, y, shape);
	}

	//Behind the grey squares, light and dark move from side to side.
	private void drawGreys(Canvas c, RectF area, int ms, boolean found) {
		shape.setStyle(Paint.Style.FILL);
		shape.setColor(0xFFFFFFFF);
		if (found) {
			shape.setColor(0xFFDADADA);
		} else {
			float w = area.width();
			LinearGradient g = new LinearGradient(area.left, 0, area.left + w, 0, new int[] {0xFF2A2A2A, 0xFFF2F2F2, 0xFF2A2A2A}, null, Shader.TileMode.REPEAT);
			Matrix m = new Matrix();
			m.setTranslate(w * (ms % LOOP) / LOOP, 0);
			g.setLocalMatrix(m);
			shape.setShader(g);
		}
		c.drawRoundRect(area, area.width() * 0.03f, area.width() * 0.03f, shape);
		shape.setShader(null);
	}

	private void drawGrey(Canvas c, int i, float x, float y, int alpha) {
		int level = i == answer ? 0x80 + 38 - 8 * hard : 0x80;
		float half = Math.min(cellW, cellH) * 0.33f;
		shape.setStyle(Paint.Style.FILL);
		shape.setColor(0xFF000000 | level << 16 | level << 8 | level);
		shape.setAlpha(alpha);
		box.set(x - half, y - half, x + half, y + half);
		c.drawRect(box, shape);
		centred(c, labelOf(i), x, y, half * 0.8f, half * 1.6f, 0xFF000000, alpha);
	}

	//Straight lines that look crooked because of the small strokes across them.
	private void drawHatched(Canvas c, int i, float x, float y, int ms, int alpha, float trap) {
		float half = cellW * 0.4f;
		float tilt = i == answer ? (4.2f - 0.7f * hard) * (seed % 2 == 0 ? 1 : -1) : 0f;
		c.save();
		c.rotate(tilt, x, y);
		shape.setStyle(Paint.Style.STROKE);
		shape.setColor(ink);
		shape.setStrokeWidth(cellW * 0.007f);
		shape.setAlpha(Math.round(alpha * trap));
		float space = cellW * 0.05f, long1 = Math.min(cellH * 0.3f, cellW * 0.045f);
		float move = space * ((ms * 6L % LOOP) / (float) LOOP);
		float lean = long1 * (flag[i] ? 0.75f : -0.75f);
		for (float p = -half + move; p <= half; p += space) c.drawLine(x + p - lean, y - long1, x + p + lean, y + long1, shape);
		shape.setStrokeWidth(cellW * 0.011f);
		shape.setAlpha(alpha);
		c.drawLine(x - half, y, x + half, y, shape);
		c.restore();
	}

	private void drawCross(Canvas c, int i) {
		cross(c, centerX(i), groundY(i) - itemH / 2f, itemH * 0.26f);
	}

	private void cross(Canvas c, float x, float y, float r) {
		shape.setStyle(Paint.Style.STROKE);
		shape.setStrokeWidth(r * 0.5f);
		shape.setColor(WRONG);
		c.drawLine(x - r, y - r, x + r, y + r, shape);
		c.drawLine(x - r, y + r, x + r, y - r, shape);
	}

	private void drawRing(Canvas c, RectF area, int i, int ms) {
		if (kind == MISSING) {
			//the places are narrow, and a circle would cut the number
			shape.setStyle(Paint.Style.STROKE);
			shape.setColor(GOOD);
			shape.setStrokeWidth(area.width() * 0.01f);
			box.set(centerX(i) - cellW * 0.48f, groundY(i) - itemH * 1.06f, centerX(i) + cellW * 0.48f, groundY(i) + number * 1.15f);
			c.drawRoundRect(box, cellW * 0.14f, cellW * 0.14f, shape);
			return;
		}
		float beat = (float) Math.sin(ms % 1000 * Math.PI / 500);
		float tall = itemH + number; //the number stays inside too
		float r = Math.max(Math.min(itemW, itemH * 1.3f), tall) * (0.6f + 0.02f * beat);
		shape.setStyle(Paint.Style.STROKE);
		shape.setColor(GOOD);
		shape.setStrokeWidth(itemH * 0.1f);
		//in the columns at the sides the circle must not leave the picture
		r = Math.min(r, cellW / 2f + area.width() * 0.02f - itemH * 0.05f);
		c.drawCircle(centerX(i), groundY(i) + number - tall / 2f, r, shape);
	}

	//The ball is shown at the start; then the boxes change places, two at a time, and stop.
	private void drawBoxes(Canvas c, int ms, boolean withMarks, boolean found) {
		int t = ms % LOOP;
		int changes = slots.length - 1;
		boolean stopped = t >= SWAPS_TO;
		float at = Math.max(0f, Math.min(changes, (t - SWAPS_FROM) * changes / (float) (SWAPS_TO - SWAPS_FROM)));
		int step = Math.min(changes - 1, (int) at);
		float u = at - step;
		u = u * u * (3f - 2f * u);
		float y = groundY(0);
		float up = 0f;
		if (t < 1700) up = Math.min(1f, Math.min(Math.max(0, t - 200), Math.max(0, 1700 - t)) / 300f);
		if (found && stopped) up = Math.min(1f, Math.min(t - SWAPS_TO, LOOP - t) / 300f);
		//those that go behind are drawn first
		for (int layer = -1; layer <= 1; layer++) {
			for (int b = 0; b < count; b++) {
				int from = slots[step][b], to = slots[step + 1][b];
				if (Integer.signum(to - from) != layer) continue;
				float arc = (float) Math.sin(Math.PI * u) * layer;
				float x = left + (from + (to - from) * u + 0.5f) * cellW;
				float size = 1f + 0.12f * arc;
				float base = y + itemH * 0.22f * arc;
				int alpha = stopped ? alphaOf(to, withMarks, found) : 255;
				float open = b == ballBox ? up : 0f;
				oval(c, x, base - itemH * 0.03f, 1f, alpha);
				if (open > 0f) picture(c, 1, x, base, itemH * 0.5f, 255);
				picture(c, 0, x, base - itemH * 0.75f * open, itemH * size, alpha);
			}
		}
		if (!stopped) return;
		for (int i = 0; i < count; i++) {
			drawNumber(c, i, alphaOf(i, withMarks, found));
			if (withMarks && marks[i] == 1) drawCross(c, i);
		}
		if (found) {
			shape.setStyle(Paint.Style.STROKE);
			shape.setColor(GOOD);
			shape.setStrokeWidth(itemH * 0.06f);
			c.drawCircle(centerX(answer), y - itemH * 0.25f, itemH * 0.35f, shape);
		}
	}

	//Picture p standing on base, inside a square of side size.
	private void picture(Canvas c, int p, float x, float base, float size, int alpha) {
		RectF part = parts[p];
		float side = size / Math.max(part.width(), part.height());
		float l = x - (part.left + part.width() / 2f) * side;
		float t = base - part.bottom * side;
		box.set(l, t, l + side, t + side);
		image.setAlpha(alpha);
		c.drawBitmap(pictures[p], null, box, image);
	}

	RectF areaOf(int width, int height) {
		float edge = width * 0.02f;
		return new RectF(edge, edge, width - edge, height - edge);
	}

	int indexAt(float x, float y, int width, int height) {
		RectF area = areaOf(width, height);
		if (!area.contains(x, y)) return -1;
		//the boxes only have a number after they stop
		if (kind == GIFTS && time % LOOP < SWAPS_TO) return -1;
		measure(area);
		//the space above the first row belongs to nobody
		if (y < top || y > top + rows * cellH) return -1;
		int column = Math.min(columns - 1, (int) ((x - left) / cellW));
		int row = Math.min(rows - 1, (int) ((y - top) / cellH));
		return row * columns + column;
	}

	void removeHalf() {
		ArrayList<Integer> wrong = new ArrayList<Integer>();
		for (int i = 0; i < count; i++) if (i != answer && marks[i] == 0) wrong.add(i);
		Collections.shuffle(wrong, new Random(seed + 1));
		for (int i = 0; i < wrong.size() / 2; i++) marks[wrong.get(i)] = 2;
	}
}

private static class SceneDrawable extends Drawable {
	private final Scene scene;
	private final int radius;
	private final Paint back = new Paint(Paint.ANTI_ALIAS_FLAG);

	SceneDrawable(Scene scene, int radius) {
		this.scene = scene;
		this.radius = radius;
		back.setColor(scene.ground);
	}

	@Override
	public void draw(Canvas c) {
		int w = getBounds().width();
		int h = getBounds().height();
		c.drawRoundRect(new RectF(0, 0, w, h), radius, radius, back);
		scene.draw(c, scene.areaOf(w, h), scene.time, true);
	}

	@Override
	public void setAlpha(int alpha) {
	}

	@Override
	public void setColorFilter(ColorFilter filter) {
	}

	@Override
	public int getOpacity() {
		return PixelFormat.TRANSLUCENT;
	}
}
#End If
