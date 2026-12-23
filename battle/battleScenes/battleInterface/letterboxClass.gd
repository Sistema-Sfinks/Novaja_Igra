extends Control
class_name letterboxClass ##전투 도중의 짧은 장면. 위아래에서 검은 띠가 내려오고 한마디가 나옴. 누르면 넘어감

const BANDHEIGHT:float = 84
const SLIDETIME:float = 0.22
const TEXTSIZE:int = 28

var text:String = ""
var shown:float = 0 ##0이면 걷힘, 1이면 다 내려옴
var skipped:bool = false

func _ready()->void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	visible = false

func play(Rtext:String, Rseconds:float)->void:
	text = Rtext
	skipped = false
	visible = true
	await slideTo(1)
	var left:float = Rseconds
	while left > 0 and not skipped:
		await get_tree().process_frame
		left -= get_process_delta_time()
	await slideTo(0)
	visible = false

func slideTo(Rvalue:float)->void:
	var tween:Tween = create_tween()
	tween.tween_method(setShown, shown, Rvalue, SLIDETIME).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC)
	await tween.finished

func setShown(Rvalue:float)->void:
	shown = Rvalue
	queue_redraw()

func _gui_input(event:InputEvent)->void:
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
		skipped = true
	accept_event()

func _draw()->void:
	var tall:float = BANDHEIGHT * shown
	draw_rect(Rect2(0, 0, size.x, tall), Color.BLACK)
	draw_rect(Rect2(0, size.y - tall, size.x, tall), Color.BLACK)
	if shown >= 0.99:
		draw_string(battleHudClass.HANGUL, Vector2(0, size.y - BANDHEIGHT / 2 + 10), text, HORIZONTAL_ALIGNMENT_CENTER, size.x, TEXTSIZE, battleHudClass.INK)
