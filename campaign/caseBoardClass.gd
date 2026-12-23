extends Control ##캠페인 화면. 수사 보드 위의 사건 파일 셋. 앞 장을 깨야 다음 파일을 열 수 있음

@export var backButton:BaseButton
@export var resetButton:BaseButton
@export var oldThings:Array[Control]

const FILES:Array = [["제1장", "정유공장", "res://battle/battleClass/stage1.tscn", -3.0], ["제2장", "은신처", "res://battle/battleClass/stage2.tscn", 1.6], ["제3장", "비행장", "res://battle/battleClass/stage3.tscn", -1.2]]
const FOLDER:Vector2 = Vector2(230, 296)
const INK:Color = Color8(44, 36, 28)
const STAMP:Color = Color8(150, 34, 28)

var files:Array[TextureButton]
var stamps:Array[Label]
var thread:Control
var wasDone:bool = Global.stg3 ##3장을 이미 깬 채로 들어왔나

func _ready()->void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	for i in oldThings:
		i.visible = false
	menuKitClass.fill(self, "board")
	thread = Control.new()
	thread.mouse_filter = Control.MOUSE_FILTER_IGNORE
	for i in FILES.size():
		var file:TextureButton = TextureButton.new()
		file.texture_normal = menuKitClass.piece("folder")
		file.ignore_texture_size = true
		file.stretch_mode = TextureButton.STRETCH_SCALE
		file.size = FOLDER
		file.pivot_offset = FOLDER / 2
		file.position = Vector2(196 + 268 * i, 178 + 14 * (i % 2))
		file.rotation_degrees = FILES[i][3]
		file.pressed.connect(open.bind(i))
		file.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		file.mouse_entered.connect(func(): file.scale = Vector2.ONE * (1.04 if isOpen(i) else 1.0))
		file.mouse_exited.connect(func(): file.scale = Vector2.ONE)
		add_child(file)
		var photo:TextureRect = TextureRect.new()
		photo.texture = menuKitClass.piece("photo%d" % (i + 1))
		photo.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		photo.mouse_filter = Control.MOUSE_FILTER_IGNORE
		photo.position = Vector2(34, 22)
		photo.size = Vector2(134, 149)
		file.add_child(photo)
		menuKitClass.label(file, FILES[i][0], Vector2(34, 222), 19, INK)
		menuKitClass.label(file, FILES[i][1], Vector2(34, 243), 30, INK)
		var stamp:Label = menuKitClass.label(file, "", Vector2(74, 176), 27, STAMP)
		stamp.rotation_degrees = -9
		files.append(file)
		stamps.append(stamp)
	add_child(thread)
	thread.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	thread.draw.connect(drawThread)
	menuKitClass.plate(self, Vector2(46, 26), "뒤로", func(): backButton.pressed.emit(), 28)
	menuKitClass.plate(self, Vector2(952, 26), "진행 초기화", reset, 28)
	if OS.has_feature("editor"): ##편집기에서만. 이어지는 전투를 바로 시험
		var tests:Array = [["측면", "testBranch"], ["안채", "stage2b"], ["뒤채", "stage2c"], ["화물칸", "stage3b"]]
		for i in tests.size():
			menuKitClass.plate(self, Vector2(300 + 140 * i, 590), "시험 " + tests[i][0], startTest.bind(tests[i][1]), 20)
	refresh()

func startTest(Rname:String)->void:
	Global.startBattle(load("res://battle/battleClass/%s.tscn" % Rname).instantiate())

func _enter_tree()->void: ##전투에서 돌아올 때마다
	if not files.is_empty():
		refresh()
		if isDone(2) and not wasDone:
			showFinale.call_deferred()
		wasDone = isDone(2)

func showFinale()->void: ##마지막 장을 막 깨고 돌아왔을 때 한 번. 누르면 닫힘
	var page:ColorRect = ColorRect.new()
	page.color = Color(0.02, 0.02, 0.02, 0.0)
	add_child(page)
	page.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var lines:Array = [["사건 종결", 64, menuKitClass.PAPER, 285]]
	for i in lines:
		var line:Label = menuKitClass.label(page, i[0], Vector2(0, i[3]), i[1], i[2])
		line.size.x = 1152
		line.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	page.modulate.a = 0
	page.color.a = 0.94
	var tween:Tween = page.create_tween()
	tween.tween_interval(0.5)
	tween.tween_property(page, "modulate:a", 1.0, 0.9)
	tween.tween_callback(soundClass.play.bind("turn"))
	page.gui_input.connect(func(event): if event is InputEventMouseButton and event.pressed and page.modulate.a > 0.9: page.queue_free())

func reset()->void:
	resetButton.pressed.emit()
	wasDone = false
	refresh()

func isDone(Rindex:int)->bool:
	return [Global.stg1, Global.stg2, Global.stg3][Rindex]

func isOpen(Rindex:int)->bool:
	return Rindex == 0 or isDone(Rindex - 1)

func refresh()->void:
	for i in files.size():
		files[i].visible = isOpen(i) ##앞 장을 깨기 전에는 아예 안 보임
		stamps[i].text = "종결" if isDone(i) else ""
	if thread != null:
		thread.queue_redraw()

func open(Rindex:int)->void:
	if not isOpen(Rindex):
		return
	soundClass.play("key")
	Global.startBattle(load(FILES[Rindex][2]).instantiate())

func drawThread()->void: ##파일 사이를 잇는 붉은 실과 압정
	var pins:Array[Vector2] = []
	for i in files:
		if not i.visible:
			continue
		pins.append(i.position + Vector2(FOLDER.x / 2, 6))
	for i in range(1, pins.size()):
		var line:PackedVector2Array = []
		for j in 17:
			var t:float = j / 16.0
			line.append(pins[i - 1].lerp(pins[i], t) + Vector2(0, 26 * 4 * t * (1 - t)))
		thread.draw_polyline(line, Color8(132, 30, 26), 2.0, true)
	for i in pins:
		thread.draw_circle(i + Vector2(2, 3), 6, Color(0, 0, 0, 0.4))
		thread.draw_circle(i, 6, Color8(168, 42, 34))
