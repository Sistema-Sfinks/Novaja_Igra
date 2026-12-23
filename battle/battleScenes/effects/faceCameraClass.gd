extends Object
class_name faceCameraClass ##종이 그림을 실제 각도대로 세우되, 옆으로 서서 사라지기 전에 멈춤

const MAXTILT:float = 50 ##도. 이보다 더 비껴 서지 않음
const NEARMARGIN:float = 2.5 ##비스듬한 그림의 절반 두께쯤
const SIDEFROM:float = 45 ##도. 이보다 비껴 보면 옆모습. 앞, 뒤, 왼쪽, 오른쪽이 90도씩 같음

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

##카메라 코앞이라 잘려 보이나. 이럴 때는 통째로 숨김
static func isTooNear(Rnode:Node3D)->bool:
	if not is_instance_valid(camera):
		return false
	return (camera.global_position - Rnode.global_position).dot(camera.global_basis.z) < camera.near + NEARMARGIN

##몸이 향한 쪽(월드). 종이의 앞면
static func getForward(Rnode:Node3D)->Vector3:
	if Rnode is visualizer and Rnode.aimWay != Vector3.ZERO:
		return Rnode.aimWay
	return -Rnode.get_parent().global_basis.z

##카메라 쪽에서 몸이 향한 쪽까지의 각도. 0이면 마주 봄, 180이면 등을 돌림
static func getTurn(Rnode:Node3D)->float:
	return rad_to_deg(getLook().signed_angle_to(getForward(Rnode), Vector3.UP))

##실제 각도를 MAXTILT까지만 따른 회전. 부모를 기준으로 한 값. RseenFront면 앞면이 보이게
static func getTiltedYaw(Rnode:Node3D, RseenFront:bool)->float:
	var turn:float = getTurn(Rnode)
	if not RseenFront: ##뒷면이 카메라에서 얼마나 돌아가 있나
		turn = wrapf(turn - 180, -180, 180)
	var normal:Vector3 = getLook().rotated(Vector3.UP, deg_to_rad(clampf(turn, -MAXTILT, MAXTILT)))
	return getYaw(Rnode, normal, RseenFront)

##지금 보는 레이어에서 곧은 길로 이어져 있나
static func canSee(Rlayer:layerClass)->bool:
	if not is_instance_valid(camera) or watching == null or not is_instance_valid(watching):
		return true
	return watching.straights.get(Rlayer, true)
