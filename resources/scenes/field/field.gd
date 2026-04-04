extends Control
var actualFieldResolution:Vector2i
var fieldName = "tutorial" #이걸 가지고 field를 지정하는 json파일 찾아 불러옴
const layerUid = "uid://32hdu4rkxqsd"
const testObjectUID = "uid://bgby328psu2im"
const testObjectContainerUID = "uid://hpn7trn8vbkt"
var layers:Array[MarginContainer] = []
@onready var actualField = $actualField
var scroll:int = 0
var turn:int = 0

func updateFieldResolution():
	actualFieldResolution.y = size.y
	actualFieldResolution.x = size.x

func _ready():
	#actualFieldResolution.y = 1920 * 0.8
	#actualFieldResolution.x = 1080 * 0.8
	updateFieldResolution()
	loadField()
	scrolled()
	
func loadField():
	##원래 fieldName 기준으로 json 불러옴
	var layerScene = preload(layerUid)
	var i:int = 0
	while (i < 10):
		layers.append(layerScene.instantiate())
		#layers[layers.back()].field = self #invalid access 떠서 간접접근으로(아랫줄) 바꿔봄 <- array.back()이 인덱스가 아니라 요소 그 자체를 반환해서 그런거였음;;k
		layers.back().setField(self)
		#layers[layers.back()].sortOrder = layers.back()
		layers.back().setSortOrder(layers.size() - 1)
		layers.back().z_index = (layers.size() - 1) * -1
		layers.back().layerName = "생성된 이름의 플레이스홀더" ##이것도 원래는 json에서 불러온 이름넣음
		actualField.add_child(layers.back())
		if (i == 1): #디버그용
			layers.back().get_node("line/TextureRect").texture = preload("uid://nvivsiq14fj1")
			layers.back().get_node("line/TextureRect2").texture = preload("uid://nvivsiq14fj1")
		layers.back().addObject(testObjectContainerUID, 2)
		i += 1
	
func labelPopup():
	pass
	
func scrolled():
	var i:int = 0
	while (i < layers.size()):
		layers[i].updateState()
		i += 1
	labelPopup() #라벨에 지금 포커스된 레이어 이름 표시
	
func getInputWheel():
	var isScrolled:bool= false
	if Input.is_action_just_released("key_MW_up"):
		isScrolled = true
		print("스크롤 +")
		scroll += 1
	elif Input.is_action_just_released("key_MW_down"):
		isScrolled = true
		print("스크롤 -")
		scroll -= 1
	if (isScrolled):
		scrolled()

func _process(delta):
	updateFieldResolution()
	getInputWheel()
