extends Control
class_name helpPageClass ##Pause 창의 도움말 한 장. 게임에 나오는 그림에 짧은 말을 붙임

const PEOPLE:String = "res://battle/battleScenes/vojnikClass/characters/"
const FACE:Rect2 = Rect2(118, 246, 288, 288) ##인물 그림에서 윗몸
const INK:Color = Color(0.95, 0.97, 0.93)
const HEAD:Color = Color8(214, 199, 92) ##МК-52의 노란 인쇄를 조금 밝게
const LINE:Color = minimapClass.LINE
const HEADSIZE:int = 22
const TEXTSIZE:int = 21
const PICTURE:float = 112
const ROW:float = 45
const ICONWIDTH:float = 104

##그림, 기울기(도), 말
const POSES:Array = [["thugA_front_shot", 0, "쏜다"], ["thugB_front_idle", 9, "다가온다"], ["thugA_front_idle", -14, "던진다"], ["thugB_back_idle", 0, "달아난다"], ["boss_front_idle", 0, "쉰다"]]

func _process(_delta:float)->void:
	if is_visible_in_tree():
		queue_redraw() ##깜빡이는 것 때문에

func _draw()->void:
	var step:float = size.x / 6
	write(Vector2(0, 20), "적의 자세 = 다음에 할 일", HEADSIZE, HEAD)
	write(Vector2(step * 5, 20), "등이 보이면", HEADSIZE, HEAD)
	for i in POSES.size():
		drawPerson(Vector2(step * i, 32), POSES[i][0], POSES[i][1], Color.WHITE)
		write(Vector2(step * i, 166), POSES[i][2], TEXTSIZE, INK)
	drawGrenade(Vector2(step * 2 + PICTURE - 34, 36))
	drawPerson(Vector2(step * 5, 32), "thugA_back_shot", 0, Color(1, 0.62, 0.56))
	write(Vector2(step * 5, 166), "피해 두 배", TEXTSIZE, INK)
	draw_line(Vector2(step * 5 - 14, 30), Vector2(step * 5 - 14, 172), INK * Color(1, 1, 1, 0.25), 1)
	var top:float = 212
	var column:float = size.x / 3
	write(Vector2(0, top), "조작 (한 차례에 하나)", HEADSIZE, HEAD)
	write(Vector2(column, top), "둘러보기", HEADSIZE, HEAD)
	write(Vector2(column * 2, top), "읽는 법", HEADSIZE, HEAD)
	var icons:Array[Callable] = [iconAlly, iconCover, iconFoe, iconKey.bind("endKey"), iconWheel, iconCamera, iconMap, iconKey.bind("supportKey"), iconGauge, iconHp, iconSides, iconHazards]
	var words:Array[String] = ["눌러서 고르기", "파란 곳으로 이동", "빨간 적을 쏘기", "차례 넘기기", "앞뒤로 가기", "뒤돌아보기", "배치도를 눌러 가기", "고른 칸 쓸어버리기", "엄폐. 많으면 덜 맞음", "남은 체력", "아군과 적", "겨누는 적, 수류탄"]
	for i in icons.size():
		var spot:Vector2 = Vector2(column * floorf(i / 4.0), top + 14 + ROW * (i % 4))
		icons[i].call(spot + Vector2(ICONWIDTH / 2, ROW / 2))
		write(spot + Vector2(ICONWIDTH + 12, ROW / 2 + 8), words[i], TEXTSIZE, INK)

func write(Rspot:Vector2, Rtext:String, Rsize:int, Rcolor:Color)->void:
	draw_string(battleHudClass.HANGUL, Rspot, Rtext, HORIZONTAL_ALIGNMENT_LEFT, -1, Rsize, Rcolor)

func drawPerson(Rspot:Vector2, Rname:String, Rtilt:float, Rcolor:Color)->void:
	draw_rect(Rect2(Rspot, Vector2.ONE * PICTURE), Color(0, 0, 0, 0.35))
	var foot:Vector2 = Rspot + Vector2(PICTURE / 2, PICTURE)
	draw_set_transform(foot, deg_to_rad(Rtilt))
	draw_texture_rect_region(load(PEOPLE + Rname + ".png"), Rect2(-PICTURE / 2, -PICTURE, PICTURE, PICTURE), FACE, Rcolor)
	draw_set_transform(Vector2.ZERO)

func drawGrenade(Rspot:Vector2)->void:
	var picture:Texture2D = grenadeClass.getPicture()
	var tall:float = 34
	draw_texture_rect(picture, Rect2(Rspot, Vector2(tall * picture.get_width() / picture.get_height(), tall)), false)

func drawIcon(Rcenter:Vector2, Rpicture:Texture2D, Rregion:Rect2, Rtall:float, Rcolor:Color)->void:
	var box:Vector2 = Vector2(Rtall * Rregion.size.x / Rregion.size.y, Rtall)
	draw_texture_rect_region(Rpicture, Rect2(Rcenter - box / 2, box), Rregion, Rcolor)

func iconAlly(Rcenter:Vector2)->void:
	drawIcon(Rcenter, load(PEOPLE + "sergeant_back_idle.png"), Rect2(150, 250, 250, 220), 42, battleManager.SELECTEDTINT)

func iconFoe(Rcenter:Vector2)->void:
	drawIcon(Rcenter, load(PEOPLE + "thugA_front_shot.png"), Rect2(130, 250, 250, 220), 42, battleManager.TARGETTINT)

func iconCover(Rcenter:Vector2)->void:
	drawIcon(Rcenter, load("res://battle/battleScenes/coverClass/factory/drumA.png"), Rect2(186, 186, 396, 320), 40, battleManager.MOVABLETINT)

func iconKey(Rcenter:Vector2, Rname:String)->void:
	var picture:Texture2D = load(battleHudClass.FOLDER + Rname + ".png")
	drawIcon(Rcenter, picture, Rect2(Vector2.ZERO, picture.get_size()), 34 if Rname == "endKey" else 42, Color.WHITE)

func iconCamera(Rcenter:Vector2)->void:
	var picture:Texture2D = load(battleHudClass.FOLDER + "cameraKey.png")
	drawIcon(Rcenter, picture, Rect2(Vector2.ZERO, picture.get_size()), 42, Color.WHITE)

func iconWheel(Rcenter:Vector2)->void: ##마우스. 휠이 위아래로 움직임
	draw_polyline(rounded(Rcenter, Vector2(13, 18), 11), INK, 2, true)
	var roll:float = sin(Time.get_ticks_msec() / 260.0) * 3
	draw_line(Rcenter + Vector2(0, -11 + roll), Rcenter + Vector2(0, -4 + roll), HEAD, 4)
	for i in [-1, 1]:
		var tip:Vector2 = Rcenter + Vector2(28, i * 13)
		draw_colored_polygon([tip, tip + Vector2(-5, -i * 8), tip + Vector2(5, -i * 8)], INK)

func rounded(Rcenter:Vector2, Rhalf:Vector2, Rcorner:float)->PackedVector2Array:
	var points:PackedVector2Array = []
	for i in 4:
		var side:Vector2 = [Vector2(1, 1), Vector2(-1, 1), Vector2(-1, -1), Vector2(1, -1)][i]
		for j in 7:
			points.append(Rcenter + side * (Rhalf - Vector2.ONE * Rcorner) + Vector2.from_angle(PI / 2 * (i + j / 6.0)) * Rcorner)
	points.append(points[0])
	return points

func iconMap(Rcenter:Vector2)->void:
	glass(Rcenter)
	draw_line(Rcenter + Vector2(-28, 0), Rcenter + Vector2(28, 0), LINE, 1.5, true)
	for i in [-28, 28]:
		draw_circle(Rcenter + Vector2(i, 0), 6, Color8(24, 28, 34))
		draw_arc(Rcenter + Vector2(i, 0), 6, 0, TAU, 20, LINE, 1.5, true)
	draw_circle(Rcenter, 9, LINE, true, -1, true)

func iconSides(Rcenter:Vector2)->void:
	glass(Rcenter)
	draw_arc(Rcenter - Vector2(22, 0), 11, 0, TAU, 24, LINE, 2, true)
	diamond(Rcenter + Vector2(22, 0), 1)

func iconHazards(Rcenter:Vector2)->void:
	glass(Rcenter)
	var on:bool = fmod(Time.get_ticks_msec() / 1000.0, 0.8) < 0.5
	diamond(Rcenter - Vector2(22, 0), 1.0 if on else 0.3)
	for i in 3:
		var arm:Vector2 = Vector2.from_angle(PI * i / 3 + PI / 2) * 8
		draw_line(Rcenter + Vector2(22, 0) - arm, Rcenter + Vector2(22, 0) + arm, LINE * Color(1, 1, 1, 1.0 if on else 0.3), 2, true)

func glass(Rcenter:Vector2)->void:
	draw_rect(Rect2(Rcenter - Vector2(48, 19), Vector2(96, 38)), Color8(24, 28, 34))

func diamond(Rcenter:Vector2, Ralpha:float)->void:
	draw_polyline([Rcenter + Vector2(13, 0), Rcenter + Vector2(0, 13), Rcenter + Vector2(-13, 0), Rcenter + Vector2(0, -13), Rcenter + Vector2(13, 0)], LINE * Color(1, 1, 1, Ralpha), 2, true)

func iconGauge(Rcenter:Vector2)->void: ##게임의 눈금과 같은 색
	for i in 5:
		draw_rect(Rect2(Rcenter + Vector2(-13, 14 - i * 8), Vector2(26, 6)), coverGaugeClass.FULL if i < 4 else coverGaugeClass.EMPTY)

func iconHp(Rcenter:Vector2)->void:
	for i in 5:
		draw_rect(Rect2(Rcenter + Vector2(-4, 14 - i * 8), Vector2(8, 6)), coverGaugeClass.HP if i < 3 else coverGaugeClass.EMPTY)
