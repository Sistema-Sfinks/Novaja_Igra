extends Control
class_name battleHudClass ##전투 화면의 조작판. 그림은 hud 폴더(МК-52 사진 가공), 숫자와 배치도는 그때그때 그림

const RAISE:float = 90 ##전장 화면을 위로 올리는 만큼
const FOLDER:String = "res://battle/battleScenes/battleInterface/hud/"
const MAPGLASS:String = "map" ##배치도 유리. "mapNav"로 바꾸면 Су-27 항법 화면처럼 밝은 잿빛

##자리. 화면 1152x648 기준이고 그림은 두 배 크기
const BAR:Rect2 = Rect2(0, 486, 864, 162)
const MAP:Rect2 = Rect2(864, 372, 288, 276)
const GRAPH:Rect2 = Rect2(892, 408, 224, 208) ##유리 안에서 배치도를 그리는 곳
const ENDKEY:Rect2 = Rect2(645.5, 575.5, 192.5, 64)
const CAMERAKEY:Rect2 = Rect2(1024, 318, 128, 54)
const SUPPORTKEY:Rect2 = Rect2(927, 318, 97, 54) ##지원이 도착해야 보임
const PAUSEKEY:Rect2 = Rect2(0, 0, 114, 54)
const CARDS:Rect2 = Rect2(46, 512, 345, 118) ##큰 유리창 안. 병력 카드
const DIGITCENTERS:Array[float] = [512.1, 568.1] ##작은 창. 차례, 적
const DIGITSIZE:Vector2 = Vector2(33.6, 56)
const DIGITGAP:float = 20.2
const DIGITY:float = 601.8

const PRINT:Color = Color8(181, 169, 72) ##МК-52의 노란 인쇄. 안내 글씨
const HANGUL:Font = preload("res://assets/fonts/KCC-KP-CheonRiMa-Normal-KP-2011KPS.ttf")

var manager:battleManager
var message:String = "" ##가운데 판의 한 줄. 무전이나 안내
var goal:String = "" ##말이 없을 때 대신 보이는 지금 목표
var messageLeft:float = 0 ##0보다 크면 이만큼 뒤에 message를 지움
var tutorial:tutorialClass
var guide:hudGuideClass ##목표, 마우스를 올렸을 때의 설명
var assembly:subViewportAssembly
var cards:vojnikCardsClass
var minimapSpot:Control
var supportKey:TextureButton
var pauseKey:TextureButton
var lights:Control ##켜진 숫자. 유리에 빛을 더하는 방식으로 겹침
var digits:Texture2D

func setup(Rinterface:battleInterface, Rmanager:battleManager)->void:
	manager = Rmanager
	assembly = Rinterface.viewportAssembly
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	digits = getPiece("digits")
	addPanel(BAR, "bar")
	addPanel(MAP, MAPGLASS)
	cards = vojnikCardsClass.new()
	add_child(cards)
	fitTo(cards, CARDS)
	cards.setup(manager, assembly)
	lights = Control.new()
	lights.mouse_filter = Control.MOUSE_FILTER_IGNORE
	lights.material = CanvasItemMaterial.new()
	lights.material.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	lights.draw.connect(drawLights)
	add_child(lights)
	minimapSpot = Control.new()
	minimapSpot.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(minimapSpot)
	fitTo(minimapSpot, GRAPH)
	addKey(ENDKEY, "endKey", Rinterface._on_roll_turn_button_button_down)
	addKey(CAMERAKEY, "cameraKey", Rinterface.viewportAssembly.camera.flip)
	supportKey = addKey(SUPPORTKEY, "supportKey", callSupport)
	pauseKey = addKey(PAUSEKEY, "pauseKey", Rinterface._on_exit_pressed)
	guide = hudGuideClass.new()
	add_child(guide)
	guide.setup(self)
	tutorial = tutorialClass.new()
	add_child(tutorial) ##맨 위에
	tutorial.setup(self)

func cover(Rscreen:Control)->void: ##조작판 위를 덮는 화면. Pause와 튜토리얼은 그 위에 남음
	add_child(Rscreen)
	move_child(Rscreen, pauseKey.get_index())

func say(Rtext:String, Rseconds:float)->void:
	message = Rtext
	soundClass.play("radio")
	messageLeft = Rseconds

func getPiece(Rname:String)->Texture2D:
	return load(FOLDER + Rname + ".png")

func fitTo(Rcontrol:Control, Rrect:Rect2)->void:
	Rcontrol.position = Rrect.position
	Rcontrol.size = Rrect.size

func addPanel(Rrect:Rect2, Rname:String)->void:
	var panel:TextureRect = TextureRect.new()
	panel.texture = getPiece(Rname)
	panel.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	panel.mouse_filter = Control.MOUSE_FILTER_STOP ##판 뒤의 전장이 눌리지 않게
	add_child(panel)
	fitTo(panel, Rrect)

func addKey(Rrect:Rect2, Rname:String, Raction:Callable)->TextureButton: ##눌린 그림은 이름 뒤에 Down
	var key:TextureButton = TextureButton.new()
	key.texture_normal = getPiece(Rname)
	key.texture_pressed = getPiece(Rname + "Down")
	key.ignore_texture_size = true
	key.stretch_mode = TextureButton.STRETCH_SCALE
	key.focus_mode = Control.FOCUS_NONE
	key.pressed.connect(Raction)
	key.button_down.connect(soundClass.play.bind("key"))
	add_child(key)
	fitTo(key, Rrect)
	return key

func callSupport()->void:
	manager.support.toggleAim()

func refreshSupport()->void:
	var support:supportClass = manager.support
	supportKey.visible = manager.pack != null and support != null and support.available
	if supportKey.visible:
		supportKey.disabled = not support.isReady()
		supportKey.modulate = Color(0.45, 0.45, 0.45) if supportKey.disabled else Color.WHITE

func getLine()->String: ##가운데 판에 지금 보일 한 줄. 급한 것부터
	if manager.support.aiming:
		return "쏠 곳을 고르세요. 아군도 맞습니다"
	if manager.getNearGrenade() != null:
		return "수류탄! 차례를 넘기면 터집니다"
	if message != "":
		return message
	if manager.support.target != null:
		return "차례를 넘기면 BTR이 쏩니다"
	return getHint()

func getHint()->String: ##지금 할 일
	if manager.phase == battleManager.phases.ENEMY:
		return "적의 차례입니다"
	if isAllDone():
		return "모두 움직였습니다. 차례를 넘기세요"
	if manager.selected == null:
		return "움직일 사람을 누르세요"
	if manager.selected.acted:
		return "불이 켜진 다른 사람을 누르세요"
	return "파란 곳으로 가거나 빨간 적을 쏘세요"

func isAllDone()->bool:
	return manager.playerFaction.vojniks.all(func(i): return i.acted)

func _process(delta:float)->void:
	if messageLeft > 0:
		messageLeft -= delta
		if messageLeft <= 0:
			message = ""
	refreshSupport()
	lights.queue_redraw()

func drawLights()->void:
	if manager == null or manager.pack == null:
		return
	var enemies:int = 0
	for i in manager.getEnemyFactions():
		enemies += i.vojniks.size()
	var counts:Array[int] = [manager.turnCount, enemies] ##아군 수는 카드가 보여 줌
	cards.drawLamps(lights, digits)
	for i in counts.size():
		var text:String = str(mini(counts[i], 99)).lpad(2)
		for j in 2:
			if text[j] == " ": ##앞자리가 비면 꺼진 채로
				continue
			var center:Vector2 = Vector2(DIGITCENTERS[i] + DIGITGAP * (j - 0.5), DIGITY)
			var sheetSize:Vector2 = Vector2(digits.get_width() / 10.0, digits.get_height())
			lights.draw_texture_rect_region(digits, Rect2(center - DIGITSIZE / 2, DIGITSIZE), Rect2(Vector2(sheetSize.x * int(text[j]), 0), sheetSize))
	var line:String = getLine()
	lights.draw_string(HANGUL, Vector2(474, 540), line, HORIZONTAL_ALIGNMENT_LEFT, 360, 18, PRINT)
