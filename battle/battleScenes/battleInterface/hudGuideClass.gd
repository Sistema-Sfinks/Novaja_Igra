extends Control
class_name hudGuideClass ##화면 위의 목표, 마우스를 올린 것의 설명, 모두 움직였을 때 행동 종료를 가리킴. 누르는 것은 막지 않음

const INK:Color = battleHudClass.INK
const SOFT:Color = Color8(168, 166, 156)
const STRONG:Color = Color8(255, 160, 104) ##두 배, 쓰러뜨림
const EDGE:Color = Color8(108, 200, 128)
const PAPER:Color = Color(0.05, 0.05, 0.05, 0.82) ##화면 위에 뜨는 글은 모두 이 띠. 금속 테는 조작판에만
const GOALSIZE:int = 21
const TIPSIZE:int = 20

var hud:battleHudClass

func setup(Rhud:battleHudClass)->void:
	hud = Rhud
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

func _process(_delta:float)->void:
	queue_redraw()

func _draw()->void:
	if hud.manager == null or hud.manager.pack == null:
		return
	if hud.goal != "":
		drawNote(hud.goal.replace("{turn}", str(hud.manager.turnCount)), 12, INK)
	if hud.getUrgent() != "":
		drawNote(hud.getUrgent(), 48, STRONG)
	drawGrenades()
	if hud.manager.isLocked() or (hud.tutorial.step != null and not hud.tutorial.step.passive):
		return
	if hud.isAllDone():
		drawCorners(battleHudClass.ENDKEY.grow(4 + 3 * sin(Time.get_ticks_msec() / 150.0)))
	if get_viewport().gui_get_hovered_control() == hud.assembly:
		var mouse:Vector2 = get_local_mouse_position()
		var tip:Array = getTip(hud.assembly.getThingAt(mouse - hud.assembly.position))
		if tip[0] != "":
			drawTip(tip, mouse + Vector2(20, 16))

func drawGrenades()->void: ##떨어진 수류탄을 가리키는 표지. 화면 밖이면 가장자리에
	var camera:Camera3D = hud.assembly.camera
	for i in hud.manager.grenades:
		if not is_instance_valid(i) or not faceCameraClass.canSee(i.getLayer()):
			continue
		var at:Vector3 = i.global_position + Vector3(0, 0.9, 0)
		if camera.is_position_behind(at):
			continue
		var spot:Vector2 = (camera.unproject_position(at) + hud.assembly.position).clamp(Vector2(70, 90), Vector2(size.x - 70, 455))
		var bob:float = 4 * sin(Time.get_ticks_msec() / 160.0)
		var tip:Vector2 = spot + Vector2(0, bob - 6)
		draw_colored_polygon([tip, tip + Vector2(-9, -13), tip + Vector2(9, -13)], STRONG)
		var font:Font = battleHudClass.HANGUL
		var wide:float = font.get_string_size("수류탄", HORIZONTAL_ALIGNMENT_LEFT, -1, TIPSIZE).x + 16
		draw_rect(Rect2(tip + Vector2(-wide / 2, -41), Vector2(wide, 27)), PAPER)
		draw_string(font, tip + Vector2(-wide / 2 + 8, -21), "수류탄", HORIZONTAL_ALIGNMENT_LEFT, -1, TIPSIZE, STRONG)

func drawNote(Rtext:String, Rtop:float, Rcolor:Color)->void: ##화면 위 가운데의 한 줄
	var font:Font = battleHudClass.HANGUL
	var box:Vector2 = font.get_string_size(Rtext, HORIZONTAL_ALIGNMENT_LEFT, -1, GOALSIZE) + Vector2(20, 10)
	var spot:Vector2 = Vector2(size.x / 2 - box.x / 2, Rtop)
	draw_rect(Rect2(spot, box), PAPER)
	draw_string(font, spot + Vector2(10, 5 + font.get_ascent(GOALSIZE)), Rtext, HORIZONTAL_ALIGNMENT_LEFT, -1, GOALSIZE, Rcolor)

func drawTip(Rtip:Array, Rspot:Vector2)->void: ##마우스 옆 한 줄, 쏠 때는 남을 체력까지
	var font:Font = battleHudClass.HANGUL
	var box:Vector2 = font.get_string_size(Rtip[0], HORIZONTAL_ALIGNMENT_LEFT, -1, TIPSIZE) + Vector2(28, 20)
	var spot:Vector2 = Rspot.clamp(Vector2.ZERO, size - box)
	draw_rect(Rect2(spot, box), PAPER)
	draw_string(font, spot + Vector2(14, 11 + font.get_ascent(TIPSIZE)), Rtip[0], HORIZONTAL_ALIGNMENT_LEFT, -1, TIPSIZE, Rtip[1])

func getTip(Rthing:Node)->Array: ##[글, 색]. 누르면 어떻게 되는지
	var actor:vojnikClass = hud.manager.selected
	var ready:bool = actor != null and not actor.acted
	if Rthing is vojnikClass and Rthing.faction.isPlayer():
		if Rthing.drives:
			return ["행동 불가", SOFT]
		if Rthing.acted:
			return ["행동 종료", SOFT]
		if Rthing == actor and hud.manager.canGoOn():
			return ["앞 칸으로 이동", INK]
		return ["" if Rthing == actor else "선택", INK]
	if Rthing is vojnikClass:
		if not ready:
			return ["병력을 먼저 선택한다", INK]
		if not actor.canShoot(Rthing):
			return [actor.whyCannotShoot(Rthing), INK]
		var damage:int = actor.getDamageTo(Rthing)
		if damage >= Rthing.hp:
			return ["사격: 제압", STRONG]
		if not Rthing.isCoveredFrom(actor.getLayer()):
			return ["측면 사격: 체력 %d → %d" % [Rthing.hp, Rthing.hp - damage], STRONG]
		return ["사격: 체력 %d → %d" % [Rthing.hp, Rthing.hp - damage], INK]
	if Rthing is coverClass and ready:
		return ["이동", INK] if actor.canMoveTo(Rthing) else ["이동 거리 밖. 한 턴에 한 칸", SOFT]
	return ["", INK]

func drawCorners(Rrect:Rect2)->void:
	for i in [Vector2(0, 0), Vector2(1, 0), Vector2(0, 1), Vector2(1, 1)]:
		var corner:Vector2 = Rrect.position + Rrect.size * i
		var way:Vector2 = Vector2.ONE - i * 2
		draw_polyline([corner + Vector2(way.x * 16, 0), corner, corner + Vector2(0, way.y * 16)], EDGE, 3)
