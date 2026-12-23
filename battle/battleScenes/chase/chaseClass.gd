extends Control
class_name chaseClass ##활주로 추격. 전투 화면 위를 덮고, 비행기에 닿으면 걷혀서 밑의 기내 전투가 시작됨

signal S_finished(Rcaught:bool)

enum moves {LEFT, STRAIGHT, RIGHT, COVER} ##왼쪽 차선, 직진, 오른쪽 차선, 엄호 사격

##규칙
const CLOSING:Array[float] = [9, 7, 5, 3, 1] ##차례마다 좁히는 거리. 비행기가 점점 빨라져서 준다
const DODGECOST:float = 2 ##차선을 바꾸면 덜 좁힘
const HITCOST:float = 4 ##맞으면 덜 좁힘
const HITCHANCE:float = 0.75 ##겨눈 차선에서 직진할 때
const AIMCHANCE:float = 0.67 ##내 차선을 겨눌 확률. 아니면 다른 차선
const LANES:int = 3

##화면. 1152x648 기준
const HORIZON:Vector2 = Vector2(576, 236)
const ROADBOTTOM:float = 648
const LANEGAP:float = 250 ##화면 맨 아래에서 차선 사이의 간격
const JEEPY:float = 500
const KEYSY:float = 588
const MOVETIME:float = 0.9
const STANDTIME:float = 0.5 ##조장이 차에서 일어서는 시간
const LEAPTIME:float = 0.6 ##램프로 뛰는 시간
const LEAPER:Texture2D = preload("res://battle/battleScenes/vojnikClass/characters/sergeant_back_idle.png")
const LEAPERFACE:Rect2 = Rect2(168, 255, 216, 480) ##그림에서 사람이 있는 곳
const RIDER:Texture2D = preload("res://battle/battleScenes/vojnikClass/characters/sergeant_back_shot.png") ##달리는 동안의 조장. 허리 위만 보임
const DRIVER:Texture2D = preload("res://battle/battleScenes/vojnikClass/characters/driver_back_idle.png") ##임시 차에만. 차 그림에는 이미 앉아 있음
const SITTING:float = 178 ##앉았을 때 보이는 만큼. 그림에서 머리부터 등까지. 그 밑은 예비 바퀴와 좌석에 가림
const STANDING:float = 330 ##일어섰을 때
const SEAT:Vector2 = Vector2(24.5, -104) ##차의 기준점에서 조수석까지. 가려지기 시작하는 곳. 운전병과 좌우 대칭
const RIDERTALL:float = 104 ##운전병과 모자 크기가 같아지는 온 키
const JUMPFACE:Rect2 = Rect2(150, 72, 216, 624) ##뛰는 그림에서 사람이 있는 곳
const GUNNER:Texture2D = preload("res://battle/battleScenes/vojnikClass/characters/thugA_front_shot.png") ##뒷문의 사수
const GUNNERFACE:Rect2 = Rect2(140, 255, 232, 480)
const MANTALL:float = 34 ##비행기 그림에 맞춘 사람 키
const KEYS:Array = [["chaseLeft", moves.LEFT], ["chaseGo", moves.STRAIGHT], ["chaseRight", moves.RIGHT], ["chaseCover", moves.COVER]]
const SKYTOP:Color = Color8(58, 62, 78)
const SKYLOW:Color = Color8(196, 132, 92)
const ROAD:Color = Color8(62, 60, 58)
const GRASS:Color = Color8(74, 70, 48)
const PAINT:Color = Color8(196, 190, 172)

var planePicture:Texture2D = null ##뒤에서 본 비행기. 비우면 임시 도형
var jeepPicture:Texture2D = null ##뒤에서 본 차
var jumpPicture:Texture2D = null ##뛰어오르는 조장. 비우면 서 있는 그림
var roadPicture:Texture2D = null ##하늘과 활주로. 소실점이 HORIZON에 오게

var turn:int = 1
var distance:float = 18
var lane:int = 1
var aimedLane:int = 1
var coverLeft:int = 2
var busy:bool = false
var over:bool = false

##그리기용. 규칙 값으로 부드럽게 따라감
var shownDistance:float = 18
var shownLane:float = 1
var rolled:float = 0 ##차선 표시가 흘러간 정도
var shake:float = 0
var tracers:float = 0 ##0보다 크면 총알 줄을 그림
var tracerLane:float = 0
var covering:float = 0
var standing:float = 0 ##0이면 앉아 있음, 1이면 다 일어섬
var leaping:float = 0 ##0이면 차 위, 1이면 램프 위
var jolt:Vector2 = Vector2.ZERO ##이번 프레임의 덜컹거림
var zoom:float = 1 ##뛰어오를 때 비행기 뒷문으로 다가감
var keys:Dictionary[int, TextureButton]
var hud:battleHudClass

func setup(Rhud:battleHudClass, Rdistance:float, Rcovers:int)->void:
	hud = Rhud
	distance = Rdistance
	shownDistance = Rdistance
	coverLeft = Rcovers
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP ##밑의 전투가 눌리지 않게
	clip_contents = true
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS ##멀리 있는 비행기가 자글거리지 않게
	var left:float = 0
	var row:Control = Control.new()
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(row)
	for i in KEYS:
		var picture:Texture2D = hud.getPiece(i[0])
		var key:TextureButton = TextureButton.new()
		key.texture_normal = picture
		key.texture_pressed = hud.getPiece(i[0] + "Down")
		key.ignore_texture_size = true
		key.stretch_mode = TextureButton.STRETCH_SCALE
		key.focus_mode = Control.FOCUS_NONE
		key.size = picture.get_size() / 2
		key.position.x = left
		key.pressed.connect(choose.bind(i[1]))
		key.button_down.connect(soundClass.play.bind("key"))
		row.add_child(key)
		keys[i[1]] = key
		left += key.size.x + (28 if i[1] == moves.RIGHT else 4)
	row.position = Vector2(576 - left / 2, KEYSY)
	aim()

func aim()->void: ##다음에 쏠 차선. 바닥에 튀는 먼지로 미리 보임
	aimedLane = lane
	if Global.Random.randf() >= AIMCHANCE:
		aimedLane = (lane + Global.Random.randi_range(1, LANES - 1)) % LANES

func canChoose(Rmove:moves)->bool:
	if busy or over:
		return false
	match Rmove:
		moves.LEFT:
			return lane > 0
		moves.RIGHT:
			return lane < LANES - 1
		moves.COVER:
			return coverLeft > 0
	return true

func choose(Rmove:moves)->void:
	if not canChoose(Rmove):
		return
	busy = true
	var closing:float = CLOSING[turn - 1]
	var hit:bool = false
	match Rmove:
		moves.LEFT:
			lane -= 1
			closing -= DODGECOST
		moves.RIGHT:
			lane += 1
			closing -= DODGECOST
		moves.COVER:
			coverLeft -= 1
		moves.STRAIGHT:
			hit = aimedLane == lane and Global.Random.randf() < HITCHANCE
	if hit:
		closing -= HITCOST
	distance = maxf(distance - closing, 0)
	await play(Rmove, hit)
	if distance <= 0:
		finish(true)
	elif turn >= CLOSING.size():
		finish(false)
	else:
		turn += 1
		aim()
		busy = false

func play(Rmove:moves, Rhit:bool)->void:
	var tween:Tween = create_tween()
	tween.set_parallel()
	tween.tween_property(self, "shownLane", float(lane), MOVETIME * 0.5).set_trans(Tween.TRANS_SINE)
	tween.tween_property(self, "shownDistance", distance, MOVETIME).set_trans(Tween.TRANS_SINE)
	if Rmove == moves.COVER:
		covering = MOVETIME * 0.7
	else:
		tracers = MOVETIME * 0.6
		tracerLane = aimedLane
	if Rhit:
		shake = 1
		soundClass.play("hit")
	await tween.finished

func finish(Rcaught:bool)->void:
	over = true
	if Rcaught:
		await leap()
	S_finished.emit(Rcaught)
	if Rcaught: ##실패하면 결과 창 뒤에 그대로 남겨 둠
		var tween:Tween = create_tween()
		tween.tween_property(self, "modulate:a", 0.0, 0.6)
		tween.tween_callback(queue_free)

func leap()->void: ##비행기 바로 뒤에 붙어, 조장이 차에서 일어나 램프로 뛰어오름
	for i in keys:
		keys[i].visible = false
	var tween:Tween = create_tween()
	tween.tween_property(self, "shownLane", 1.0, 0.45).set_trans(Tween.TRANS_SINE)
	tween.parallel().tween_property(self, "zoom", 1.35, 0.45).set_trans(Tween.TRANS_SINE)
	tween.tween_property(self, "standing", 1.0, STANDTIME).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tween.tween_property(self, "leaping", 1.0, LEAPTIME)
	tween.tween_callback(land)
	tween.tween_interval(0.25)
	tween.tween_property(self, "zoom", 5.0, 0.45).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN) ##어두운 뒷문 속으로
	await tween.finished

func land()->void:
	shake = 0.5
	soundClass.play("hit")

func _process(delta:float)->void:
	rolled = fmod(rolled + delta * 2.2, 1.0)
	shake = move_toward(shake, 0, delta * 1.6)
	tracers = maxf(tracers - delta, 0)
	covering = maxf(covering - delta, 0)
	for i in keys:
		keys[i].disabled = not canChoose(i)
		keys[i].modulate = Color(0.45, 0.45, 0.45) if keys[i].disabled and not busy else Color.WHITE
	if not over and fmod(tracers + covering, 0.12) > 0.05: ##총알 줄이 보이는 동안
		soundClass.play("shot")
	queue_redraw()

func laneSpot(Rlane:float, Ry:float)->Vector2: ##차선 위의 한 점. 위로 갈수록 소실점으로 모임
	var near:float = (Ry - HORIZON.y) / (ROADBOTTOM - HORIZON.y)
	return Vector2(HORIZON.x + (Rlane - 1) * LANEGAP * near, Ry)

func planeScale()->float: ##거리 18에서 0.3, 닿으면 1.6
	return lerpf(1.6, 0.3, clampf(shownDistance / 18.0, 0, 1.2)) * zoom

func gunSpot()->Vector2: ##비행기 뒷문
	return HORIZON + Vector2(0, -6 if planePicture == null else -26) * planeScale()

func _draw()->void:
	jolt = Vector2(randf_range(-9, 9), randf_range(-7, 7)) * shake + Vector2(0, sin(Time.get_ticks_msec() / 45.0) * 0.8)
	draw_set_transform(jolt)
	drawRoad()
	drawPlane()
	drawAim()
	drawJeep()
	drawLeaper()
	drawShots()
	draw_set_transform(Vector2.ZERO)
	if shake > 0.8: ##맞는 순간
		draw_rect(Rect2(Vector2.ZERO, size), Color(1, 1, 1, 0.35))
	drawCounts()

func drawRoad()->void:
	if roadPicture != null:
		draw_texture_rect(roadPicture, Rect2(-10, -10, size.x + 20, size.y + 20), false)
	else:
		var low:float = HORIZON.y
		draw_polygon([Vector2(-20, -20), Vector2(1172, -20), Vector2(1172, low), Vector2(-20, low)], [SKYTOP, SKYTOP, SKYLOW, SKYLOW])
		draw_rect(Rect2(-20, low, 1192, 440), GRASS)
		draw_colored_polygon([HORIZON + Vector2(-8, 0), HORIZON + Vector2(8, 0), Vector2(1100, 680), Vector2(52, 680)], ROAD)
	for i in 9: ##뒤로 흘러가는 차선 표시
		var start:float = pow((i + rolled) / 9.0, 2.6)
		var end:float = pow((i + rolled + 0.45) / 9.0, 2.6)
		for j in [0.5, 1.5]:
			var from:Vector2 = laneSpot(j, lerpf(HORIZON.y, ROADBOTTOM + 40, start))
			var to:Vector2 = laneSpot(j, lerpf(HORIZON.y, ROADBOTTOM + 40, end))
			draw_colored_polygon([from + Vector2(-4 * start - 0.3, 0), from + Vector2(4 * start + 0.3, 0), to + Vector2(5 * end + 0.4, 0), to + Vector2(-5 * end - 0.4, 0)], PAINT)

func drawPlane()->void:
	var big:float = planeScale()
	if planePicture != null:
		var box:Vector2 = planePicture.get_size() * big * 0.5
		draw_texture_rect(planePicture, Rect2(HORIZON - Vector2(box.x / 2, box.y * 0.8), box), false) ##그림의 80% 높이가 뒷문 바닥
		if leaping == 0:
			drawMan(GUNNER, GUNNERFACE, HORIZON + Vector2(0, -7) * big, MANTALL * big, Color(0.62, 0.6, 0.6))
		return
	draw_set_transform(HORIZON + jolt, 0, Vector2.ONE * big) ##임시 도형. 뒤에서 본 IL-76
	var skin:Color = Color8(128, 132, 136)
	draw_colored_polygon([Vector2(-330, -62), Vector2(-40, -78), Vector2(40, -78), Vector2(330, -62), Vector2(330, -56), Vector2(-330, -56)], skin.darkened(0.25))
	for i in [-190, -110, 110, 190]:
		draw_circle(Vector2(i, -46), 13, skin.darkened(0.4))
	draw_colored_polygon([Vector2(-7, -78), Vector2(7, -78), Vector2(5, -190), Vector2(-5, -190)], skin)
	draw_rect(Rect2(-92, -194, 184, 7), skin.darkened(0.15))
	draw_circle(Vector2(0, -42), 44, skin)
	draw_colored_polygon([Vector2(-26, -58), Vector2(26, -58), Vector2(30, -6), Vector2(-30, -6)], Color8(18, 18, 20))
	draw_colored_polygon([Vector2(-30, -6), Vector2(30, -6), Vector2(36, 12), Vector2(-36, 12)], skin.darkened(0.45)) ##내려온 뒷문
	draw_colored_polygon([Vector2(-5, -34), Vector2(5, -34), Vector2(6, -6), Vector2(-6, -6)], Color8(86, 74, 58)) ##사수
	draw_circle(Vector2(0, -38), 4.5, Color8(168, 132, 108))
	draw_set_transform(jolt)

func drawAim()->void: ##겨눈 차선에 먼지가 튀고, 총구가 그쪽을 향함
	if over or busy:
		return
	var to:Vector2 = laneSpot(aimedLane, JEEPY + 26)
	var gun:Vector2 = gunSpot()
	draw_line(gun, gun + gun.direction_to(to) * 26 * planeScale(), Color8(20, 20, 20), 4 * planeScale())
	for i in 4:
		var age:float = fmod(Time.get_ticks_msec() / 1000.0 * 1.7 + i * 0.27, 1.0)
		var dust:Texture2D = hitEffectClass.DUSTS[mini(int(age * 3), 2)]
		var spot:Vector2 = to + Vector2([-52, 34, -14, 60][i], [6, -4, 22, 16][i]) + Vector2(0, 60 * age)
		var wide:float = 46 + 40 * age
		draw_texture_rect(dust, Rect2(spot - Vector2.ONE * wide / 2, Vector2.ONE * wide), false, Color(1, 1, 1, 1 - age * 0.6))

func drawJeep()->void:
	var spot:Vector2 = laneSpot(shownLane, JEEPY)
	if jeepPicture != null:
		var box:Vector2 = jeepPicture.get_size() * 0.5
		draw_texture_rect(jeepPicture, Rect2(spot - Vector2(box.x / 2, box.y * 0.8), box), false)
		return
	var body:Color = Color8(84, 88, 60) ##임시 도형. 뒤에서 본 UAZ-469
	draw_rect(Rect2(spot + Vector2(-66, 34), Vector2(26, 34)), Color8(22, 22, 22))
	draw_rect(Rect2(spot + Vector2(40, 34), Vector2(26, 34)), Color8(22, 22, 22))
	draw_rect(Rect2(spot + Vector2(-70, -14), Vector2(140, 58)), body)
	draw_polyline([spot + Vector2(-60, -14), spot + Vector2(-54, -62), spot + Vector2(54, -62), spot + Vector2(60, -14)], body.darkened(0.4), 5) ##지붕 없이 앞 유리틀만
	drawBust(DRIVER, spot + SEAT * Vector2(-1, 1), 0)
	draw_rect(Rect2(spot + Vector2(-70, -14), Vector2(140, 8)), body.darkened(0.2))
	draw_circle(spot + Vector2(30, 14), 19, Color8(26, 26, 26))
	draw_rect(Rect2(spot + Vector2(-64, 22), Vector2(12, 8)), Color8(150, 40, 30))
	draw_rect(Rect2(spot + Vector2(54, 22), Vector2(12, 8)), Color8(150, 40, 30))

func drawLeaper()->void: ##조장. 조수석에 앉아 있다가 일어나, 작아지며 포물선으로 램프까지 뜀
	var seat:Vector2 = laneSpot(shownLane, JEEPY) + SEAT
	if leaping == 0:
		drawBust(RIDER, seat, standing)
		return
	var from:Vector2 = seat + Vector2(0, RIDERTALL * 0.2)
	var spot:Vector2 = from.lerp(HORIZON + Vector2(0, 2) * planeScale(), leaping) - Vector2(0, 120 * sin(PI * leaping))
	var tall:float = lerpf(RIDERTALL, MANTALL * planeScale(), leaping)
	var shaded:float = lerpf(1, 0.7, leaping)
	if jumpPicture != null and leaping < 1:
		drawMan(jumpPicture, JUMPFACE, spot, tall * JUMPFACE.size.y / LEAPERFACE.size.y, Color(shaded, shaded, shaded))
	else:
		drawMan(LEAPER, LEAPERFACE, spot, tall, Color(shaded, shaded, shaded), 0.16 * sin(PI * leaping))

func drawBust(Rpicture:Texture2D, Rwaist:Vector2, Rrise:float)->void: ##차체에 가려 윗몸만. Rrise가 1이면 무릎까지 일어섬
	var shown:float = lerpf(SITTING, STANDING, Rrise)
	var size:float = RIDERTALL / LEAPERFACE.size.y
	draw_texture_rect_region(Rpicture, Rect2(Rwaist - Vector2(LEAPERFACE.size.x / 2, shown) * size, Vector2(LEAPERFACE.size.x, shown) * size), Rect2(LEAPERFACE.position, Vector2(LEAPERFACE.size.x, shown)))

func drawMan(Rpicture:Texture2D, Rface:Rect2, Rfoot:Vector2, Rtall:float, Rcolor:Color, Rtilt:float = 0)->void: ##발을 기준으로 세움
	var wide:float = Rtall * Rface.size.x / Rface.size.y
	draw_set_transform(Rfoot + jolt, Rtilt)
	draw_texture_rect_region(Rpicture, Rect2(-wide / 2, -Rtall, wide, Rtall), Rface, Rcolor)
	draw_set_transform(jolt)

func drawShots()->void:
	if tracers > 0 and fmod(tracers, 0.12) > 0.05: ##비행기에서 겨눈 차선으로
		var to:Vector2 = laneSpot(tracerLane, JEEPY + 10) + Vector2(randf_range(-40, 40), randf_range(-20, 30))
		draw_line(gunSpot(), to, Color(1, 0.93, 0.7), 2.5)
		draw_texture_rect(hitEffectClass.FLASHES[randi() % 3], Rect2(gunSpot() - Vector2.ONE * 22 * planeScale(), Vector2.ONE * 44 * planeScale()), false)
	if covering > 0 and fmod(covering, 0.12) > 0.05: ##차에서 뒷문으로
		var from:Vector2 = laneSpot(shownLane, JEEPY) + SEAT + Vector2(13, -30) ##조장의 총 끝
		draw_line(from, gunSpot() + Vector2(randf_range(-16, 16), randf_range(-14, 6)) * planeScale(), Color(1, 0.93, 0.7), 2.5)
		draw_texture_rect(hitEffectClass.FLASHES[randi() % 3], Rect2(from - Vector2.ONE * 19, Vector2.ONE * 38), false)

func drawCounts()->void: ##남은 차례는 칸으로, 엄호는 총알로
	for i in CLOSING.size():
		var tall:float = 8 + CLOSING[i] * 4 ##이번에 좁힐 수 있는 만큼 높은 막대
		var color:Color = battleHudClass.PRINT if i == turn - 1 else (Color(0.3, 0.3, 0.3) if i < turn - 1 else Color(0.8, 0.8, 0.76))
		draw_rect(Rect2(1010 + i * 24, 66 - tall, 16, tall), color)
	for i in coverLeft:
		var key:TextureButton = keys[moves.COVER]
		draw_rect(Rect2(key.global_position + Vector2(key.size.x / 2 - 14 + i * 16, -16), Vector2(8, 13)), battleHudClass.PRINT)
