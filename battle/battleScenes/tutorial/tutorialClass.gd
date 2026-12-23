extends Control
class_name tutorialClass ##화면을 어둡게 덮고 누를 곳 하나만 밝게 남김. 밝은 곳 밖은 눌리지 않음

const DARK:Color = Color(0, 0, 0, 0.62)
const EDGE:Color = Color8(108, 200, 128)
const PAPER:Color = Color(0.05, 0.05, 0.05, 0.92)
const TEXTSIZE:int = 34 ##한 줄, 여덟 낱말 안으로 쓴다
const PADDING:float = 10
const FIELD:Rect2 = Rect2(0, -60, 1152, 560) ##조작판에 안 가린 전장

var hud:battleHudClass
var step:tutorialStepClass = null
var queue:Array[tutorialStepClass] = []
var startTurn:int
var time:float = 0
var shownFor:float = 0 ##passive가 떠 있던 시간
var looked:bool = false ##배치도나 휠로 둘러본 적이 있나. 할 줄 알면 가르치지 않음
var startLayer:layerClass

func setup(Rhud:battleHudClass)->void:
	hud = Rhud
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	visible = false

func start(Rstep:tutorialStepClass)->void: ##이벤트가 부름. 앞의 것이 안 끝났으면 뒤에 이어서
	if step != null and not (step.passive and not Rstep.passive): ##막지 않는 안내는 중요한 것에 바로 자리를 내줌
		queue.append(Rstep)
	else:
		begin(Rstep)

func begin(Rstep:tutorialStepClass)->void:
	step = Rstep
	if step == null and not queue.is_empty():
		step = queue.pop_front()
	while step != null and step.goal == tutorialStepClass.goals.LOOK and looked:
		step = step.next
	shownFor = 0
	visible = step != null
	if step == null:
		return
	showTarget()
	startTurn = hud.manager.turnCount
	startLayer = hud.assembly.layerCursor

func _process(delta:float)->void:
	time += delta
	if hud.manager.pack != null and hud.assembly.layerCursor != hud.manager.pack.corridor.entrance:
		looked = true
	if step == null:
		return
	if hud.manager.pack == null:
		queue.clear()
		begin(null)
		return
	queue_redraw()
	if step.passive and not hud.manager.isLocked():
		shownFor += delta
	if isDone() or (step.passive and (shownFor > step.seconds or hud.manager.turnCount > startTurn)):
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

func showTarget()->void: ##가리킬 것이 벽 너머나 화면 밖이면, 그것이 보이는 아군의 자리로 카메라를 옮김
	var target:Node3D = getTarget()
	if target == null or step.spot == tutorialStepClass.spots.LAYERONMAP:
		return
	var place:layerClass = target.getLayer()
	var here:layerClass = hud.assembly.layerCursor
	if here.straights.get(place, false) and here.distances[place] <= 2 and FIELD.encloses(getHole()) and here.global_position.direction_to(place.global_position).dot(-hud.assembly.camera.originalBasis.z) > -0.3:
		return
	var view:layerClass = place
	for i in hud.manager.playerFaction.vojniks:
		var layer:layerClass = i.getLayer()
		if layer.straights.get(place, false) and layer.distances[place] <= 2 and (view == place or layer.distances[place] < view.distances[place]):
			view = layer
	hud.assembly.setCursor(view, place.position - view.position)

func getTarget()->Node3D: ##가리킬 것. 전투 중에 정해지는 것은 그때 찾음
	match step.spot:
		tutorialStepClass.spots.THROWER:
			for f in hud.manager.getEnemyFactions():
				for i in f.vojniks:
					if i.plan == vojnikClass.plans.THROW:
						return i
			return null
		tutorialStepClass.spots.GRENADE:
			return hud.manager.getNearGrenade()
		tutorialStepClass.spots.AMBUSHER:
			return hud.manager.lastAmbusher if is_instance_valid(hud.manager.lastAmbusher) else null
	return step.target if is_instance_valid(step.target) else null

func getHole()->Rect2:
	if step == null:
		return Rect2()
	var target:Node3D = getTarget()
	var alive:bool = target != null
	match step.spot:
		tutorialStepClass.spots.VOJNIK, tutorialStepClass.spots.THROWER, tutorialStepClass.spots.AMBUSHER:
			return worldRect(target, Vector3(-1.6, 0, 0), Vector3(1.6, 5.6, 0)) if alive else Rect2()
		tutorialStepClass.spots.GRENADE:
			return worldRect(target, Vector3(-1.2, -0.3, 0), Vector3(1.2, 1.6, 0)) if alive else Rect2()
		tutorialStepClass.spots.COVER:
			return worldRect(target, Vector3(-2.8, 0, 0), Vector3(2.8, 3.6, 0)) if alive else Rect2()
		tutorialStepClass.spots.GAUGE:
			return worldRect(target, Vector3(-2.8, 1.4, 0), Vector3(-1.2, 3.8, 0)) if alive else Rect2()
		tutorialStepClass.spots.LAYERONMAP:
			var map:minimapClass = hud.get_parent().minimap
			return Rect2(map.get_global_rect().position + map.dotOf(target), Vector2.ZERO).grow(20) if alive and map != null else Rect2()
		tutorialStepClass.spots.ENDKEY:
			return battleHudClass.ENDKEY
		tutorialStepClass.spots.CAMERAKEY:
			return battleHudClass.CAMERAKEY
		tutorialStepClass.spots.SUPPORTKEY:
			return battleHudClass.SUPPORTKEY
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

func _has_point(Rpoint:Vector2)->bool: ##밝은 곳은 뒤로 통과시킴
	return step != null and not step.passive and not getHole().has_point(Rpoint)

func _input(event:InputEvent)->void: ##눌러서 넘기는 단계는 밝은 곳을 눌러도 넘어가고, 그 누름은 게임에도 전해짐
	if step == null or step.passive or step.goal != tutorialStepClass.goals.CLICK or hud.manager.busy:
		return
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
		begin.call_deferred(step.next)

func _gui_input(event:InputEvent)->void:
	if event is InputEventMouseButton:
		accept_event()

func _draw()->void:
	if step == null or hud.manager.busy: ##쏘거나 움직이는 동안은 걷어서 보이게
		return
	var hole:Rect2 = getHole().intersection(Rect2(Vector2.ZERO, size))
	if not step.passive:
		draw_rect(Rect2(0, 0, size.x, hole.position.y), DARK)
		draw_rect(Rect2(0, hole.end.y, size.x, size.y - hole.end.y), DARK)
		draw_rect(Rect2(0, hole.position.y, hole.position.x, hole.size.y), DARK)
		draw_rect(Rect2(hole.end.x, hole.position.y, size.x - hole.end.x, hole.size.y), DARK)
	if hole.has_area():
		drawCorners(hole.grow(3 + 3 * sin(time * 6.0)))
		if step.goal != tutorialStepClass.goals.CLICK and not step.passive:
			drawTap(hole.get_center())
	drawText(hole)

func drawCorners(Rrect:Rect2)->void: ##가리키는 곳의 네 모서리. 숨 쉬듯 움직여 눈에 띔
	var arm:float = minf(16, minf(Rrect.size.x, Rrect.size.y) / 3)
	for i in [Vector2(0, 0), Vector2(1, 0), Vector2(0, 1), Vector2(1, 1)]:
		var corner:Vector2 = Rrect.position + Rrect.size * i
		var way:Vector2 = Vector2.ONE - i * 2
		draw_polyline([corner + Vector2(way.x * arm, 0), corner, corner + Vector2(0, way.y * arm)], EDGE, 3)

func drawTap(Rspot:Vector2)->void: ##"여기를 눌러" 하는 물결
	var age:float = fmod(time * 1.1, 1.0)
	draw_arc(Rspot, 8 + 26 * age, 0, TAU, 32, EDGE * Color(1, 1, 1, 1 - age), 4, true)
	draw_circle(Rspot, 6, EDGE)

func drawText(Rhole:Rect2)->void:
	var font:Font = battleHudClass.HANGUL
	var box:Vector2 = font.get_multiline_string_size(step.text, HORIZONTAL_ALIGNMENT_CENTER, -1, TEXTSIZE) + Vector2(PADDING * 3, PADDING * 2)
	var spot:Vector2 = Vector2(size.x / 2 - box.x / 2, 200) ##밝은 곳이 없으면 가운데
	if Rhole.has_area(): ##위에 자리가 있으면 위, 없으면 아래
		spot = Vector2(Rhole.get_center().x - box.x / 2, Rhole.position.y - box.y - 18)
		if spot.y < 10:
			spot.y = Rhole.end.y + 18
	spot = spot.clamp(Vector2.ONE * 10, size - box - Vector2.ONE * 10)
	draw_rect(Rect2(spot, box), PAPER)
	draw_rect(Rect2(spot, Vector2(5, box.y)), EDGE)
	draw_multiline_string(font, spot + Vector2(PADDING * 1.5, PADDING + font.get_ascent(TEXTSIZE)), step.text, HORIZONTAL_ALIGNMENT_CENTER, box.x - PADDING * 3, TEXTSIZE, -1, Color(0.96, 0.98, 0.94))
