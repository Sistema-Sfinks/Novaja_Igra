extends Control ##시작 화면. 원래 있던 단추(투명하게 남겨 둠)의 이벤트를 그대로 부름

@export var enterButton:BaseButton
@export var settingButton:BaseButton
@export var exitButton:BaseButton
@export var oldTitle:Control
@export var oldKeys:Control
@export var music:AudioStreamPlayer2D

func _ready()->void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	oldTitle.visible = false
	oldKeys.visible = false
	menuKitClass.fill(self, "street")
	var title:Label = menuKitClass.label(self, "ПРОСПЕКТ", Vector2(66, 58), 124, menuKitClass.PAPER, menuKitClass.GOST)
	title.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.55))
	title.add_theme_constant_override("outline_size", 10)
	var keys:Array = [["시작", enterButton], ["설정", settingButton], ["종료", exitButton]]
	for i in keys.size():
		var old:BaseButton = keys[i][1]
		menuKitClass.plate(self, Vector2(74, 400 + 62 * i), keys[i][0], func(): old.pressed.emit(), 40)
	var musicKey:Button = menuKitClass.plate(self, Vector2(872, 20), "음악 끄기", func(): pass, 26)
	musicKey.name = "musicKey"
	musicKey.pressed.connect(func():
		music.stream_paused = not music.stream_paused
		musicKey.text = "음악 켜기" if music.stream_paused else "음악 끄기")
