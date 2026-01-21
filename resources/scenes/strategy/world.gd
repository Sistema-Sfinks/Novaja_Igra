extends Node2D

var provinces := []
var selected = 0
var mapwidth
var mapheight

@onready var provWindow = $CanvasLayer/VBoxContainer/worldField/provwindow

# Called when the node enters the scene tree for the first time.
func _ready():
	provWindow.world = self
	
	
	
	var provlist = JSON.parse_string(FileAccess.get_file_as_string("res://resources/states/provinces/provlist.json"))
	var provcount = provlist.provcount
	
	var count = provcount
	var provmap : Image = load("res://resources/states/provinces/provmap.bmp").get_image()
	mapwidth = provmap.get_width()
	mapheight = provmap.get_height()	
	$worldcamera.mapwidth = mapwidth
	$worldcamera.mapheight = mapheight
	
	var re = preload("res://resources/scenes/strategy/province.tscn")
	while (count > 0): #소프트코딩된 텍스트파일에서 읽어와서 프로빈스 갯수만큼 돌려야함
		provinces.push_back(re.instantiate())
		var cursor = provinces.size() - 1
		add_child(provinces[cursor])
		provinces[cursor].position.x = 0
		provinces[cursor].position.y = 0
		var prov = JSON.parse_string(FileAccess.get_file_as_string("res://resources/states/provinces/" + provlist.provinces[cursor] + ".json"))
		provinces[cursor].setname(prov.name)
		provinces[cursor].setnumber(cursor)
		provinces[cursor].setposition(prov.position.x[0], prov.position.x[1], prov.position.y[0], prov.position.y[1])
		
		##좌표와 색상 보고 잘라서 텍스쳐 넣기 
		##var tex : Image = load("res://states/provinces/forvisualtest.png").get_image() ##테스트용
		var tex : Image = load("res://resources/states/provinces/provcanvas.png").get_image()
		for i in range(prov.position.y[0], prov.position.y[1]):
			for j in range(prov.position.x[0], prov.position.x[1]):
				var pixel := provmap.get_pixel(j, i)
				#pixel.r == prov.color.r && pixel.g == prov.color.g && pixel.b == prov.color.b
				if (pixel.r8 == prov.color.r && pixel.g8 == prov.color.g && pixel.b8 == prov.color.b):
					## 색깔 디버깅용 ##tex.set_pixel(j, i, Color(prov.color.r, prov.color.g, prov.color.b, 255))
					tex.set_pixel(j, i, Color(255, 255, 255, 255))
		provinces[cursor].settex(tex)
		count -= 1
	
	
	##국가 읽고 만들기
	var countries = JSON.parse_string(FileAccess.get_file_as_string("res://resources/states/countries/countryList.json"))

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta):
	pass

func setselected(prov):
	selected = prov
	provWindow.showwindow()

func _on_buttonfortest_1_pressed():
	provinces[selected].position.x += 100


func _on_buttonfortest_2_pressed():
	provinces[selected].position.x -= 100
	
