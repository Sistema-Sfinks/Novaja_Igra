extends Control
class_name minimapClass ##점 = 레이어, 선 = junctions. 누르면 카메라가 그리로 감

const MARGIN:float = 28
const DOTSIZE:float = 9
const CLICKSIZE:float = 22
const LINECOLOR:Color = Color(0.7, 0.7, 0.7, 0.7)
const DOTCOLOR:Color = Color(0.85, 0.85, 0.85)
const AIMCOLOR:Color = Color(0.95, 0.25, 0.2) ##여기 겨눈 적이 있음
const ALLYCOLOR:Color = Color(0.5, 0.75, 1.0)
const ENEMYCOLOR:Color = Color(1.0, 0.5, 0.45)

var assembly:subViewportAssembly
var layers:Array[layerClass]
var center:Vector2 ##지도 한가운데(월드 x, z)
var ratio:float = 1 ##월드 1이 화면에서 몇 픽셀

func setup(Rcorridor:corridorClass, Rassembly:subViewportAssembly)->void:
	assembly = Rassembly
	layers.assign(Rcorridor.layers.values())
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	fit()

func fit()->void: ##모든 점이 들어오게 배율을 정함. 가로세로 비율은 그대로
	var box:Rect2 = Rect2(flat(layers[0]), Vector2.ZERO)
	for i in layers:
		box = box.expand(flat(i))
	center = box.get_center()
	var room:Vector2 = size - Vector2.ONE * MARGIN * 2
	ratio = minf(room.x / maxf(box.size.x, 1), room.y / maxf(box.size.y, 1))

func flat(Rlayer:layerClass)->Vector2:
	return Vector2(Rlayer.position.x, Rlayer.position.z) ##앞(-z)이 위로 감

func dotOf(Rlayer:layerClass)->Vector2:
	return size / 2 + (flat(Rlayer) - center) * ratio

func _process(_delta:float)->void:
	queue_redraw()

func _draw()->void:
	fit()
	for i in layers:
		for j in i.junctions:
			draw_line(dotOf(i), dotOf(j), LINECOLOR, 2)
	for i in layers:
		drawLayer(i)

func drawLayer(Rlayer:layerClass)->void:
	var dot:Vector2 = dotOf(Rlayer)
	var ally:int = 0
	var enemy:int = 0
	var aimed:bool = false
	for i in Rlayer.covers:
		if i.slot == null:
			continue
		if i.slot.faction.factionName == "Regular":
			ally += 1
		else:
			enemy += 1
			aimed = aimed or i.slot.plan == vojnikClass.plans.AIM
	if Rlayer == assembly.layerCursor:
		draw_arc(dot, DOTSIZE + 5, 0, TAU, 24, Color.WHITE, 2)
		var front:Vector3 = -assembly.camera.originalBasis.z
		draw_line(dot, dot + Vector2(front.x, front.z).normalized() * (DOTSIZE + 14), Color.WHITE, 2)
	draw_circle(dot, DOTSIZE, AIMCOLOR if aimed else DOTCOLOR)
	var font:Font = ThemeDB.fallback_font
	if ally > 0:
		draw_string(font, dot + Vector2(-26, 5), str(ally), HORIZONTAL_ALIGNMENT_LEFT, -1, 16, ALLYCOLOR)
	if enemy > 0:
		draw_string(font, dot + Vector2(17, 5), str(enemy), HORIZONTAL_ALIGNMENT_LEFT, -1, 16, ENEMYCOLOR)

func _gui_input(event:InputEvent)->void:
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
		var layer:layerClass = layerAt(event.position)
		if layer != null:
			assembly.setCursor(layer)
		accept_event()

func layerAt(Rpos:Vector2)->layerClass:
	var nearest:layerClass = null
	for i in layers:
		var far:float = dotOf(i).distance_to(Rpos)
		if far <= CLICKSIZE and (nearest == null or far < dotOf(nearest).distance_to(Rpos)):
			nearest = i
	return nearest
