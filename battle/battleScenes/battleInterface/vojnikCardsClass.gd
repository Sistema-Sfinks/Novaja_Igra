extends Control
class_name vojnikCardsClass ##내 병력 카드. 조작판의 큰 유리창 안. 불이 켜진 사람은 아직 행동할 수 있음. 누르면 고르고 그 자리를 봄

const CARDWIDTH:float = 86
const FACESIZE:float = 74
const FACETOP:float = 4 ##유리 위에서 초상까지
const FACE:Rect2 = Rect2(156, 250, 200, 200) ##인물 그림(512x768)에서 얼굴과 어깨
const NAMESIZE:int = 15
const NAMECOLOR:Color = Color8(214, 212, 210) ##테에 인쇄된 글씨 색
const READY:Color = Color.WHITE
const DONE:Color = Color(0.2, 0.27, 0.32) ##행동을 마침. 불이 꺼진 색
const FALLEN:Color = Color(0.09, 0.05, 0.05)
const EDGE:Color = Color8(150, 215, 240) ##켜진 숫자의 빛
const LAMP:Rect2 = Rect2(884, 54, 40, 15) ##digits.png에서 7의 윗토막. 실물의 켜진 빛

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

func _draw()->void:
	if manager == null or manager.pack == null:
		return
	for i in roster.size():
		var face:Rect2 = getFace(i)
		var middle:float = face.get_center().x
		var alive:bool = isAlive(i)
		var ready:bool = canAct(i)
		var scale:float = faces[i].get_width() / 512.0
		draw_texture_rect_region(faces[i], face, Rect2(FACE.position * scale, FACE.size * scale), READY if ready else (DONE if alive else FALLEN))
		draw_string(battleHudClass.HANGUL, Vector2(middle - CARDWIDTH / 2, -11), names[i], HORIZONTAL_ALIGNMENT_CENTER, CARDWIDTH, NAMESIZE, NAMECOLOR if alive else NAMECOLOR.darkened(0.6))
		if not alive:
			for j in [1, -1]:
				draw_line(face.get_center() + Vector2(-20, -20 * j), face.get_center() + Vector2(20, 20 * j), coverGaugeClass.HP * Color(1, 1, 1, 0.8), 3, true)
			continue
		drawCells(middle, face.end.y + 17, roster[i].hp, roster[i].maxHp, coverGaugeClass.HP)
		drawCells(middle, face.end.y + 27, roster[i].coverGauge, vojnikClass.GAUGEMAX, coverGaugeClass.LOW if roster[i].coverGauge <= 2 else coverGaugeClass.FULL)
		if manager.selected == roster[i]:
			drawCorners(face.grow(2))

func drawCells(Rmiddle:float, Rtop:float, Rleft:int, Rmax:int, Rcolor:Color)->void: ##전장의 눈금과 같은 색
	var wide:float = (FACESIZE + 2) / Rmax
	for i in Rmax:
		draw_rect(Rect2(Rmiddle - FACESIZE / 2 + wide * i, Rtop, wide - 2, 6), Rcolor if i < Rleft else Color(0.16, 0.2, 0.22))

func drawCorners(Rrect:Rect2)->void:
	for i in [Vector2(0, 0), Vector2(1, 0), Vector2(0, 1), Vector2(1, 1)]:
		var corner:Vector2 = Rrect.position + Rrect.size * i
		var way:Vector2 = Vector2.ONE - i * 2
		draw_polyline([corner + Vector2(way.x * 16, 0), corner, corner + Vector2(0, way.y * 16)], EDGE, 2.5)

func drawLamps(Rcanvas:Control, Rdigits:Texture2D)->void: ##빛을 더하는 판에 그림. battleHudClass가 부름
	for i in roster.size():
		if canAct(i):
			var face:Rect2 = getFace(i)
			Rcanvas.draw_texture_rect_region(Rdigits, Rect2(position + Vector2(face.get_center().x - LAMP.size.x / 4, face.end.y + 6), LAMP.size / 2), LAMP)

func _gui_input(event:InputEvent)->void:
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
		for i in roster.size():
			if getSpot(i).has_point(event.position) and isAlive(i):
				soundClass.play("key")
				manager.select(roster[i])
				assembly.setCursor(roster[i].getLayer())
		accept_event()
