extends Control
class_name cutSceneClass
@export var textBox:Control
@export var leftImage:Control ##임시로 이렇게 구현한거고 나중에 동적으로 바꿀거임 풀링도ㅓ 하고
@export var rightImage:Control
@export var BG:TextureRect
##@export var characters:Dictionary[String, cutSceneCharacterClass]
@export var bakedCutScene:Array[cutSceneScene]
var currentSceneNum = 0

func _gui_input(event: InputEvent) -> void:
	# 마우스 왼쪽 버튼이 눌렸을 때 감지
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
		print("컷신 클릭")
		if textBox.endPlay:
			rollCutScene()
		else: textBox.showFullLine()
		# 소모된 이벤트로 처리하여 뒤에 있는 다른 UI가 클릭되지 않도록 방지
		accept_event() 
		
func _process(delta: float) -> void:
	if Input.is_action_just_pressed("ui_accept"):
		rollCutScene()

func _ready():
	rightImage.setOrientation(true) ##임시
	
	#setCutScene(bakedCutScene[0])
	
##func loadCutScene():

func playCutScene()->void:
	if bakedCutScene.is_empty():
		endCutScene()
	else: setCutScene(bakedCutScene[0])
	
	
func endCutScene():
	GlobalEffectCanvasLayer.startFadeOut()
	call_deferred("queue_free")
	
func setCutScene(Rc:cutSceneScene):
	if Rc.speaker == null:
		if Rc.line.is_empty():
			textBox.hideSelf()
		else :
			textBox.setBox("", Rc.line, null)
	else:
		textBox.setBox(Rc.speaker.characterName, Rc.line, Rc.speaker.portrait)
	##if Rc.showingCharacter != null:
	for i in Rc.commands:
		if i.showingCharacter == null:
			setImage(null, i.side)
		else: setImage(i.showingCharacter.image, i.side)
		if i.BG != null:
			BG.crossFade(i.BG)
	
func rollCutScene():
	currentSceneNum += 1
	if currentSceneNum >= bakedCutScene.size():
		endCutScene()
	else:
		setCutScene(bakedCutScene[currentSceneNum])

func setImage(Rtex:Texture, side:bool):
	if (Rtex != null):
		if side:
			rightImage.setImage(Rtex)
			rightImage.popUp()	
		else:
			leftImage.setImage(Rtex)
			leftImage.popUp()
	else: 
		if side:
			rightImage.retract()
		else: leftImage.retract()
