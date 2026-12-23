extends Camera3D

const maxDistance:float = 3
const DRAWAMT:float = 0.35
const SWEIGHAMT:float = 0.25
const SWEIGHSPEED:float = 5
const STEPBACK:Vector3 = Vector3(0, 0, 20)
const LIFT:float = 2
const PITCHDEGREE:float = -7
const TURNDOT:float = -0.3
const NEAR:float = 11 ##15면 화면 가장자리의 벽이 잘려 빈 띠가 생김

var receivedPosition:Vector3 = Vector3.ZERO
var targetPosition:Vector3 = Vector3.ZERO
var originalPosition:Vector3 = Vector3.ZERO
var noise:FastNoiseLite = FastNoiseLite.new()
var sweighTime:float = 0
var originalBasis:Basis = basis

func _ready()->void:
	near = NEAR
	faceCameraClass.camera = self
	noise.seed = Global.Random.randf()
	noise.noise_type = FastNoiseLite.TYPE_PERLIN # 부드러운 곡선
	noise.frequency = 0.02 # 완만한 파형 유지

func getLag()->Vector3: ##멈출 자리까지 남은 거리. 천천히 따라가므로 빨리 움직이면 크다
	return receivedPosition + originalBasis*STEPBACK + Vector3(0, LIFT, 0) - position

func setReceivedPosition(Rvec:Vector3)->void:
	receivedPosition = Rvec
	
func setOrientation(Rb:Basis, Rwish:Vector3 = Vector3.ZERO)->void: ##Rwish는 보고 싶은 쪽. 안 주면 지금 보는 쪽
	var wish:Vector3 = Rwish if Rwish != Vector3.ZERO else -originalBasis.z
	wish.y = 0
	#if basis.z.dot(Rb.z) >= 0: ##옛 조건
	if wish.normalized().dot(-Rb.z) >= TURNDOT: ##90도 갈래에서는 0 근처라 부호만 보면 온 길을 되돌아봄
		basis = Rb
	else:
		basis = Rb
		basis.z *= -1
		basis.x *= -1
	originalBasis = basis
	rotate_object_local(Vector3.RIGHT, deg_to_rad(PITCHDEGREE))

	
func adjustDrawPosition()->void:
	var res:Vector2i = GraphicManager.resolution
	var mouse:Vector2 = get_viewport().get_mouse_position().clamp(Vector2.ZERO,res) 
	var center:Vector2 = res / 2
	#var centerAndNormal:Vector2 = (mouse - center).normalized()
	#var centerAndNormal:Vector2 = Utils.expNormalizeSquareV2(mouse - center, 2.0)
	var centered:Vector2 = (mouse - center) / center
	var centerAndNormal:Vector2 = centered * centered.length()
	var converted:Vector3 = Vector3(centerAndNormal.x, -centerAndNormal.y, 0)
	targetPosition += basis * converted * DRAWAMT
	
#func randomOffsetVector()->Vector3:
	#var randval:float = Global.Random.randf_range(0, maxDistance)
	
func flip()->void:
	basis.y = originalBasis.y
	basis.z = originalBasis.z * -1
	basis.x = originalBasis.x * -1
	originalBasis.z *= -1
	originalBasis.x *= -1
	originalPosition = receivedPosition + originalBasis*STEPBACK
	rotate_object_local(Vector3.RIGHT, deg_to_rad(PITCHDEGREE))
	
	
	
func _process(delta):
	originalPosition = receivedPosition + originalBasis*STEPBACK
	originalPosition.y += LIFT
	targetPosition = originalPosition
	adjustDrawPosition()
	var amt:Vector3 = targetPosition - position
	position += amt / 7
	
	sweighTime += delta * SWEIGHSPEED
	var newx:float = noise.get_noise_1d(sweighTime)*SWEIGHAMT
	var newy:float = noise.get_noise_1d(sweighTime+1972)*SWEIGHAMT
	h_offset = newx
	v_offset = newy

	

	
	
func getZXMouseDegree()->float:
	var mousePos:Vector2 = get_viewport().get_mouse_position()
	var rayOrient:Vector3 = project_ray_normal(mousePos)
	var localOriet:Vector3 = basis.inverse() * rayOrient
	var angleRad:float = atan2(localOriet.x, -localOriet.z)
	return rad_to_deg(angleRad)
