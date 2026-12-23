extends Control
class_name hudGuideClass ##화면 위의 목표, 마우스를 올린 것의 설명, 모두 움직였을 때 행동 종료를 가리킴. 누르는 것은 막지 않음

const PAPER:Color = Color(0.05, 0.05, 0.05, 0.82)
const INK:Color = Color(0.95, 0.97, 0.93)
const STRONG:Color = Color8(255, 176, 120) ##두 배, 쓰러뜨림
const EDGE:Color = Color8(108, 200, 128)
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
		var text:String = hud.goal.replace("{turn}", str(hud.manager.turnCount))
		drawNote(text, Vector2(size.x / 2, 12), GOALSIZE, INK, true)
	if hud.manager.isLocked() or (hud.tutorial.step != null and not hud.tutorial.step.passive):
		return
	if hud.isAllDone():
		drawCorners(battleHudClass.ENDKEY.grow(4 + 3 * sin(Time.get_ticks_msec() / 150.0)))
	if get_viewport().gui_get_hovered_control() == hud.assembly:
		var mouse:Vector2 = get_local_mouse_position()
		var tip:Array = getTip(hud.assembly.getThingAt(mouse - hud.assembly.position))
		if tip[0] != "":
			drawNote(tip[0], mouse + Vector2(18, 14), TIPSIZE, tip[1], false)

func getTip(Rthing:Node)->Array: ##[글, 색]. 누르면 어떻게 되는지
	var actor:vojnikClass = hud.manager.selected
	var ready:bool = actor != null and not actor.acted
	if Rthing is vojnikClass and Rthing.faction.isPlayer():
		if Rthing.acted:
			return ["이번 차례 끝", INK]
		return ["" if Rthing == actor else "고르기", INK]
	if Rthing is vojnikClass:
		if not ready:
			return ["먼저 사람을 고르세요", INK]
		if not actor.canShoot(Rthing):
			return [actor.whyCannotShoot(Rthing), INK]
		var damage:int = actor.getDamageTo(Rthing)
		if damage >= Rthing.hp:
			return ["쏘기: 쓰러뜨림", STRONG]
		if not Rthing.isCoveredFrom(actor.getLayer()):
			return ["쏘기: 피해 %d (두 배)" % damage, STRONG]
		return ["쏘기: 피해 %d" % damage, INK]
	if Rthing is coverClass and ready:
		return ["이동" if actor.canMoveTo(Rthing) else "한 칸씩만 갈 수 있음", INK]
	return ["", INK]

func drawNote(Rtext:String, Rspot:Vector2, Rsize:int, Rcolor:Color, Rcenter:bool)->void:
	var font:Font = battleHudClass.HANGUL
	var box:Vector2 = font.get_string_size(Rtext, HORIZONTAL_ALIGNMENT_LEFT, -1, Rsize) + Vector2(20, 10)
	var spot:Vector2 = Rspot - Vector2(box.x / 2 if Rcenter else 0.0, 0)
	spot = spot.clamp(Vector2.ZERO, size - box)
	draw_rect(Rect2(spot, box), PAPER)
	draw_string(font, spot + Vector2(10, 5 + font.get_ascent(Rsize)), Rtext, HORIZONTAL_ALIGNMENT_LEFT, -1, Rsize, Rcolor)

func drawCorners(Rrect:Rect2)->void:
	for i in [Vector2(0, 0), Vector2(1, 0), Vector2(0, 1), Vector2(1, 1)]:
		var corner:Vector2 = Rrect.position + Rrect.size * i
		var way:Vector2 = Vector2.ONE - i * 2
		draw_polyline([corner + Vector2(way.x * 16, 0), corner, corner + Vector2(0, way.y * 16)], EDGE, 3)
