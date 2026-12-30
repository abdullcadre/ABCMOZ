B4A=true
Group=Default Group
ModulesStructureVersion=1
Type=StaticCode
Version=14.2
@EndOfDesignText@
'Draws a challenge: many frogs or balls that move, and only one that does not.
'Everything depends on the seed and on the time, and repeats every 12 seconds, so the same challenge can be drawn again anywhere.
Sub Process_Globals
	Private Native As JavaObject
	Public Const MARK_WRONG As Int = 1
	Public Const MARK_REMOVED As Int = 2
	Public Const MARK_FOUND As Int = 3
End Sub

Private Sub Prepare
	If Native.IsInitialized = False Then Native.InitializeStatic(Application.PackageName & ".challengescene")
End Sub

'Kind: frogs or balls. The same Seed always gives the same challenge.
Public Sub Create (Kind As String, Columns As Int, Rows As Int, Level As Int, Seed As Int, Picture As B4XBitmap, NumberFont As B4XFont) As Object
	Prepare
	Dim face As Typeface = NumberFont.ToNativeFont
	Return Native.RunMethod("createScene", Array(Kind, Columns, Rows, Level, Seed, Picture, face, Theme.Dark))
End Sub

'The scene becomes the background of Part, so there is only one view for all the pictures.
Public Sub ShowIn (Part As B4XView, Scene As Object, Radius As Int)
	Native.RunMethod("showScene", Array(Part, Scene, Radius))
End Sub

Public Sub SetTime (Part As B4XView, Scene As Object, Milliseconds As Int)
	Native.RunMethod("setTime", Array(Part, Scene, Milliseconds))
End Sub

'Number of the one that does not move. The numbers start at 1.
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

public static Scene createScene(String kind, int columns, int rows, int level, int seed, Bitmap picture, Typeface font, boolean dark) {
	return new Scene(kind.equals("frogs"), columns, rows, level, seed, picture, font, dark);
}

public static void showScene(View part, Scene scene, int radius) {
	part.setBackground(new SceneDrawable(scene, radius));
}

public static void setTime(View part, Scene scene, int ms) {
	scene.time = ms;
	part.invalidate();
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
	private static final int GOOD = 0xFF1FA855;
	private static final int WRONG = 0xFFDE3A1F;
	//the part of each picture that is not empty
	private static final RectF FROG = new RectF(7 / 288f, 32 / 288f, 282 / 288f, 257 / 288f);
	private static final RectF BALL = new RectF(11 / 288f, 6 / 288f, 278 / 288f, 281 / 288f);

	final boolean frogs;
	final int columns, rows, count, answer, seed;
	final int[] marks;
	int time;
	private final Bitmap picture;
	private final float[][] jumps; //when each jump starts
	private final float[] air; //how long each jump takes
	private final float[] high; //height of the jump, in rows
	private final int[] turns; //turns in each loop; negative goes to the left
	private final float[] angle;
	private final int ground, ink;
	private final float head; //free space above the first row, in rows
	private final Paint image = new Paint(Paint.ANTI_ALIAS_FLAG | Paint.FILTER_BITMAP_FLAG);
	private final Paint shape = new Paint(Paint.ANTI_ALIAS_FLAG);
	private final Paint text = new Paint(Paint.ANTI_ALIAS_FLAG);
	private final RectF box = new RectF();
	//sizes of the last drawing
	private float left, top, cellW, cellH, itemW, itemH, number;

	Scene(boolean frogs, int columns, int rows, int level, int seed, Bitmap picture, Typeface font, boolean dark) {
		this.frogs = frogs;
		this.columns = columns;
		this.rows = rows;
		this.seed = seed;
		this.picture = picture;
		count = columns * rows;
		marks = new int[count];
		jumps = new float[count][];
		air = new float[count];
		high = new float[count];
		turns = new int[count];
		angle = new float[count];
		head = frogs ? 0.6f : 0.08f;
		if (frogs) ground = dark ? 0xFF1B2A3A : 0xFFDDF1FF;
		else ground = dark ? 0xFF23331F : 0xFFCDE8B5;
		ink = dark ? 0xFFF5F6F7 : 0xFF26262B;
		text.setTypeface(font);
		text.setTextAlign(Paint.Align.CENTER);
		text.setStrokeJoin(Paint.Join.ROUND);
		shape.setStrokeCap(Paint.Cap.ROUND);
		Random r = new Random(seed);
		answer = r.nextInt(count);
		for (int i = 0; i < count; i++) {
			//the first levels move more often, so the one that is still is easier to see
			int jumpCount = (level <= 3 ? 7 : 6) + r.nextInt(3);
			float period = LOOP / (float) jumpCount;
			float first = r.nextFloat() * LOOP;
			jumps[i] = new float[jumpCount];
			for (int j = 0; j < jumpCount; j++) jumps[i][j] = (first + (j + r.nextFloat() * 0.3f) * period) % LOOP;
			air[i] = period * 0.5f;
			high[i] = 0.75f + r.nextFloat() * 0.35f;
			int speed = (level <= 3 ? 4 : 2) + r.nextInt(5);
			turns[i] = r.nextBoolean() ? speed : -speed;
			angle[i] = r.nextFloat() * 360f;
		}
	}

	//From 0, on the ground, to 1, at the top of the jump.
	float lift(int i, int ms) {
		if (!frogs || i == answer) return 0f;
		float now = ms % LOOP;
		for (float start : jumps[i]) {
			float u = ((now - start + LOOP) % LOOP) / air[i];
			if (u < 1f) return 4f * u * (1f - u);
		}
		return 0f;
	}

	float angleOf(int i, int ms) {
		if (i == answer) return angle[i];
		return (angle[i] + 360f * turns[i] * (ms % LOOP) / LOOP) % 360f;
	}

	private void measure(RectF area) {
		left = area.left;
		cellW = area.width() / columns;
		cellH = area.height() / (rows + head);
		top = area.top + cellH * head;
		number = Math.max(area.width() * 0.032f, Math.min(area.width() * 0.05f, cellH * 0.24f));
		RectF part = frogs ? FROG : BALL;
		float shapeOf = part.width() / part.height();
		itemH = Math.min(cellH - number * 1.05f, cellW * 0.92f / shapeOf);
		itemW = itemH * shapeOf;
	}

	private float centerX(int i) {
		return left + (i % columns + 0.5f) * cellW;
	}

	//Where the item touches the ground. Item and number stay together in the middle of the cell.
	private float groundY(int i) {
		float spare = cellH - itemH - number * 1.05f;
		return top + (i / columns + 1) * cellH - number * 1.05f - spare / 2f;
	}

	//Draws the moment ms inside area. Without marks, nothing shows the answer or what was already tried.
	public void draw(Canvas c, RectF area, int ms, boolean withMarks) {
		measure(area);
		boolean found = withMarks && marks[answer] == 3;
		for (int i = 0; i < count; i++) drawShadow(c, i, ms, alphaOf(i, withMarks, found));
		for (int i = 0; i < count; i++) drawItem(c, i, ms, alphaOf(i, withMarks, found));
		for (int i = 0; i < count; i++) drawNumber(c, i, alphaOf(i, withMarks, found));
		if (!withMarks) return;
		for (int i = 0; i < count; i++) if (marks[i] == 1) drawCross(c, i);
		if (found) drawRing(c, area, answer, ms);
	}

	private int alphaOf(int i, boolean withMarks, boolean found) {
		if (!withMarks) return 255;
		if (marks[i] == 1 || marks[i] == 2) return 45;
		if (found && i != answer) return 110;
		return 255;
	}

	private void drawShadow(Canvas c, int i, int ms, int alpha) {
		float size = 1f - 0.5f * lift(i, ms);
		float w = itemW * 0.42f * size;
		float h = itemH * 0.09f * size;
		float x = centerX(i);
		float y = groundY(i) - itemH * 0.03f;
		shape.setStyle(Paint.Style.FILL);
		shape.setColor(0xFF000000);
		shape.setAlpha(Math.round(70 * size * alpha / 255f));
		box.set(x - w, y - h, x + w, y + h);
		c.drawOval(box, shape);
	}

	private void drawItem(Canvas c, int i, int ms, int alpha) {
		RectF part = frogs ? FROG : BALL;
		float side = itemW / part.width();
		float x = centerX(i);
		float y = groundY(i);
		if (frogs) {
			float up = high[i] * cellH;
			//the first row has less space above
			if (i < columns) up = Math.min(up, y - itemH - top + cellH * head);
			y -= up * lift(i, ms);
		}
		float l = x - (part.left + part.width() / 2f) * side;
		float t = y - part.bottom * side;
		box.set(l, t, l + side, t + side);
		image.setAlpha(alpha);
		if (frogs) {
			c.drawBitmap(picture, null, box, image);
		} else {
			c.save();
			c.rotate(angleOf(i, ms), x, y - itemH / 2f);
			c.drawBitmap(picture, null, box, image);
			c.restore();
		}
	}

	//The outline keeps the number readable over a frog.
	private void drawNumber(Canvas c, int i, int alpha) {
		String s = String.valueOf(i + 1);
		float x = centerX(i);
		float y = groundY(i) + number * 0.9f;
		text.setTextSize(number * 1.1f);
		text.setStyle(Paint.Style.STROKE);
		text.setStrokeWidth(number * 0.3f);
		text.setColor(ground);
		text.setAlpha(alpha);
		c.drawText(s, x, y, text);
		text.setStyle(Paint.Style.FILL);
		text.setColor(ink);
		text.setAlpha(alpha);
		c.drawText(s, x, y, text);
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
		float r = Math.max(itemW, tall) * (0.6f + 0.02f * beat);
		shape.setStyle(Paint.Style.STROKE);
		shape.setColor(GOOD);
		shape.setStrokeWidth(itemH * 0.1f);
		//in the columns at the sides the circle must not leave the picture
		r = Math.min(r, cellW / 2f + area.width() * 0.02f - itemH * 0.05f);
		c.drawCircle(centerX(i), groundY(i) + number - tall / 2f, r, shape);
	}

	RectF areaOf(int width, int height) {
		float edge = width * 0.02f;
		return new RectF(edge, edge, width - edge, height - edge);
	}

	int indexAt(float x, float y, int width, int height) {
		RectF area = areaOf(width, height);
		if (!area.contains(x, y)) return -1;
		measure(area);
		int column = Math.min(columns - 1, (int) ((x - left) / cellW));
		//the space above the first row belongs to nobody
		if (y < top) return -1;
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
