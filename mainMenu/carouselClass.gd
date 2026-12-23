extends Control ##메인 메뉴. 가로로 긴 표지 카드를 겹쳐 놓고, 뒤의 카드는 오른쪽으로 삐져나와 조금 작게 보임

@export var campaignEvent:eventClass
@export var backEvent:eventClass
@export var settingEvent:eventClass
@export var oldThings:Array[Control]

const CARD:Vector2 = Vector2(768, 300)
const CENTER:Vector2 = Vector2(500, 338) ##맨 앞 카드의 가운데
const STEP:float = 190 ##뒤로 갈수록 오른쪽으로
const SHRINK:float = 0.84

var cards:Array[TextureButton]
var glow:TextureRect
var hint:Label
var hovered:int = -1
var front:int = 0
var shown:float = 0 ##맨 앞 번호를 부드럽게 따라감
var dragFrom:float = -1

func _ready()->void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	for i in oldThings:
		i.visible = false
	var dark:ColorRect = ColorRect.new()
	dark.color = Color8(17, 17, 18)
	dark.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(dark)
	dark.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	glow = TextureRect.new() ##맨 앞 카드 뒤의 빛
	var light:GradientTexture2D = GradientTexture2D.new()
	light.fill = GradientTexture2D.FILL_RADIAL
	light.fill_from = Vector2(0.5, 0.5)
	light.fill_to = Vector2(0.5, 1.0)
	light.gradient = Gradient.new()
	light.gradient.colors = PackedColorArray([Color(0.95, 0.5, 0.36, 0.5), Color(0.95, 0.5, 0.36, 0)])
	glow.texture = light
	glow.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	glow.size = CARD * Vector2(1.42, 2.0)
	glow.position = CENTER - glow.size / 2
	glow.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(glow)
	for i in 3:
		var card:TextureButton = TextureButton.new()
		card.texture_normal = menuKitClass.piece("card%d" % (i + 1))
		card.ignore_texture_size = true
		card.stretch_mode = TextureButton.STRETCH_SCALE
		card.size = CARD
		card.pivot_offset = CARD / 2
		card.pressed.connect(choose.bind(i))
		card.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		card.mouse_entered.connect(func(): hovered = i)
		card.mouse_exited.connect(func(): hovered = -1 if hovered == i else hovered)
		var edge:Panel = Panel.new() ##테두리와 그림자. 어디까지가 카드인지 보이게
		var box:StyleBoxFlat = StyleBoxFlat.new()
		box.draw_center = false
		box.set_border_width_all(3)
		box.border_color = Color8(222, 212, 186)
		box.shadow_color = Color(0, 0, 0, 0.75)
		box.shadow_size = 22
		box.shadow_offset = Vector2(6, 10)
		edge.add_theme_stylebox_override("panel", box)
		edge.mouse_filter = Control.MOUSE_FILTER_IGNORE
		edge.size = CARD
		edge.show_behind_parent = true
		card.add_child(edge)
		var line:ReferenceRect = ReferenceRect.new()
		line.border_color = Color8(222, 212, 186)
		line.border_width = 3
		line.editor_only = false
		line.size = CARD
		line.mouse_filter = Control.MOUSE_FILTER_IGNORE
		card.add_child(line)
		add_child(card)
		cards.append(card)
	hint = menuKitClass.label(self, "", Vector2(CENTER.x - CARD.x / 2, CENTER.y + CARD.y / 2 + 26), 28, menuKitClass.YELLOW)
	hint.size.x = CARD.x
	hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	menuKitClass.plate(self, Vector2(46, 26), "뒤로", func(): backEvent.action(), 28)
	menuKitClass.plate(self, Vector2(1040, 26), "설정", func(): settingEvent.action(), 28)
	arrange()

func choose(Rindex:int)->void: ##맨 앞이면 들어가고, 뒤의 것이면 앞으로 가져옴
	soundClass.play("key")
	if Rindex != front:
		front = Rindex
	elif Rindex == 0:
		campaignEvent.action()

func _process(delta:float)->void:
	shown = lerpf(shown, front, 1 - exp(-delta * 12))
	arrange()

func arrange()->void:
	for i in cards.size():
		var back:float = i - shown
		var near:float = maxf(back, 0)
		cards[i].position = CENTER - CARD / 2 + Vector2(STEP * back if back > 0 else 900 * back, 0)
		cards[i].scale = Vector2.ONE * pow(SHRINK, near)
		var light:float = clampf(1 - 0.42 * near, 0.25, 1) * (1.12 if i == hovered else 1.0)
		cards[i].modulate = Color(light, light, light)
	for i in cards.size(): ##뒤의 것부터 놓아야 보이는 순서와 눌리는 순서가 같음
		var order:int = cards.size() - 1 - i
		if order >= front:
			move_child(cards[order], -1)
	for i in front:
		move_child(cards[i], 2) ##왼쪽으로 빠진 것은 맨 뒤로
	hint.text = "눌러서 캠페인 시작" if front == 0 else "준비 중"
	hint.modulate.a = 0.75 + 0.25 * sin(Time.get_ticks_msec() / 300.0)
	glow.modulate.a = 1.0 if hovered == front else 0.7

func _input(event:InputEvent)->void: ##휠, 화살표, 옆으로 끌기
	if event is InputEventMouseButton and event.pressed and event.button_index in [MOUSE_BUTTON_WHEEL_DOWN, MOUSE_BUTTON_WHEEL_UP]:
		front = clampi(front + (1 if event.button_index == MOUSE_BUTTON_WHEEL_DOWN else -1), 0, cards.size() - 1)
	elif event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		if event.pressed:
			dragFrom = event.position.x
		elif dragFrom >= 0:
			var moved:float = event.position.x - dragFrom
			dragFrom = -1
			if absf(moved) > 60:
				front = clampi(front - int(signf(moved)), 0, cards.size() - 1)
				get_viewport().set_input_as_handled()
	elif event.is_action_pressed("ui_right"):
		front = mini(front + 1, cards.size() - 1)
	elif event.is_action_pressed("ui_left"):
		front = maxi(front - 1, 0)
	elif event.is_action_pressed("ui_accept"):
		choose(front)
