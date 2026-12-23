extends Control ##멈춤 창. 씬에 있던 옛 창과 단추는 숨기기만 하고, 하던 일(나가기, 설정)은 그 단추의 이벤트를 그대로 부름

const MENU:Rect2 = Rect2(418, 122, 316, 404)
const HELP:Rect2 = Rect2(66, 34, 1020, 580)
const KEYSIZE:Vector2 = Vector2(210, 37)
const KEYGAP:float = 48

var menu:Control
var help:Control

func _ready()->void:
	mouse_filter = Control.MOUSE_FILTER_STOP ##멈춘 동안 창 밖의 전장이 눌리지 않게
	$MarginContainer.visible = false
	var shade:ColorRect = ColorRect.new()
	shade.color = Color(0, 0, 0, 0.55)
	shade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(shade)
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	menu = addWindow(MENU, "일시정지")
	help = addWindow(HELP, "도움말")
	var row:Node = $MarginContainer/VBoxContainer/HBoxContainer
	var keys:Array = [["menuResume", _on_button_pressed], ["menuRetry", retry], ["menuHelp", showHelp.bind(true)],
		["menuSetting", row.get_node("triggerButtonClass2").pressed.emit], ["menuExit", row.get_node("triggerButtonClass").pressed.emit]]
	for i in keys.size():
		addKey(menu, keys[i][0], Vector2((MENU.size.x - KEYSIZE.x) / 2, 96 + KEYGAP * i), keys[i][1])
	var page:helpPageClass = helpPageClass.new()
	help.add_child(page)
	page.position = Vector2(48, 78)
	page.size = Vector2(HELP.size.x - 84, 400)
	addKey(help, "menuBack", Vector2((HELP.size.x - KEYSIZE.x) / 2, HELP.size.y - 78), showHelp.bind(false))
	visibility_changed.connect(showHelp.bind(false))
	showHelp(false)

func addWindow(Rrect:Rect2, Rtitle:String)->Control:
	var window:Panel = Panel.new()
	window.add_theme_stylebox_override("panel", battleHudClass.getBox("window9", 27))
	window.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	add_child(window)
	window.position = Rrect.position
	window.size = Rrect.size
	var title:Label = Label.new()
	title.text = Rtitle
	title.add_theme_font_override("font", battleHudClass.HANGUL)
	title.add_theme_font_size_override("font_size", 28)
	title.add_theme_color_override("font_color", battleHudClass.INK)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	window.add_child(title)
	title.position = Vector2(0, 42)
	title.size = Vector2(Rrect.size.x, 34)
	return window

func addKey(Rwindow:Control, Rname:String, Rspot:Vector2, Raction:Callable)->void:
	var key:TextureButton = TextureButton.new()
	key.name = Rname
	key.texture_normal = load(battleHudClass.FOLDER + Rname + ".png")
	key.texture_pressed = load(battleHudClass.FOLDER + Rname + "Down.png")
	key.ignore_texture_size = true
	key.stretch_mode = TextureButton.STRETCH_SCALE
	key.focus_mode = Control.FOCUS_NONE
	key.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	key.pressed.connect(Raction)
	key.button_down.connect(soundClass.play.bind("key"))
	key.mouse_entered.connect(key.set_modulate.bind(Color(1.35, 1.35, 1.3)))
	key.mouse_exited.connect(key.set_modulate.bind(Color.WHITE))
	Rwindow.add_child(key)
	key.position = Rspot
	key.size = KEYSIZE

func showHelp(Ron:bool)->void:
	help.visible = Ron
	menu.visible = not Ron

func retry()->void:
	visible = false
	get_tree().current_scene.retry()

func _on_button_pressed():
	visible = false
