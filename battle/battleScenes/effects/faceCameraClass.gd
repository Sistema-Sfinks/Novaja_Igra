extends Object
class_name faceCameraClass ##종이 그림을 카메라 쪽으로 돌려 세움. 90도 꺾인 갈래에서 옆으로 서서 안 보이는 것을 막음

static var camera:Camera3D = null ##전투 카메라. camera.gd가 넣음. 병력은 다른 viewport에 있어서 get_camera_3d로는 못 찾음

static var watching:layerClass = null ##지금 보는 레이어. subViewportAssembly가 넣음

static func getLook()->Vector3: ##화면에서 카메라로 오는 쪽
	if not is_instance_valid(camera):
		return Vector3.ZERO
	var look:Vector3 = camera.global_basis.z
	look.y = 0
	return look.normalized()

##뒷면(+z)이 카메라를 보게 하는 각도. Rfront면 앞면이 보게. 부모를 기준으로 한 값
static func getYaw(Rnode:Node3D, Rlook:Vector3, Rfront:bool)->float:
	var parentZ:Vector3 = Rnode.get_parent().global_basis.z
	return atan2(Rlook.x, Rlook.z) - atan2(parentZ.x, parentZ.z) + (PI if Rfront else 0.0)

##지금 보는 레이어에서 곧은 길로 이어져 있나
static func canSee(Rlayer:layerClass)->bool:
	if not is_instance_valid(camera) or watching == null or not is_instance_valid(watching):
		return true
	return watching.straights.get(Rlayer, true)
