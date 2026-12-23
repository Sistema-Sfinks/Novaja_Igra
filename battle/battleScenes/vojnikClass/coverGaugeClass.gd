extends Node3D
class_name coverGaugeClass ##병력 옆에 서는 엄폐도 다섯 칸(다음에 바뀔 칸이 깜빡임)과 그 옆의 체력 칸

const CELLSIZE:Vector2 = Vector2(0.62, 0.3) ##눈금 하나. 3D 길이
const HPSIZE:Vector2 = Vector2(0.18, 0.3)
const CELLGAP:float = 0.42
const LEFT:float = -1.75 ##병력 왼쪽. 오른쪽은 배치도에 가림
const BOTTOM:float = 1.7
const FULL:Color = Color8(213, 219, 208) ##МК-52 흰 단추
const LOW:Color = Color8(236, 104, 62) ##두 칸 이하. МК-52 빨간 단추
const HP:Color = Color8(226, 58, 40)
const DIM:Color = Color8(90, 96, 90)
const EMPTY:Color = Color(0.1, 0.1, 0.09, 0.75)
const FLANKED:Color = Color(0.42, 0.41, 0.38, 0.75)

var vojnik:vojnikClass
var cells:Array[Sprite3D]
var hpCells:Array[Sprite3D]
var time:float = 0

func setup(Rvojnik:vojnikClass)->void:
	vojnik = Rvojnik
	var image:Image = Image.create(8, 8, false, Image.FORMAT_RGBA8)
	image.fill(Color.WHITE)
	var texture:ImageTexture = ImageTexture.create_from_image(image)
	for i in vojnikClass.GAUGEMAX:
		cells.append(addCell(texture, Vector3(LEFT, BOTTOM + CELLGAP * i, 0), CELLSIZE))
	for i in vojnik.maxHp:
		hpCells.append(addCell(texture, Vector3(LEFT - 0.55, BOTTOM + CELLGAP * i, 0), HPSIZE))

func addCell(Rtexture:Texture2D, Rposition:Vector3, Rsize:Vector2)->Sprite3D:
	var cell:Sprite3D = Sprite3D.new()
	cell.texture = Rtexture
	cell.pixel_size = 1.0 / Rtexture.get_width()
	cell.scale = Vector3(Rsize.x, Rsize.y, 1)
	cell.no_depth_test = true ##엄폐물에 가리지 않게
	cell.render_priority = 10 ##투명한 그림끼리는 그리는 순서도 앞이어야 안 가림
	cell.position = Rposition
	add_child(cell)
	return cell

func _process(delta:float)->void:
	time += delta
	visible = faceCameraClass.canSee(vojnik.getLayer()) ##다른 통로의 것이 벽을 뚫고 보이지 않게
	var look:Vector3 = faceCameraClass.getLook()
	if look != Vector3.ZERO:
		rotation.y = faceCameraClass.getYaw(self, look, false) ##어디서 봐도 병력의 왼쪽에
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
		cells[next].modulate = cells[next].modulate.lerp(DIM, 0.5 + 0.5 * sin(time * 6.0))
