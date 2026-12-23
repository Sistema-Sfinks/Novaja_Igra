extends Sprite3D
class_name skyClass ##활주로 스테이지의 먼 배경. 카메라를 따라다니며 화면을 채움. 앞뒤 어디를 봐도 같은 하늘

const FAR:float = 150
const HORIZON:float = 472.0 / 1296.0 ##그림 위에서 지평선까지

var oldFar:float = 0 ##실내는 멀리까지 안 그림. 활주로에서만 늘렸다가 되돌림

func _process(_delta:float)->void:
	var camera:Camera3D = faceCameraClass.camera
	if not is_instance_valid(camera):
		return
	if oldFar == 0:
		oldFar = camera.far
		camera.far = FAR + 20
	var tall:float = 2 * FAR * tan(deg_to_rad(camera.fov) / 2) * 1.3
	pixel_size = tall / texture.get_height()
	var front:Vector3 = -faceCameraClass.getLook()
	global_position = camera.global_position + front * FAR + Vector3(0, tall * (HORIZON - 0.5), 0) ##지평선이 눈높이에
	rotation.y = atan2(-front.x, -front.z)

func _exit_tree()->void:
	if oldFar > 0 and is_instance_valid(faceCameraClass.camera):
		faceCameraClass.camera.far = oldFar
