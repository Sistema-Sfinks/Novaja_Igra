extends Node3D
class_name coverGaugeClass ##병력 옆의 숫자 두 줄. 엄폐도(다음 턴에 오를지 내릴지까지)와 체력

const LEFT:float = -1.75 ##병력 왼쪽. 오른쪽은 배치도에 가림
const COVERY:float = 3.5
const HPY:float = 2.85
const COVERSIZE:int = 56
const HPSIZE:int = 42
const PIXEL:float = 0.0125
const NORMAL:Color = Color8(236, 234, 222)
const LOW:Color = Color8(255, 160, 104) ##두 칸 이하이거나 측면을 내줬을 때
const HP:Color = Color8(226, 58, 40)

var vojnik:vojnikClass
var coverLabel:Label3D
var hpLabel:Label3D

func setup(Rvojnik:vojnikClass)->void:
	vojnik = Rvojnik
	coverLabel = addLabel(COVERY, COVERSIZE)
	hpLabel = addLabel(HPY, HPSIZE)

func addLabel(Rheight:float, Rsize:int)->Label3D:
	var label:Label3D = Label3D.new()
	label.font = battleHudClass.HANGUL
	label.font_size = Rsize
	label.outline_size = 14
	label.outline_modulate = Color(0.03, 0.03, 0.03, 0.95)
	label.pixel_size = PIXEL
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	label.position = Vector3(LEFT, Rheight, 0)
	label.no_depth_test = true ##엄폐물에 가리지 않게
	label.render_priority = 11
	label.outline_render_priority = 10
	add_child(label)
	return label

func _process(_delta:float)->void:
	visible = not vojnik.rides and faceCameraClass.canSee(vojnik.getLayer()) ##다른 통로의 것이 벽을 뚫고 보이지 않게
	var look:Vector3 = faceCameraClass.getLook()
	if look != Vector3.ZERO:
		rotation.y = faceCameraClass.getYaw(self, look, false) ##어디서 봐도 병력의 왼쪽에
	hpLabel.text = "체력 %d" % vojnik.hp
	hpLabel.modulate = LOW if vojnik.hp <= 2 else NORMAL
	coverLabel.text = getCoverText(vojnik)
	coverLabel.modulate = LOW if isExposed(vojnik) else NORMAL

static func isExposed(Rvojnik:vojnikClass)->bool:
	return Rvojnik.coverGauge <= 2 or Rvojnik.isFlanked()

static func getCoverText(Rvojnik:vojnikClass)->String: ##화살표는 턴이 끝날 때 바뀌는 쪽
	if Rvojnik.isFlanked():
		return "측면 노출"
	var arrow:String = ""
	if Rvojnik.isGaugeGrowing() and Rvojnik.coverGauge < vojnikClass.GAUGEMAX:
		arrow = "↑"
	elif not Rvojnik.isGaugeGrowing() and Rvojnik.coverGauge > 0:
		arrow = "↓"
	return "엄폐 %d%s" % [Rvojnik.coverGauge, arrow]
