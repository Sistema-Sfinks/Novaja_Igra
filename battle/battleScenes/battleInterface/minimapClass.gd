extends Control
class_name minimapClass ##배치도. Су-27 계기판의 항법 화면처럼 자리를 고리로, 길을 선으로. 누르면 카메라가 그리로 감

const CLICKSIZE:float = 22
const GRID:float = 10 ##레이어 간격(월드)
const MAXSTEP:Vector2 = Vector2(66, 54) ##한 칸이 화면에서 가질 수 있는 최대 크기
const TRAILTIME:float = 1.6 ##도착하고 나서 지나온 길이 꺼지는 시간
const RADIUS:float = 10.5 ##사람이 있는 자리
const EMPTYRADIUS:float = 5.5
const LINE:Color = Color8(108, 200, 128) ##Су-27 계기판에서 잰 선 색
const INK:Color = Color8(26, 32, 32) ##채운 고리 속의 숫자
const STROKES:Dictionary[String, Array] = { ##빔으로 긋는 숫자. 가로 6, 세로 10
	"0": [[1,0, 5,0, 6,1, 6,9, 5,10, 1,10, 0,9, 0,1, 1,0]], "1": [[1.2,2, 3.4,0, 3.4,10]],
	"2": [[0,1.2, 1,0, 5,0, 6,1, 6,4, 0,10, 6,10]], "3": [[0,0, 6,0, 2.8,4, 5,4, 6,5.2, 6,9, 5,10, 1,10, 0,9]],
	"4": [[4.4,10, 4.4,0, 0,6.6, 6,6.6]], "5": [[6,0, 0.6,0, 0.3,4.2, 4.8,4.2, 6,5.4, 6,8.8, 5,10, 1,10, 0,9]],
	"6": [[5.4,0, 3.4,0, 0,5, 0,9, 1,10, 5,10, 6,9, 6,5.4, 5,4.4, 0.6,4.4]], "7": [[0,0, 6,0, 2.4,10]],
	"8": [[1,0, 5,0, 6,1, 6,4, 5,4.8, 1,4.8, 0,4, 0,1, 1,0], [1,4.8, 0,5.8, 0,9, 1,10, 5,10, 6,9, 6,5.8, 5,4.8]],
	"9": [[0.6,10, 2.6,10, 6,5, 6,1, 5,0, 1,0, 0,1, 0,4.6, 1,5.6, 5.4,5.6]]}

var assembly:subViewportAssembly
var support:supportClass ##BTR 지원. battleInterface가 넣어 줌
var layers:Array[layerClass]
var spots:Dictionary[layerClass, Vector2] ##칸으로 반듯하게 맞춘 자리
var center:Vector2
var step:Vector2 = MAXSTEP
var trailLight:float = 0 ##지나온 길의 밝기. 도착하면 서서히 꺼짐

func setup(Rcorridor:corridorClass, Rassembly:subViewportAssembly)->void:
	assembly = Rassembly
	layers.assign(Rcorridor.layers.values())
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	straighten()
	fit()

func straighten()->void: ##조금 어긋난 자리는 같은 줄로. 겹치면 실제 자리를 그대로 씀
	var taken:Dictionary[Vector2, bool] = {}
	for i in layers:
		var raw:Vector2 = Vector2(i.position.x, i.position.z) / GRID ##앞(-z)이 위
		var spot:Vector2 = raw.sign() * (raw.abs() + Vector2.ONE * 0.49).floor()
		if taken.has(spot):
			for j in layers:
				spots[j] = Vector2(j.position.x, j.position.z) / GRID
			return
		taken[spot] = true
		spots[i] = spot

func fit()->void: ##모든 자리가 들어오게 칸 크기를 정함
	var box:Rect2 = Rect2(spots[layers[0]], Vector2.ZERO)
	for i in layers:
		box = box.expand(spots[i])
	center = box.get_center()
	var room:Vector2 = size - Vector2.ONE * RADIUS * 3
	step = MAXSTEP.min(room / box.size.max(Vector2.ONE * 0.01))

func dotOf(Rlayer:layerClass)->Vector2:
	return size / 2 + (spots[Rlayer] - center) * step

func countOf(Rlayer:layerClass)->Dictionary: ##ally, enemy는 사람 수, aimed는 겨눈 적이 있나
	var result:Dictionary = {"ally": 0, "enemy": 0, "aimed": false}
	for i in Rlayer.covers:
		if i.slot == null or not (i.slot.isTarget() or i.slot.drives):
			continue
		if i.slot.faction.factionName == "Regular":
			result.ally += 1
		else:
			result.enemy += 1
			result.aimed = result.aimed or i.slot.plan == vojnikClass.plans.AIM
	return result

func radiusOf(Rcount:Dictionary)->float:
	return RADIUS if Rcount.ally + Rcount.enemy > 0 else EMPTYRADIUS

func _has_point(Rpoint:Vector2)->bool: ##점 근처에서만 클릭을 받음
	return layerAt(Rpoint) != null

func _process(delta:float)->void:
	trailLight = 1.0 if not assembly.camera.route.is_empty() else move_toward(trailLight, 0, delta / TRAILTIME)
	queue_redraw()

func _draw()->void:
	fit()
	var counts:Dictionary[layerClass, Dictionary] = {}
	for i in layers:
		counts[i] = countOf(i)
	drawTrail(counts)
	for i in layers:
		for j in i.junctions:
			if layers.find(i) < layers.find(j) or not j.junctions.has(i):
				drawLink(i, j, counts)
	for i in layers:
		drawLayer(i, counts[i])
		if get_tree().current_scene.get("manager") != null and get_tree().current_scene.manager.hasGrenade(i):
			drawGrenade(dotOf(i))
		if support != null and (support.target == i or (support.aiming and i.hasWindow())):
			drawSight(dotOf(i), support.aiming)
	if get_tree().current_scene.get("manager") != null:
		for i in get_tree().current_scene.manager.destination:
			if is_instance_valid(i) and spots.has(i): ##전투가 바뀌는 순간에는 앞 전투의 것일 수 있음
				drawFlag(dotOf(i))
	drawEye(counts)

func drawFlag(Rcenter:Vector2)->void: ##나아갈 곳. 작은 깃발
	var foot:Vector2 = Rcenter + Vector2(-RADIUS - 7, 4)
	stroke([foot, foot + Vector2(0, -17), foot + Vector2(9, -13), foot + Vector2(0, -9)], LINE)

func drawTrail(Rcounts:Dictionary)->void: ##방금 어디서 어디로 왔는지. 굵은 선
	var trail:Array[layerClass] = assembly.camera.trail
	for i in range(1, trail.size()):
		if trail[i] != trail[i - 1] and trailLight > 0:
			var way:Vector2 = dotOf(trail[i - 1]).direction_to(dotOf(trail[i]))
			draw_line(dotOf(trail[i - 1]) + way * radiusOf(Rcounts[trail[i - 1]]) * 1.2, dotOf(trail[i]) - way * radiusOf(Rcounts[trail[i]]) * 1.2, LINE * Color(1, 1, 1, 0.6 * trailLight), 6, true)

func drawEye(Rcounts:Dictionary)->void: ##카메라가 있는 자리와 보는 쪽. 카메라와 함께 움직임
	var ends:Array[layerClass] = assembly.camera.edge
	if ends.is_empty():
		return
	var whole:float = ends[0].position.distance_to(ends[1].position)
	var part:float = 0.0 if whole == 0 else clampf(ends[0].position.distance_to(assembly.camera.pivot) / whole, 0, 1)
	var dot:Vector2 = dotOf(ends[0]).lerp(dotOf(ends[1]), part)
	var front:Vector2 = Vector2(-sin(assembly.camera.yaw), -cos(assembly.camera.yaw))
	var across:Vector2 = front.orthogonal() * 3.8
	var base:Vector2 = dot + front * (lerpf(radiusOf(Rcounts[ends[0]]), radiusOf(Rcounts[ends[1]]), part) + 3)
	stroke([base + front * 6.5, base + across, base - across, base + front * 6.5], LINE)

func drawGrenade(Rcenter:Vector2)->void: ##떨어진 수류탄. 오른쪽 위의 깜빡이는 별표
	if fmod(Time.get_ticks_msec() / 1000.0, 0.5) > 0.32:
		return
	var spot:Vector2 = Rcenter + Vector2(RADIUS + 5, -RADIUS - 3)
	for i in 3:
		var arm:Vector2 = Vector2.from_angle(PI * i / 3 + PI / 2) * 5.5
		stroke([spot - arm, spot + arm], LINE)

func drawSight(Rcenter:Vector2, Rchoosing:bool)->void: ##BTR이 쏠 곳. 네 모서리의 꺾쇠. 고르는 중에는 깜빡임
	var color:Color = LINE
	if Rchoosing:
		color.a = 0.35 if fmod(Time.get_ticks_msec() / 1000.0, 0.6) > 0.35 else 1.0
	for i in [Vector2(1, 1), Vector2(1, -1), Vector2(-1, 1), Vector2(-1, -1)]:
		var corner:Vector2 = Rcenter + i * (RADIUS + 6)
		stroke([corner - Vector2(i.x * 6, 0), corner, corner - Vector2(0, i.y * 6)], color)

func getFront()->Vector2:
	var front:Vector3 = -assembly.camera.originalBasis.z
	return Vector2(front.x, front.z).normalized()

func drawLink(Rfrom:layerClass, Rto:layerClass, Rcounts:Dictionary)->void:
	var way:Vector2 = dotOf(Rfrom).direction_to(dotOf(Rto))
	var gaps:Array[float] = [radiusOf(Rcounts[Rfrom]) + 0.5, radiusOf(Rcounts[Rto]) + 0.5]
	if Rfrom == assembly.layerCursor and way.dot(getFront()) > 0.7: ##보는 방향의 세모와 안 겹치게
		gaps[0] += 11
	if Rto == assembly.layerCursor and -way.dot(getFront()) > 0.7:
		gaps[1] += 11
	stroke([dotOf(Rfrom) + way * gaps[0], dotOf(Rto) - way * gaps[1]], LINE * Color(1, 1, 1, 0.8))

func drawLayer(Rlayer:layerClass, Rcount:Dictionary)->void:
	var dot:Vector2 = dotOf(Rlayer)
	var radius:float = radiusOf(Rcount)
	var watching:bool = Rlayer == assembly.layerCursor
	var both:bool = Rcount.ally > 0 and Rcount.enemy > 0
	var side:Vector2 = Vector2(RADIUS * 1.25, 0) if both else Vector2.ZERO ##한자리에 같이 있으면 아군은 왼쪽, 적은 오른쪽
	if Rcount.enemy == 0 or both:
		if watching:
			draw_circle(dot - side, radius, LINE, true, -1, true)
		else:
			stroke(ring(dot - side, radius, 8, PI / 8), LINE)
		if Rcount.ally > 0:
			drawNumber(dot - side, Rcount.ally, INK if watching else LINE)
	if Rcount.enemy > 0:
		var shape:PackedVector2Array = ring(dot + side, radius * 1.24, 4, 0)
		var color:Color = LINE
		if Rcount.aimed: ##겨눈 적이 있으면 깜빡임
			color.a = 0.35 if fmod(Time.get_ticks_msec() / 1000.0, 0.8) > 0.5 else 1.0
		if watching and not both:
			draw_colored_polygon(shape.slice(0, 4), color)
		stroke(shape, color)
		drawNumber(dot + side, Rcount.enemy, INK if watching and not both else color)

func ring(Rcenter:Vector2, Rradius:float, Rsides:int, Rturn:float)->PackedVector2Array:
	var points:PackedVector2Array = []
	for i in Rsides + 1:
		points.append(Rcenter + Vector2.from_angle(TAU * i / Rsides + Rturn) * Rradius)
	return points

func stroke(Rpoints:PackedVector2Array, Rcolor:Color, Rwidth:float = 1.5)->void: ##둘레가 살짝 번지는 선
	draw_polyline(Rpoints, Rcolor * Color(1, 1, 1, 0.16), Rwidth * 3, true)
	draw_polyline(Rpoints, Rcolor, Rwidth, true)

func drawNumber(Rcenter:Vector2, Rnumber:int, Rcolor:Color)->void:
	for i in STROKES[str(mini(Rnumber, 9))]:
		var points:PackedVector2Array = []
		for j in range(0, i.size(), 2):
			points.append(Rcenter + (Vector2(i[j], i[j + 1]) - Vector2(3, 5)) * 0.9)
		draw_polyline(points, Rcolor, 1.5, true)

func _gui_input(event:InputEvent)->void:
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
		var layer:layerClass = layerAt(event.position)
		if support == null or not support.choose(layer): ##BTR이 쏠 곳을 고르는 중이 아니면 그쪽을 봄
			assembly.setCursor(layer)
		accept_event()

func layerAt(Rpos:Vector2)->layerClass:
	var nearest:layerClass = null
	for i in layers:
		var far:float = dotOf(i).distance_to(Rpos)
		if far <= CLICKSIZE and (nearest == null or far < dotOf(nearest).distance_to(Rpos)):
			nearest = i
	return nearest
