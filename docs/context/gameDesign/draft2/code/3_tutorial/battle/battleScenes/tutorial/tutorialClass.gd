extends Control
class_name tutorialClass ##화면을 어둡게 덮고 누를 곳 하나만 밝게 남김. 밝은 곳 밖은 눌리지 않음

const DARK:Color = Color(0, 0, 0, 0.62)
const EDGE:Color = Color8(108, 200, 128)
const PAPER:Color = Color(0.05, 0.05, 0.05, 0.92)
const TEXTSIZE:int = 24
const PADDING:float = 10
const FIELD:Rect2 = Rect2(0, -60, 1152, 560) ##조작판에 안 가린 전장

var hud:battleHudClass
var step:tutorialStepClass = null
var startTurn:int
var startLayer:layerClass

func setup(Rhud:battleHudClass)->void:
	hud = Rhud
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	visible = false

func begin(Rstep:tutorialStepClass)->void:
	step = Rstep
	visible = step != null
	if step == null:
		return
	if is_instance_valid(step.target) and step.spot != tutorialStepClass.spots.LAYERONMAP and not FIELD.encloses(getHole()):
		hud.assembly.setCursor(step.target.getLayer()) ##가리킬 것이 화면 밖이면 그 자리로
	startTurn = hud.manager.turnCount
	startLayer = hud.assembly.layerCursor

func _process(_delta:float)->void:
	if step == null:
		return
	if hud.manager.pack == null:
		begin(null)
		return
	queue_redraw()
	if isDone():
		begin(step.next)

func isDone()->bool: ##CLICK은 _gui_input이 처리
	var manager:battleManager = hud.manager
	match step.goal:
		tutorialStepClass.goals.SELECT:
			return manager.selected != null
		tutorialStepClass.goals.SHOOT:
			return manager.playerFaction.vojniks.any(func(i): return i.shotThisTurn) and not manager.busy
		tutorialStepClass.goals.MOVE:
			return manager.playerFaction.vojniks.any(func(i): return i.movedThisTurn) and not manager.busy
		tutorialStepClass.goals.ENDTURN:
			return manager.turnCount > startTurn
		tutorialStepClass.goals.LOOK:
			return hud.assembly.layerCursor != startLayer
	return false

func getHole()->Rect2:
	if step == null:
		return Rect2()
	var alive:bool = is_instance_valid(step.target)
	match step.spot:
		tutorialStepClass.spots.VOJNIK:
			return worldRect(step.target, Vector3(-1.6, 0, 0), Vector3(1.6, 5.6, 0)) if alive else Rect2()
		tutorialStepClass.spots.COVER:
			return worldRect(step.target, Vector3(-2.8, 0, 0), Vector3(2.8, 3.6, 0)) if alive else Rect2()
		tutorialStepClass.spots.GAUGE:
			return worldRect(step.target, Vector3(-2.8, 1.4, 0), Vector3(-1.2, 3.8, 0)) if alive else Rect2()
		tutorialStepClass.spots.LAYERONMAP:
			var map:minimapClass = hud.get_parent().minimap
			return Rect2(map.get_global_rect().position + map.dotOf(step.target), Vector2.ZERO).grow(20) if alive and map != null else Rect2()
		tutorialStepClass.spots.ENDKEY:
			return battleHudClass.ENDKEY
		tutorialStepClass.spots.CAMERAKEY:
			return battleHudClass.CAMERAKEY
		tutorialStepClass.spots.COUNTS:
			return Rect2(18, 490, 400, 150)
	return Rect2()

func worldRect(Rnode:Node3D, Rlow:Vector3, Rhigh:Vector3)->Rect2: ##전장의 네모를 화면의 네모로
	var camera:Camera3D = hud.assembly.camera
	var side:Vector3 = camera.global_basis.x
	var corners:Array[Vector2] = []
	for i in [Vector2(Rlow.x, Rlow.y), Vector2(Rhigh.x, Rhigh.y)]:
		corners.append(camera.unproject_position(Rnode.global_position + side * i.x + Vector3(0, i.y, 0)) + hud.assembly.position)
	return Rect2(corners[0], Vector2.ZERO).expand(corners[1]).grow(8)

func _has_point(Rpoint:Vector2)->bool: ##밝은 곳은 뒤로 통과시킴. 눌러서 넘기는 단계는 어디든 받음
	return step != null and (step.goal == tutorialStepClass.goals.CLICK or not getHole().has_point(Rpoint))

func _gui_input(event:InputEvent)->void:
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
		if step.goal == tutorialStepClass.goals.CLICK:
			begin(step.next)
		accept_event()

func _draw()->void:
	if step == null:
		return
	var hole:Rect2 = getHole().intersection(Rect2(Vector2.ZERO, size))
	draw_rect(Rect2(0, 0, size.x, hole.position.y), DARK)
	draw_rect(Rect2(0, hole.end.y, size.x, size.y - hole.end.y), DARK)
	draw_rect(Rect2(0, hole.position.y, hole.position.x, hole.size.y), DARK)
	draw_rect(Rect2(hole.end.x, hole.position.y, size.x - hole.end.x, hole.size.y), DARK)
	if hole.has_area():
		draw_rect(hole, EDGE, false, 2)
	var font:Font = battleHudClass.HANGUL
	var box:Vector2 = font.get_multiline_string_size(step.text, HORIZONTAL_ALIGNMENT_LEFT, -1, TEXTSIZE) + Vector2.ONE * PADDING * 2
	var spot:Vector2 = Vector2(size.x / 2 - box.x / 2, 200) ##밝은 곳이 없으면 가운데
	if hole.has_area(): ##위에 자리가 있으면 위, 없으면 아래
		spot = Vector2(hole.get_center().x - box.x / 2, hole.position.y - box.y - 14)
		if spot.y < 10:
			spot.y = hole.end.y + 14
	spot = spot.clamp(Vector2.ONE * 10, size - box - Vector2.ONE * 10)
	draw_rect(Rect2(spot, box), PAPER)
	draw_multiline_string(font, spot + Vector2(PADDING, PADDING + font.get_ascent(TEXTSIZE)), step.text, HORIZONTAL_ALIGNMENT_LEFT, -1, TEXTSIZE, -1, Color(0.94, 0.96, 0.92))
