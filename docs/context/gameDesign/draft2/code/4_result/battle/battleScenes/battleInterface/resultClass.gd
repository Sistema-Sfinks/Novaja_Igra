extends Control
class_name resultClass ##전투가 끝난 뒤의 창. 제목, 몇 줄, 단추

const DARK:Color = Color(0, 0, 0, 0.72)
const INK:Color = Color(0.93, 0.95, 0.91)

func open(Rtitle:String, Rlines:Array[String], Rkeys:Dictionary[String, Callable])->void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP ##뒤의 전장이 눌리지 않게
	var back:ColorRect = ColorRect.new()
	back.color = DARK
	back.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	back.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(back)
	var box:VBoxContainer = VBoxContainer.new()
	box.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	box.grow_horizontal = Control.GROW_DIRECTION_BOTH
	box.grow_vertical = Control.GROW_DIRECTION_BOTH
	box.add_theme_constant_override("separation", 12)
	add_child(box)
	addText(box, Rtitle, 52)
	for i in Rlines:
		addText(box, i, 24)
	var row:HBoxContainer = HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 16)
	box.add_child(row)
	for i in Rkeys:
		var key:Button = Button.new()
		key.text = i
		key.custom_minimum_size = Vector2(170, 48)
		key.add_theme_font_override("font", battleHudClass.HANGUL)
		key.add_theme_font_size_override("font_size", 24)
		key.pressed.connect(Rkeys[i], CONNECT_ONE_SHOT)
		row.add_child(key)

func addText(Rbox:VBoxContainer, Rtext:String, Rsize:int)->void:
	var label:Label = Label.new()
	label.text = Rtext
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.add_theme_font_override("font", battleHudClass.HANGUL)
	label.add_theme_font_size_override("font_size", Rsize)
	label.add_theme_color_override("font_color", INK)
	Rbox.add_child(label)
