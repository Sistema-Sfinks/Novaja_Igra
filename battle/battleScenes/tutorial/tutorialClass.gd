extends Control
class_name tutorialClass ##화면을 어둡게 덮고 누를 곳 하나만 밝게 남김. 밝은 곳 밖은 눌리지 않음

const DARK:Color = Color(0, 0, 0, 0.62)
const EDGE:Color = Color8(108, 200, 128)
const PAPER:Color = Color(0.05, 0.05, 0.05, 0.92)
const TEXTSIZE:int = 32 ##한 줄짜리
const TITLESIZE:int = 26 ##"# "로 시작하는 첫 줄. 새 위협이 처음 나올 때만
const BODYSIZE:int = 26 ##두 줄 이상일 때
const BODYWIDTH:float = 720
const PADDING:float = 10
const DYNAMIC:Array[int] = [tutorialStepClass.spots.THROWER, tutorialStepClass.spots.GRENADE, tutorialStepClass.spots.AMBUSHER, tutorialStepClass.spots.SHOOTER, tutorialStepClass.spots.ENDANGERED, tutorialStepClass.spots.SAFECOVER, tutorialStepClass.spots.DROPPED, tutorialStepClass.spots.CROWD]
const HANDLED:Array[int] = [tutorialStepClass.goals.SELECT, tutorialStepClass.goals.SHOOT, tutorialStepClass.goals.MOVE, tutorialStepClass.goals.LOOK, tutorialStepClass.goals.STRIKE] ##밝은 곳을 누르면 이 노드가 대신 해 줌
const FIELD:Rect2 = Rect2(0, -60, 1152, 560) ##조작판에 안 가린 전장

var hud:battleHudClass
var step:tutorialStepClass = null
var queue:Array[tutorialStepClass] = []
var startTurn:int
var time:float = 0
var shownFor:float = 0 ##passive가 떠 있던 시간
var looked:bool = false ##배치도나 휠로 둘러본 적이 있나. 할 줄 알면 가르치지 않음
var startLayer:layerClass
var startFront:Vector3
var reframed:bool = false
var shade:float = 1 ##안내가 얼마나 나타났나. 카메라가 움직이는 동안 0
var picked:Node3D = null ##전투 중에 정해지는 대상
var doer:vojnikClass = null ##이 단계가 시작될 때 골라져 있던 사람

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
	while true:
		if step == null and not queue.is_empty():
			step = queue.pop_front()
		if step == null or not cannotDo():
			break
		step = step.next ##할 수 없거나 이미 할 줄 아는 것은 건너뜀. 막혀서 못 넘어가는 일이 없게
	shownFor = 0
	visible = step != null
	if step == null:
		return
	reframed = step.goal in [tutorialStepClass.goals.FLIP, tutorialStepClass.goals.TURN]
	picked = findTarget()
	doer = hud.manager.selected
	if step.goal == tutorialStepClass.goals.FLIP: ##뒤를 돌아봐야 보이도록, 쏜 적을 등지고 서게 함
		if hud.manager.lastVictim != null and is_instance_valid(hud.manager.lastAmbusher):
			hud.assembly.setCursor(hud.manager.lastVictim, hud.manager.lastVictim.position - hud.manager.lastAmbusher.getLayer().position)
	else:
		showTarget()
	startTurn = hud.manager.turnCount
	startLayer = hud.assembly.layerCursor
	startFront = -hud.assembly.camera.originalBasis.z

func reframe()->void: ##카메라가 멈췄는데도 가리킬 것이 화면에 다 안 들어오면 그 자리로 감
	reframed = true
	var target:Node3D = getTarget()
	if target == null or target is layerClass or FIELD.encloses(getHole()):
		return
	var place:layerClass = target.getLayer()
	hud.assembly.setCursor(place, place.position - hud.assembly.layerCursor.position)

func cannotDo()->bool:
	var manager:battleManager = hud.manager
	var target:Node3D = findTarget()
	if step.spot in DYNAMIC and target == null:
		return true
	if step.passive:
		return step.goal == tutorialStepClass.goals.LOOK and looked
	var actor:vojnikClass = manager.selected
	match step.goal:
		tutorialStepClass.goals.LOOK:
			return looked
		tutorialStepClass.goals.SELECT:
			return target == null or target.acted
		tutorialStepClass.goals.SHOOT:
			return target == null or actor == null or actor.acted or not actor.canShoot(target)
		tutorialStepClass.goals.MOVE:
			return target == null or actor == null or actor.acted or not actor.canMoveTo(target)
		tutorialStepClass.goals.CALL:
			return not manager.support.isReady()
		tutorialStepClass.goals.STRIKE:
			return not manager.support.aiming
		tutorialStepClass.goals.FLIP:
			return not is_instance_valid(manager.lastAmbusher)
	return false

func isWaiting()->bool: ##카메라가 가는 동안은 걷어서, 어디로 가는지 보이게
	return step != null and not step.passive and hud.assembly.camera.isMoving()

func _process(delta:float)->void:
	time += delta
	shade = 0.0 if isWaiting() else move_toward(shade, 1, delta * 8)
	modulate.a = shade
	if isWaiting() and step.goal != tutorialStepClass.goals.FLIP: ##안내 중에 휠이나 우클릭으로 딴 데를 보면, 멈춘 뒤 다시 맞춤
		reframed = false
	if hud.manager.pack != null and hud.assembly.layerCursor != hud.manager.pack.corridor.entrance:
		looked = true
	if step == null:
		return
	if hud.manager.pack == null:
		queue.clear()
		begin(null)
		return
	queue_redraw()
	if not reframed and not step.passive and not hud.assembly.camera.isMoving():
		reframe()
	if step.passive and not hud.manager.isLocked():
		shownFor += delta
	if not step.passive and not hud.manager.busy and hud.manager.phase == battleManager.phases.PLAYER and not isDone() and cannotDo():
		begin(step.next)
	elif isDone() or (step.passive and (shownFor > step.seconds or hud.manager.turnCount > startTurn)):
		begin(step.next)

func isDone()->bool: ##CLICK은 _input이 처리
	var manager:battleManager = hud.manager
	match step.goal:
		tutorialStepClass.goals.SELECT:
			return manager.selected != null and manager.selected == getTarget()
		tutorialStepClass.goals.SHOOT:
			return hasDone("shotThisTurn")
		tutorialStepClass.goals.MOVE:
			return hasDone("movedThisTurn")
		tutorialStepClass.goals.ENDTURN:
			return manager.turnCount > startTurn
		tutorialStepClass.goals.LOOK:
			return hud.assembly.layerCursor != startLayer
		tutorialStepClass.goals.FLIP, tutorialStepClass.goals.TURN: ##단추든 우클릭이든 돌기만 하면 됨
			return startFront.dot(-hud.assembly.camera.originalBasis.z) < 0
		tutorialStepClass.goals.CALL:
			return manager.support.aiming
		tutorialStepClass.goals.STRIKE:
			return manager.support.target != null
	return false

func hasDone(Rflag:String)->bool: ##그 일을 하던 사람이 했나. 정해진 사람이 없으면 누구든
	if hud.manager.busy:
		return false
	if doer != null and is_instance_valid(doer):
		return doer.get(Rflag)
	return hud.manager.playerFaction.vojniks.any(func(i): return i.get(Rflag))

func doGoal()->void: ##밝은 곳을 누르면, 정확히 어디를 눌렀든 시킨 일을 함
	var manager:battleManager = hud.manager
	match step.goal:
		tutorialStepClass.goals.SELECT:
			manager.select(getTarget())
		tutorialStepClass.goals.SHOOT:
			manager.onVojnikClicked(getTarget())
		tutorialStepClass.goals.MOVE:
			manager.onCoverClicked(getTarget())
		tutorialStepClass.goals.LOOK:
			hud.assembly.setCursor(getTarget())
		tutorialStepClass.goals.STRIKE:
			manager.support.choose(getTarget())

func showTarget()->void: ##가리킬 것이 벽 너머나 화면 밖이면, 그것이 보이는 아군의 자리로 카메라를 옮김
	var target:Node3D = getTarget()
	if target == null or target is layerClass:
		return
	var place:layerClass = target.getLayer()
	var here:layerClass = hud.assembly.layerCursor
	var flying:bool = target is grenadeClass and here != place ##날아오는 중이라 지금 위치는 믿을 수 없음
	if not flying and here.straights.get(place, false) and here.distances[place] <= 2 and FIELD.encloses(getHole()) and here.global_position.direction_to(place.global_position).dot(-hud.assembly.camera.originalBasis.z) > -0.3:
		return
	var view:layerClass = place
	for i in hud.manager.playerFaction.vojniks:
		var layer:layerClass = i.getLayer()
		if layer == place: ##바로 그 칸에 아군이 있으면 거기서 봄
			view = place
			break
		if layer.straights.get(place, false) and layer.distances[place] <= 2 and (view == place or layer.distances[place] < view.distances[place]):
			view = layer
	hud.assembly.setCursor(view, place.position - view.position)

func getTarget()->Node3D: ##가리키는 것. 전투 중에 정해지는 것은 단계가 시작될 때 고른 것을 계속 씀
	if step.spot in DYNAMIC:
		return picked if is_instance_valid(picked) else null
	return step.target if is_instance_valid(step.target) else null

func findTarget()->Node3D:
	var manager:battleManager = hud.manager
	var allies:Array[vojnikClass] = manager.playerFaction.vojniks
	match step.spot:
		tutorialStepClass.spots.THROWER:
			return findThrower()
		tutorialStepClass.spots.GRENADE:
			return manager.getNearGrenade()
		tutorialStepClass.spots.AMBUSHER:
			return manager.lastAmbusher if is_instance_valid(manager.lastAmbusher) else null
		tutorialStepClass.spots.DROPPED: ##적 곁에 떨어진 것
			for i in manager.grenades:
				if not manager.isHeld(i.getLayer()):
					return i
			return null
		tutorialStepClass.spots.SHOOTER: ##투척병이나 기습한 적을 쏠 수 있는 아군
			var foe:vojnikClass = findThrower()
			if step.next != null and step.next.spot == tutorialStepClass.spots.AMBUSHER: ##누구를 쏠지는 다음 단계가 정함
				foe = manager.lastAmbusher if is_instance_valid(manager.lastAmbusher) else null
			for i in allies:
				if foe != null and not i.acted and i.canShoot(foe):
					return i
			return null
		tutorialStepClass.spots.ENDANGERED: ##수류탄 곁에 있고 피할 수 있는 아군
			for i in allies:
				if not i.acted and manager.hasGrenade(i.getLayer()) and findSafeCover(i) != null:
					return i
			return null
		tutorialStepClass.spots.SAFECOVER:
			return findSafeCover(manager.selected) if manager.selected != null else null
		tutorialStepClass.spots.CROWD: ##적이 가장 많고 아군이 없는 칸
			var best:layerClass = null
			var most:int = 0
			for i in manager.pack.corridor.layers.values():
				var count:int = i.covers.filter(func(c): return c.slot != null and not c.slot.faction.isPlayer()).size()
				if count > most and not manager.isHeld(i) and i.hasWindow():
					most = count
					best = i
			return best
	return step.target if is_instance_valid(step.target) else null

func findThrower()->vojnikClass:
	for f in hud.manager.getEnemyFactions():
		for i in f.vojniks:
			if i.plan == vojnikClass.plans.THROW:
				return i
	return null

func findSafeCover(Rvojnik:vojnikClass)->coverClass: ##수류탄이 없는 옆 칸 가운데 적이 덜 겨누는 곳. 같은 칸은 수류탄이 없을 때만
	var here:layerClass = Rvojnik.getLayer()
	var choices:Array[layerClass] = here.junctions.duplicate()
	if not hud.manager.hasGrenade(here):
		choices.append(here)
	var best:coverClass = null
	var least:int = 99
	for i in choices:
		var spot:coverClass = i.getEmptyCover()
		if spot == null or hud.manager.hasGrenade(i):
			continue
		var danger:int = 0
		for f in hud.manager.getEnemyFactions():
			for j in f.vojniks:
				if j.getLayer().distances.get(i, 99) <= j.fireRange and j.getLayer().straights[i]:
					danger += 1
		if danger < least:
			least = danger
			best = spot
	return best

func getHole()->Rect2:
	if step == null:
		return Rect2()
	var target:Node3D = getTarget()
	var alive:bool = target != null
	match step.spot:
		tutorialStepClass.spots.THROWER: ##던지는 팔까지
			return worldRect(target, Vector3(-2.5, 0, 0), Vector3(2.5, 5.6, 0)) if alive else Rect2()
		tutorialStepClass.spots.VOJNIK, tutorialStepClass.spots.AMBUSHER, tutorialStepClass.spots.SHOOTER, tutorialStepClass.spots.ENDANGERED:
			return worldRect(target, Vector3(-1.6, 0, 0), Vector3(1.6, 5.6, 0)) if alive else Rect2()
		tutorialStepClass.spots.GRENADE, tutorialStepClass.spots.DROPPED:
			return worldRect(target, Vector3(-1.2, -0.3, 0), Vector3(1.2, 1.6, 0)) if alive else Rect2()
		tutorialStepClass.spots.COVER, tutorialStepClass.spots.SAFECOVER:
			return worldRect(target, Vector3(-2.8, 0, 0), Vector3(2.8, 3.6, 0)) if alive else Rect2()
		tutorialStepClass.spots.GAUGE:
			return worldRect(target, Vector3(-4.0, 2.4, 0), Vector3(-1.4, 4.1, 0)) if alive else Rect2()
		tutorialStepClass.spots.LAYERONMAP, tutorialStepClass.spots.CROWD:
			var map:minimapClass = hud.get_parent().minimap
			return Rect2(map.get_global_rect().position + map.dotOf(target), Vector2.ZERO).grow(20) if alive and map != null else Rect2()
		tutorialStepClass.spots.ENDKEY:
			return battleHudClass.ENDKEY
		tutorialStepClass.spots.CAMERAKEY:
			return battleHudClass.CAMERAKEY
		tutorialStepClass.spots.SUPPORTKEY:
			return battleHudClass.SUPPORTKEY
		tutorialStepClass.spots.COUNTS:
			return battleHudClass.TURNPANEL
	return Rect2()

func worldRect(Rnode:Node3D, Rlow:Vector3, Rhigh:Vector3)->Rect2: ##전장의 네모를 화면의 네모로
	var camera:Camera3D = hud.assembly.camera
	var side:Vector3 = camera.global_basis.x
	var corners:Array[Vector2] = []
	for i in [Vector2(Rlow.x, Rlow.y), Vector2(Rhigh.x, Rhigh.y)]:
		corners.append(camera.unproject_position(Rnode.global_position + side * i.x + Vector3(0, i.y, 0)) + hud.assembly.position)
	return Rect2(corners[0], Vector2.ZERO).expand(corners[1]).grow(8)

func _has_point(Rpoint:Vector2)->bool: ##막는 안내는 모두 받음. 밝은 곳의 단추와 Pause만 통과시킴
	if step == null or step.passive or battleHudClass.PAUSEKEY.has_point(Rpoint):
		return false
	return step.goal in HANDLED or not getHole().has_point(Rpoint)

func _input(event:InputEvent)->void: ##눌러서 넘기는 단계는 밝은 곳을 눌러도 넘어가고, 그 누름은 게임에도 전해짐
	if step == null or step.passive or step.goal != tutorialStepClass.goals.CLICK or hud.manager.busy or isWaiting(): ##안 보이는 안내가 넘어가지 않게
		return
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
		begin.call_deferred(step.next)

func _gui_input(event:InputEvent)->void:
	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_LEFT and event.pressed and step.goal in HANDLED and getHole().has_point(event.position):
			doGoal()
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

func wrapWords(Rtext:String)->String: ##한글은 글자마다 끊겨서, 낱말 사이에서만 줄을 바꿈
	var lines:PackedStringArray = []
	for i in Rtext.split("\n"):
		var line:String = ""
		for j in i.split(" "):
			var longer:String = j if line == "" else line + " " + j
			if line != "" and battleHudClass.HANGUL.get_string_size(longer, HORIZONTAL_ALIGNMENT_LEFT, -1, BODYSIZE).x > BODYWIDTH:
				lines.append(line)
				longer = j
			line = longer
		lines.append(line)
	return "\n".join(lines)

func drawText(Rhole:Rect2)->void: ##검은 띠. 한 줄이면 크게
	var font:Font = battleHudClass.HANGUL
	var title:String = step.text.get_slice("\n", 0).trim_prefix("# ") if step.text.begins_with("# ") else ""
	var body:String = step.text.substr(step.text.find("\n") + 1) if title != "" else step.text
	var textSize:int = BODYSIZE if step.text.contains("\n") else TEXTSIZE
	if textSize == BODYSIZE:
		body = wrapWords(body)
	var bodySize:Vector2 = font.get_multiline_string_size(body, HORIZONTAL_ALIGNMENT_LEFT, -1, textSize)
	var titleHeight:float = font.get_height(TITLESIZE) + 2 if title != "" else 0.0
	var box:Vector2 = Vector2(bodySize.x, bodySize.y + titleHeight) + Vector2(PADDING * 3, PADDING * 2)
	var spot:Vector2 = Vector2(size.x / 2 - box.x / 2, 200) ##밝은 곳이 없으면 가운데
	if Rhole.has_area(): ##위에 자리가 있으면 위, 없으면 아래
		spot = Vector2(Rhole.get_center().x - box.x / 2, Rhole.position.y - box.y - 18)
		if spot.y < 10:
			spot.y = Rhole.end.y + 18
	spot = spot.clamp(Vector2.ONE * 10, size - box - Vector2.ONE * 10)
	draw_rect(Rect2(spot, box), PAPER)
	var at:Vector2 = spot + Vector2(PADDING * 1.5, PADDING)
	if title != "":
		draw_string(font, at + Vector2(0, font.get_ascent(TITLESIZE)), title, HORIZONTAL_ALIGNMENT_LEFT, -1, TITLESIZE, hudGuideClass.STRONG)
	draw_multiline_string(font, at + Vector2(0, titleHeight + font.get_ascent(textSize)), body, HORIZONTAL_ALIGNMENT_LEFT, -1, textSize, -1, Color(0.96, 0.98, 0.94))
