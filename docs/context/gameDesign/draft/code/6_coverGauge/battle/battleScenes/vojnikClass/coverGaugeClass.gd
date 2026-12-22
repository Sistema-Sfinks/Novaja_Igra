extends Node3D
class_name coverGaugeClass ##병력 옆에 서는 엄폐도 다섯 칸. 다음에 바뀔 칸이 깜빡임

const CELLSIZE:Vector2i = Vector2i(24, 36)
const CELLGAP:float = 0.85
const FULL:Color = Color(0.45, 0.85, 0.45)
const LOW:Color = Color(0.95, 0.45, 0.3) ##두 칸 이하
const EMPTY:Color = Color(0.1, 0.1, 0.1, 0.6)
const FLANKED:Color = Color(0.5, 0.5, 0.5, 0.6)

var vojnik:vojnikClass
var cells:Array[Sprite3D]
var time:float = 0

func setup(Rvojnik:vojnikClass)->void:
	vojnik = Rvojnik
	var image:Image = Image.create(CELLSIZE.x, CELLSIZE.y, false, Image.FORMAT_RGBA8)
	image.fill(Color.WHITE)
	var texture:ImageTexture = ImageTexture.create_from_image(image)
	for i in vojnikClass.GAUGEMAX:
		var cell:Sprite3D = Sprite3D.new()
		cell.texture = texture
		cell.pixel_size = 0.02
		cell.no_depth_test = true ##엄폐물에 가리지 않게
		cell.position = Vector3(1.7, 0.6 + CELLGAP * i, 0)
		add_child(cell)
		cells.append(cell)

func _process(delta:float)->void:
	time += delta
	var gauge:int = vojnik.coverGauge
	var flanked:bool = vojnik.isFlanked()
	for i in cells.size():
		if flanked:
			cells[i].modulate = FLANKED
		elif i < gauge:
			cells[i].modulate = LOW if gauge <= 2 else FULL
		else:
			cells[i].modulate = EMPTY
	var next:int = gauge if vojnik.isGaugeGrowing() else gauge - 1
	if not flanked and next >= 0 and next < cells.size():
		cells[next].modulate = cells[next].modulate.lerp(Color.WHITE, 0.5 + 0.5 * sin(time * 6.0))
