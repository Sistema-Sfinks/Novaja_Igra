extends Object
class_name menuKitClass ##시작 화면, 메인 메뉴, 캠페인이 함께 쓰는 그림과 단추

const FOLDER:String = "res://mainMenu/menuArt/"
const HANGUL:Font = preload("res://assets/fonts/KCC-KP-CheonRiMa-Normal-KP-2011KPS.ttf")
const GOST:Font = preload("res://assets/fonts/GOST_A_.ttf")
const PAPER:Color = Color8(232, 228, 214)
const YELLOW:Color = Color8(238, 216, 96)

static func piece(Rname:String)->Texture2D:
	return load(FOLDER + Rname + ".png")

static func fill(Rparent:Control, Rname:String)->TextureRect: ##화면을 채우는 배경
	var back:TextureRect = TextureRect.new()
	back.texture = piece(Rname)
	back.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	back.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	back.mouse_filter = Control.MOUSE_FILTER_IGNORE
	Rparent.add_child(back)
	back.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	return back

static func label(Rparent:Control, Rtext:String, Rspot:Vector2, Rsize:int, Rcolor:Color, Rfont:Font = HANGUL)->Label:
	var made:Label = Label.new()
	made.text = Rtext
	made.add_theme_font_override("font", Rfont)
	made.add_theme_font_size_override("font_size", Rsize)
	made.add_theme_color_override("font_color", Rcolor)
	made.mouse_filter = Control.MOUSE_FILTER_IGNORE
	made.position = Rspot
	Rparent.add_child(made)
	return made

##글자만 있는 단추. 가리키면 노랗게 되고 왼쪽에 짧은 줄이 생김
static func plate(Rparent:Control, Rspot:Vector2, Rtext:String, Raction:Callable, Rsize:int = 34)->Button:
	var key:Button = Button.new()
	key.text = Rtext
	key.flat = true
	key.focus_mode = Control.FOCUS_NONE
	key.add_theme_font_override("font", HANGUL)
	key.add_theme_font_size_override("font_size", Rsize)
	key.add_theme_color_override("font_color", PAPER)
	key.add_theme_color_override("font_hover_color", YELLOW)
	key.add_theme_color_override("font_pressed_color", YELLOW.darkened(0.3))
	key.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.7))
	key.add_theme_constant_override("outline_size", 8)
	for i in ["normal", "hover", "pressed"]:
		key.add_theme_stylebox_override(i, StyleBoxEmpty.new())
	key.position = Rspot
	Rparent.add_child(key)
	key.draw.connect(func(): if key.is_hovered(): key.draw_rect(Rect2(-18, key.size.y / 2 - 1.5, 12, 3), YELLOW))
	key.mouse_entered.connect(key.queue_redraw)
	key.mouse_exited.connect(key.queue_redraw)
	key.button_down.connect(soundClass.play.bind("key"))
	key.pressed.connect(Raction)
	return key
