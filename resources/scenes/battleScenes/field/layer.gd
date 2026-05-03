extends MarginContainer
var sortOrder:int = 0
var scroll:int = 0
var relativeOrder:int = 0
var field:Control #레이어 인스턴스 생성시 field객체에서 얘를 자신으로 지정
var layerName = "플레이스홀더"
var objects:Array[Node] = []
var ratio = 1
var line
func _ready():
	line = $line
	updateState()
	
func setField(Rfield):
	field = Rfield
func setSortOrder(RsortOrder):
	sortOrder = RsortOrder
func seekMarginRatio() -> float:
	var _ratio = 0
	_ratio += relativeOrder * 0.1
	return _ratio
func setMargin():
	ratio = seekMarginRatio()
	if (ratio > 1):
		hideSelf()
	else:
		var res:Vector2i = field.actualFieldResolution
		add_theme_constant_override("margin_top", res.y / 2 * ratio)
		add_theme_constant_override("margin_left", res.x / 2 * ratio)
		add_theme_constant_override("margin_bottom", res.y / 2 * ratio)
		add_theme_constant_override("margin_right", res.x / 2 * ratio)
func hideSelf():
	visible = false
func showSelf():
	visible = true
	
func updateState():
	scroll = field.scroll
	relativeOrder = sortOrder - scroll
	if (relativeOrder < 0 && visible == true):
		hideSelf()
	elif (relativeOrder >= 0 && visible == false):
		showSelf()
	if (visible != false):
		setMargin()
		for i in range(0, objects.size(), 1):
			objects[i].update()
		
func addObject(RobjectPath:String, Ramount:int):
	var objectScene = load(RobjectPath)
	for i in range(0, Ramount, 1):
		objects.append(objectScene.instantiate())
		objects.back().setLayer(self)
		line.add_child(objects.back())
		
func loadPackage():
	pass ##오브젝트 묶음 로드하는 코드 넣기
