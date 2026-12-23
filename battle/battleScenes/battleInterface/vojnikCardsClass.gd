extends Control
class_name vojnikCardsClass ##내 병력 카드. 조작판의 큰 유리창 안. 불이 켜진 사람은 아직 행동할 수 있음. 누르면 고르고 그 자리를 봄

const JEEP:Texture2D = preload("res://battle/battleScenes/chase/jeep.png")
const JEEPPART:Rect2 = Rect2(50, 10, 300, 300) ##그림에서 차가 있는 곳
const CARDWIDTH:float = 86
const FACESIZE:float = 66
const FACETOP:float = 2 ##유리 위에서 초상까지
const FACE:Rect2 = Rect2(156, 250, 200, 200) ##인물 그림(512x768)에서 얼굴과 어깨
const NAMESIZE:int = 15
const NAMECOLOR:Color = Color8(214, 212, 210) ##테에 인쇄된 글씨 색
const READY:Color = Color.WHITE
const DONE:Color = Color(0.2, 0.27, 0.32) ##행동을 마침. 불이 꺼진 색
const FALLEN:Color = Color(0.09, 0.05, 0.05)
const EDGE:Color = Color8(238, 216, 96) ##고른 사람. 전장의 노랑, 조작판의 노란 단추와 같음
const STATESIZE:int = 17
const STATSIZE:int = 18

var manager:battleManager
var assembly:subViewportAssembly
var roster:Array[vojnikClass] ##쓰러져도 자리는 남김
var names:Array[String]
var faces:Array[Texture2D]

func setup(Rmanager:battleManager, Rassembly:subViewportAssembly)->void:
	manager = Rmanager
	assembly = Rassembly
	mouse_filter = Control.MOUSE_FILTER_STOP

func enlist()->void: ##나중에 오는 병력도 들어옴
	for i in manager.playerFaction.vojniks:
		if not roster.has(i):
			roster.append(i)
			names.append(i.title)
			faces.append(i.idlefront)

func _process(_delta:float)->void:
	if manager == null or manager.pack == null:
		return
	enlist()
	queue_redraw()

func isAlive(Rindex:int)->bool:
	return is_instance_valid(roster[Rindex]) and manager.playerFaction.vojniks.has(roster[Rindex])

func canAct(Rindex:int)->bool:
	return isAlive(Rindex) and not roster[Rindex].acted

func getSpot(Rindex:int)->Rect2: ##카드 자리. 사람 수에 맞춰 가운데로
	var wide:float = minf(CARDWIDTH, size.x / roster.size())
	return Rect2((size.x - wide * roster.size()) / 2 + wide * Rindex, 0, wide, size.y)

func getFace(Rindex:int)->Rect2:
	var spot:Rect2 = getSpot(Rindex)
	return Rect2(spot.get_center().x - FACESIZE / 2, FACETOP, FACESIZE, FACESIZE)

func fitted(Rtext:String, Rsize:int, Rwide:float)->int: ##칸보다 넓으면 글씨를 줄임. 여섯 명이 되면 칸이 좁아짐
	var wide:float = battleHudClass.HANGUL.get_string_size(Rtext, HORIZONTAL_ALIGNMENT_LEFT, -1, Rsize).x
	return Rsize if wide <= Rwide else floori(Rsize * Rwide / wide)

func _draw()->void:
	if manager == null or manager.pack == null:
		return
	for i in roster.size():
		var face:Rect2 = getFace(i)
		var middle:float = face.get_center().x
		var alive:bool = isAlive(i)
		var ready:bool = canAct(i)
		var scale:float = faces[i].get_width() / 512.0
		var isJeep:bool = alive and roster[i].vehicle
		draw_texture_rect_region(JEEP if isJeep else faces[i], face, JEEPPART if isJeep else Rect2(FACE.position * scale, FACE.size * scale), READY if ready else (DONE if alive else FALLEN))
		draw_string(battleHudClass.HANGUL, Vector2(middle - CARDWIDTH / 2, -11), names[i], HORIZONTAL_ALIGNMENT_CENTER, CARDWIDTH, fitted(names[i], NAMESIZE, getSpot(i).size.x - 5), NAMECOLOR if alive else NAMECOLOR.darkened(0.6))
		if not alive:
			for j in [1, -1]:
				draw_line(face.get_center() + Vector2(-20, -20 * j), face.get_center() + Vector2(20, 20 * j), coverGaugeClass.HP * Color(1, 1, 1, 0.8), 3, true)
			continue
		if not ready: ##할 수 있을 때는 말하지 않음
			draw_string(battleHudClass.HANGUL, Vector2(middle - CARDWIDTH / 2, face.get_center().y + 6), "행동 불가" if roster[i].drives else "행동 끝", HORIZONTAL_ALIGNMENT_CENTER, CARDWIDTH, STATESIZE, battleHudClass.INK)
		if manager.selected == roster[i]:
			drawCorners(face.grow(2))
		if not roster[i].isTarget():
			if isJeep:
				draw_string(battleHudClass.HANGUL, Vector2(middle - CARDWIDTH / 2, face.end.y + 22), "이동 전용", HORIZONTAL_ALIGNMENT_CENTER, CARDWIDTH, STATSIZE, battleHudClass.INK)
			continue
		draw_string(battleHudClass.HANGUL, Vector2(middle - CARDWIDTH / 2, face.end.y + 22), "체력 %d" % roster[i].hp, HORIZONTAL_ALIGNMENT_CENTER, CARDWIDTH, fitted("측면 노출", STATSIZE, getSpot(i).size.x - 5), hudGuideClass.STRONG if roster[i].hp <= 2 else battleHudClass.INK)
		draw_string(battleHudClass.HANGUL, Vector2(middle - CARDWIDTH / 2, face.end.y + 42), coverGaugeClass.getCoverText(roster[i]), HORIZONTAL_ALIGNMENT_CENTER, CARDWIDTH, fitted("측면 노출", STATSIZE, getSpot(i).size.x - 5), hudGuideClass.STRONG if coverGaugeClass.isExposed(roster[i]) else battleHudClass.INK)

func drawCorners(Rrect:Rect2)->void:
	for i in [Vector2(0, 0), Vector2(1, 0), Vector2(0, 1), Vector2(1, 1)]:
		var corner:Vector2 = Rrect.position + Rrect.size * i
		var way:Vector2 = Vector2.ONE - i * 2
		draw_polyline([corner + Vector2(way.x * 16, 0), corner, corner + Vector2(0, way.y * 16)], EDGE, 2.5)

func _gui_input(event:InputEvent)->void:
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
		for i in roster.size():
			if getSpot(i).has_point(event.position) and isAlive(i):
				soundClass.play("key")
				manager.select(roster[i])
				assembly.setCursor(roster[i].getLayer())
		accept_event()
