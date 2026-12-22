extends Node3D
class_name coverGaugeClass ##병력 옆에 서는 엄폐도 다섯 칸(다음에 바뀔 칸이 깜빡임)과 그 옆의 체력 칸

const CELLSIZE:Vector2i = Vector2i(24, 36)
const CELLGAP:float = 0.85
const BOTTOM:float = 1.6 ##첫 칸 높이. 더 낮추면 아래쪽 조작판에 묻힘
const FULL:Color = Color(0.45, 0.85, 0.45)
const LOW:Color = Color(0.95, 0.45, 0.3) ##두 칸 이하
const EMPTY:Color = Color(0.1, 0.1, 0.1, 0.6)
const FLANKED:Color = Color(0.5, 0.5, 0.5, 0.6)
const HP:Color = Color(0.8, 0.05, 0.1)
const HPSCALE:float = 0.6 ##체력 칸은 엄폐도 칸보다 작게

var vojnik:vojnikClass
var cells:Array[Sprite3D]
var hpCells:Array[Sprite3D]
var time:float = 0

func setup(Rvojnik:vojnikClass)->void:
	vojnik = Rvojnik
	var image:Image = Image.create(CELLSIZE.x, CELLSIZE.y, false, Image.FORMAT_RGBA8)
	image.fill(Color.WHITE)
	var texture:ImageTexture = ImageTexture.create_from_image(image)
	for i in vojnikClass.GAUGEMAX:
		cells.append(addCell(texture, Vector3(1.7, BOTTOM + CELLGAP * i, 0), 1.0))
	for i in vojnik.maxHp:
		hpCells.append(addCell(texture, Vector3(2.25, BOTTOM + CELLGAP * HPSCALE * i, 0), HPSCALE))

func addCell(Rtexture:Texture2D, Rposition:Vector3, Rscale:float)->Sprite3D:
	var cell:Sprite3D = Sprite3D.new()
	cell.texture = Rtexture
	cell.pixel_size = 0.02 * Rscale
	cell.no_depth_test = true ##엄폐물에 가리지 않게
	cell.render_priority = 10 ##투명한 그림끼리는 그리는 순서도 앞이어야 안 가림
	cell.position = Rposition
	add_child(cell)
	return cell

func _process(delta:float)->void:
	time += delta
	for i in hpCells.size():
		hpCells[i].modulate = HP if i < vojnik.hp else EMPTY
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
