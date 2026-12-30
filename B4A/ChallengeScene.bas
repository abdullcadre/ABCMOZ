B4A=true
Group=Default Group
ModulesStructureVersion=1
Type=StaticCode
Version=14.2
@EndOfDesignText@
'The challenges: many things that move, and only one that is different. This module has their levels, texts and drawing.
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
	For Each name As String In Regex.Split(",", PicturesOf(GameId, Level, Seed))
		Dim bmp As B4XBitmap = PictureOf(name)
		list1.Add(bmp)
	Next
	Dim face As Typeface = Typeface.LoadFromAssets("fredoka-semibold.ttf")
	Return Native.RunMethod("createScene", Array(GameId, columns, rows, Level, Seed, list1, face, Dark, Lang.T("BEFORE"), Lang.T("AFTER")))
End Sub

Private Sub PictureOf (Name As String) As B4XBitmap
	If Pictures.IsInitialized = False Then Pictures.Initialize
	If Pictures.ContainsKey(Name) = False Then Pictures.Put(Name, xui.LoadBitmapResize(File.DirAssets, Name & ".png", 288, 288, True))
	Return Pictures.Get(Name)
End Sub

'Columns x rows. From 42 to 54, so that it is hard to find and each one still has space for the finger of a child.
Private Sub GridOf (GameId As String, Level As Int) As String
	If GameId = "gifts" Then
		If Level <= 3 Then Return "3x1"
		If Level <= 7 Then Return "4x1"
		Return "5x1"
	End If
	'here some places are empty from the start
	If GameId = "missing" And Level <= 5 Then Return "6x8"
	If GameId = "missing" Then Return "6x9"
	If Level <= 3 Then Return "6x7"
	If Level <= 6 Then Return "6x8"
	Return "6x9"
End Sub

Private Sub PicturesOf (GameId As String, Level As Int, Seed As Int) As String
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
			Return "chicken,elephant,butterfly,turtle,parrot,duck,sheep,monkey,cat,zebra,lion,rabbit"
	End Select
	'the two pictures look more like each other in the last levels
	Dim pairs() As String = Array As String("sheep,goat", "zebra,horse", "lemon,orange", "cow,buffalo", "apple,strawberry", "cat,tiger", "orange,mango", "apple,cherry", "lion,dog", "rabbit,dog")
	Dim pair() As String = Regex.Split(",", pairs(Level - 1))
	If Seed Mod 2 = 0 Then Return pair(1) & "," & pair(0)
	Return pair(0) & "," & pair(1)
End Sub

Public Sub QuestionOf (GameId As String) As String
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
			Return Lang.T("Who vanished between before and after?")
		Case "gifts"
			Return Lang.T("Which box has the ball?")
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
			Return Lang.T("Nobody vanished here. Try another place!")
		Case "gifts"
			Return Lang.T("It is not in this one. Try another!")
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
import android.graphics.Paint;
import android.graphics.PixelFormat;
import android.graphics.RectF;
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
	static final int FROGS = 0, BALLS = 1, STARS = 2, BUTTERFLIES = 3, FISH = 4, STRANGE = 5, MISSING = 6, GIFTS = 7;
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
	private final int[] look; //picture of each item, or -1 in an empty place
	private final float[][] jumps; //when each jump starts
	private final float[] air; //how long each jump takes
	private final float[] high; //height of the jump, in rows
	private final int[] turns; //turns, or flaps, in each loop; negative goes to the left
	private final float[] phase; //from 0 to 1
	private int[][] slots; //place of each box after each change
	private int ballBox;
	private final String before, after;
	private final float head; //free space above the first row, in rows
	private final Paint image = new Paint(Paint.ANTI_ALIAS_FLAG | Paint.FILTER_BITMAP_FLAG);
	private final Paint shape = new Paint(Paint.ANTI_ALIAS_FLAG);
	private final Paint text = new Paint(Paint.ANTI_ALIAS_FLAG);
	private final RectF box = new RectF();
	//sizes of the last drawing
	private float left, top, cellW, cellH, itemW, itemH, number;

	Scene(String name, int columns, int rows, int level, int seed, java.util.List list, Typeface font, boolean dark, String before, String after) {
		kind = java.util.Arrays.asList("frogs", "balls", "stars", "butterflies", "fish", "strange", "missing", "gifts").indexOf(name);
		this.columns = columns;
		this.rows = rows;
		this.seed = seed;
		this.before = before;
		this.after = after;
		count = columns * rows;
		pictures = new Bitmap[list.size()];
		parts = new RectF[pictures.length];
		for (int i = 0; i < pictures.length; i++) {
			pictures[i] = (Bitmap) list.get(i);
			parts[i] = visiblePart(pictures[i]);
		}
		marks = new int[count];
		look = new int[count];
		jumps = new float[count][];
		air = new float[count];
		high = new float[count];
		turns = new int[count];
		phase = new float[count];
		head = kind == FROGS ? 0.35f : kind == MISSING ? 0.6f : 0.08f;
		int[] lightColors = {0xFFDDF1FF, 0xFFCDE8B5, 0xFFE9E6FB, 0xFFE3F3D9, 0xFFCFEDF6, 0xFFFFF1E0, 0xFFE6F3DC, 0xFFFFF1E0};
		int[] darkColors = {0xFF1B2A3A, 0xFF23331F, 0xFF28243F, 0xFF23331F, 0xFF12303A, 0xFF3A2F24, 0xFF23331F, 0xFF3A2F24};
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
			air[i] = 560 + r.nextInt(200);
			high[i] = 0.26f + r.nextFloat() * 0.16f;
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
			if (kind == MISSING) look[i] = r.nextInt(pictures.length);
			if (kind == STRANGE && i == answer) look[i] = 1;
		}
		if (kind == MISSING) {
			ArrayList<Integer> places = new ArrayList<Integer>();
			for (int i = 0; i < count; i++) if (i != answer) places.add(i);
			Collections.shuffle(places, r);
			int empty = count <= 48 ? 6 : 8;
			for (int i = 0; i < empty; i++) look[places.get(i)] = -1;
		}
		if (kind == GIFTS) mixBoxes(r, 3 + level * 7 / 10);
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

	//0 before, 1 after, -1 in the moment without pictures between them.
	static int momentOf(int ms) {
		int t = ms % 6000;
		if (t < 2600) return 0;
		if (t >= 3000 && t < 5600) return 1;
		return -1;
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
		cellH = area.height() / (rows + head);
		top = area.top + cellH * head;
		number = Math.max(area.width() * 0.032f, Math.min(area.width() * 0.05f, cellH * 0.24f));
		itemH = Math.min(cellH - number * 1.05f, cellW);
		itemW = cellW * 0.92f;
		if (kind != MISSING && kind != STRANGE) {
			float shapeOf = parts[0].width() / parts[0].height();
			itemH = Math.min(itemH, itemW / shapeOf);
			itemW = itemH * shapeOf;
		}
	}

	//Smaller copies of the pictures, with the size they have in area. The video is drawn much faster with them.
	void fit(RectF area) {
		measure(area);
		for (int i = 0; i < pictures.length; i++) {
			int side = (int) Math.ceil(sideOf(i));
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
		int moment = momentOf(ms);
		if (kind != MISSING || moment >= 0) {
			for (int i = 0; i < count; i++) if (isHere(i, moment)) drawShadow(c, i, ms, alphaOf(i, withMarks, found));
			for (int i = 0; i < count; i++) if (isHere(i, moment)) drawItem(c, i, ms, alphaOf(i, withMarks, found));
		}
		for (int i = 0; i < count; i++) drawNumber(c, i, alphaOf(i, withMarks, found));
		if (kind == MISSING && moment >= 0) drawMoment(c, area, moment);
		if (!withMarks) return;
		for (int i = 0; i < count; i++) if (marks[i] == 1) drawCross(c, i);
		if (found) drawRing(c, area, answer, ms);
	}

	private boolean isHere(int i, int moment) {
		return look[i] >= 0 && !(kind == MISSING && moment == 1 && i == answer);
	}

	private int alphaOf(int i, boolean withMarks, boolean found) {
		if (!withMarks) return 255;
		if (marks[i] == 1 || marks[i] == 2) return 45;
		if (found && i != answer) return 110;
		return 255;
	}

	private void drawShadow(Canvas c, int i, int ms, int alpha) {
		if (kind == STARS || kind == BUTTERFLIES || kind == FISH) return;
		oval(c, centerX(i), groundY(i) - itemH * 0.03f, 1f - lift(i, ms), alpha);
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

	private void drawItem(Canvas c, int i, int ms, int alpha) {
		int p = look[i];
		RectF part = parts[p];
		float side = sideOf(p);
		float x = centerX(i);
		float y = groundY(i);
		if (kind == FROGS) y -= Math.min(high[i], i < columns ? head : 1f) * cellH * lift(i, ms);
		if (kind == FISH) x += cellW * 0.07f * wave(i, Math.abs(turns[i]) + 1, ms);
		if (kind == FISH || kind == BUTTERFLIES) y += cellH * 0.04f * wave(i, Math.abs(turns[i]) % 5 + 2, ms);
		image.setAlpha(alpha);
		c.save();
		//the origin is the middle of what is seen; a star turns around its own centre, which is a little below
		float middle = kind == STARS ? 0.553f : 0.5f;
		if (kind == STRANGE) middle = 1f;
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

	private void drawMoment(Canvas c, RectF area, int moment) {
		String s = moment == 0 ? before : after;
		float h = cellH * 0.46f;
		float y = area.top + cellH * 0.04f;
		text.setTextSize(h * 0.62f);
		text.setStyle(Paint.Style.FILL);
		float w = text.measureText(s) / 2f + h * 0.5f;
		shape.setStyle(Paint.Style.FILL);
		shape.setColor(moment == 0 ? GOOD : WRONG);
		box.set(area.centerX() - w, y, area.centerX() + w, y + h);
		c.drawRoundRect(box, h / 2f, h / 2f, shape);
		text.setColor(0xFFFFFFFF);
		c.drawText(s, area.centerX(), y + h * 0.72f, text);
	}

	private void drawCross(Canvas c, int i) {
		float x = centerX(i);
		float y = groundY(i) - itemH / 2f;
		float r = itemH * 0.26f;
		shape.setStyle(Paint.Style.STROKE);
		shape.setStrokeWidth(itemH * 0.13f);
		shape.setColor(WRONG);
		c.drawLine(x - r, y - r, x + r, y + r, shape);
		c.drawLine(x - r, y + r, x + r, y - r, shape);
	}

	private void drawRing(Canvas c, RectF area, int i, int ms) {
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
