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
const TURNPANEL:Rect2 = Rect2(968, 12, 172, 36) ##오른쪽 위. 턴과 남은 적
const DIGITCENTERS:Array[float] = [1028, 1112] ##턴과 적의 숫자 가운데
const DIGITSIZE:Vector2 = Vector2(24, 40)
const DIGITGAP:float = 13.6
const DIGITY:float = 30
const STATUS:Vector2 = Vector2(480, 545) ##고른 병력의 상태를 쓰는 자리
const SUBTITLEY:float = 462 ##무전과 외침이 자막으로 나오는 높이

const PRINT:Color = Color8(181, 169, 72) ##МК-52의 노란 인쇄. 안내 글씨
const INK:Color = Color8(222, 221, 212) ##테에 인쇄된 흰 글씨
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
var prints:Control ##조작판에 인쇄한 글씨와 자막
var letterbox:letterboxClass ##전투 도중의 짧은 장면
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
	prints = Control.new()
	prints.mouse_filter = Control.MOUSE_FILTER_IGNORE
	prints.draw.connect(drawPrints)
	add_child(prints)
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
	letterbox = letterboxClass.new()
	add_child(letterbox)

func cover(Rscreen:Control)->void: ##조작판 위를 덮는 화면. Pause와 튜토리얼은 그 위에 남음
	add_child(Rscreen)
	move_child(Rscreen, pauseKey.get_index())

static var showSpeech:bool = false ##조작판 바로 위의 무전과 외침. 지금은 안 띄움. true로 바꾸면 다시 나옴

func say(Rtext:String, Rseconds:float)->void:
	if not showSpeech:
		return
	message = Rtext
	soundClass.play("radio")
	messageLeft = Rseconds

static func getBox(Rname:String, Rmargin:float)->StyleBoxTexture: ##실물 사진 조각을 늘려 쓰는 창이나 명판
	var box:StyleBoxTexture = StyleBoxTexture.new()
	box.texture = load(FOLDER + Rname + ".png")
	box.set_texture_margin_all(Rmargin)
	return box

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

func getUrgent()->String: ##목표 밑에 뜨는 붉은 글. 지금 꼭 해야 하는 것만
	if manager.isLocked():
		return ""
	if manager.support.aiming:
		return "제압사격을 요청할 창가의 칸을 배치도에서 지정한다"
	if isCleared():
		return "목표 지점으로 전진"
	return "전원 행동 완료" if isAllDone() else ""

func isCleared()->bool: ##적을 다 잡았고 나아갈 곳이 있나
	return not manager.destination.is_empty() and manager.getEnemyFactions().all(func(i): return i.checkEmpty())

func getHint()->String: ##지금 할 일
	if manager.phase == battleManager.phases.ENEMY:
		return "적 행동 중"
	if isAllDone():
		return "전원 행동 완료. 행동 종료를 누른다"
	if manager.selected == null:
		return "병력을 선택한다"
	if manager.selected.acted:
		return "행동을 마친 병력이다. 다른 병력을 선택한다"
	return "푸른 엄폐물로 이동하거나 붉은 적을 사격한다"

func isAllDone()->bool:
	return manager.playerFaction.vojniks.all(func(i): return i.acted)

func _process(delta:float)->void:
	if messageLeft > 0:
		messageLeft -= delta
		if messageLeft <= 0:
			message = ""
	refreshSupport()
	lights.queue_redraw()
	prints.queue_redraw()

func drawPrints()->void: ##턴 표시의 띠, 고른 병력, 무전
	prints.draw_rect(TURNPANEL, hudGuideClass.PAPER) ##오른쪽 위의 턴과 적. 숫자는 drawLights가 켬
	for i in 2:
		prints.draw_string(HANGUL, Vector2(DIGITCENTERS[i] - 44, TURNPANEL.get_center().y + 8), ["턴", "적"][i], HORIZONTAL_ALIGNMENT_LEFT, -1, hudGuideClass.GOALSIZE, INK)
	drawSelected()
	if message != "": ##무전. 상자 없이 자막으로
		var wide:float = HANGUL.get_string_size(message, HORIZONTAL_ALIGNMENT_LEFT, -1, 24).x
		var at:Vector2 = Vector2(432 - wide / 2, SUBTITLEY)
		prints.draw_string_outline(HANGUL, at, message, HORIZONTAL_ALIGNMENT_LEFT, -1, 24, 8, Color(0, 0, 0, 0.85))
		prints.draw_string(HANGUL, at, message, HORIZONTAL_ALIGNMENT_LEFT, -1, 24, INK)

func drawSelected()->void: ##고른 병력의 상태. 조작판 가운데
	if manager.pack == null:
		return
	var who:vojnikClass = manager.selected
	if who == null or not is_instance_valid(who):
		prints.draw_string(HANGUL, STATUS, "선택한 병력 없음", HORIZONTAL_ALIGNMENT_LEFT, -1, 20, INK * Color(1, 1, 1, 0.6))
		return
	var exposed:bool = coverGaugeClass.isExposed(who)
	var chance:float = 1.0 if who.isFlanked() else maxf(vojnikClass.MINCHANCE, 1.0 - float(who.coverGauge) / vojnikClass.GAUGEMAX)
	prints.draw_string(HANGUL, STATUS, who.title, HORIZONTAL_ALIGNMENT_LEFT, -1, 23, vojnikCardsClass.EDGE)
	prints.draw_string(HANGUL, STATUS + Vector2(96, 0), "행동 불가" if who.drives else "행동 종료" if who.acted else ("이동" if who.vehicle else ("사격" if who.rides else "이동 또는 사격")), HORIZONTAL_ALIGNMENT_LEFT, -1, 19, INK * Color(1, 1, 1, 0.75))
	if not who.isTarget():
		prints.draw_string(HANGUL, STATUS + Vector2(0, 32), "옆 차선, 앞 칸" if who.vehicle else "운전 중", HORIZONTAL_ALIGNMENT_LEFT, -1, 20, INK)
		return
	prints.draw_string(HANGUL, STATUS + Vector2(0, 32), "체력 %d / %d" % [who.hp, who.maxHp], HORIZONTAL_ALIGNMENT_LEFT, -1, 20, INK)
	prints.draw_string(HANGUL, STATUS + Vector2(0, 60), coverGaugeClass.getCoverText(who).replace("엄폐", "엄폐도"), HORIZONTAL_ALIGNMENT_LEFT, -1, 20, hudGuideClass.STRONG if exposed else INK)
	prints.draw_string(HANGUL, STATUS + Vector2(0, 86), "피격률 %d%%" % roundi(chance * 100), HORIZONTAL_ALIGNMENT_LEFT, -1, 20, hudGuideClass.STRONG if exposed else INK)

func drawLights()->void:
	if manager == null or manager.pack == null:
		return
	var enemies:int = 0
	for i in manager.getEnemyFactions():
		enemies += i.vojniks.size()
	var counts:Array[int] = [manager.turnCount, enemies] ##아군 수는 카드가 보여 줌
	for i in counts.size():
		var text:String = str(mini(counts[i], 99)).lpad(2)
		for j in 2:
			if text[j] == " ": ##앞자리가 비면 꺼진 채로
				continue
			var center:Vector2 = Vector2(DIGITCENTERS[i] + DIGITGAP * (j - 0.5), DIGITY)
			var sheetSize:Vector2 = Vector2(digits.get_width() / 10.0, digits.get_height())
			lights.draw_texture_rect_region(digits, Rect2(center - DIGITSIZE / 2, DIGITSIZE), Rect2(Vector2(sheetSize.x * int(text[j]), 0), sheetSize))
