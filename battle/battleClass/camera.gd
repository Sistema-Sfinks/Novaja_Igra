extends Camera3D

const maxDistance:float = 3
const DRAWAMT:float = 0.35
const SWEIGHAMT:float = 0.25
const SWEIGHSPEED:float = 5
const STEPBACK:Vector3 = Vector3(0, 0, 20)
const LIFT:float = 2
const PITCHDEGREE:float = -7
const TURNDOT:float = -0.3
const MOVETIME:float = 0.3 ##클수록 천천히 감. 한 칸은 이 값의 세 배쯤 걸림
const TURNTIME:float = 0.3 ##클수록 천천히 돎
const MAXSPEED:float = 45 ##1초에 가는 최대 거리. 먼 칸으로 갈 때 휙 지나가지 않게
const MAXTURN:float = 5 ##1초에 도는 최대 각도(라디안). 뒤돌 때 휙 돌지 않게
const SWAYSPEED:float = 9.25 ##마우스를 따라 살짝 움직이는 빠르기
const NEAR:float = 11 ##15면 화면 가장자리의 벽이 잘려 빈 띠가 생김

var receivedPosition:Vector3 = Vector3.ZERO
var targetPosition:Vector3 = Vector3.ZERO
var originalPosition:Vector3 = Vector3.ZERO
var noise:FastNoiseLite = FastNoiseLite.new()
var sweighTime:float = 0
var pivot:Vector3 = Vector3.ZERO ##지금 화면의 가운데가 있는 자리. receivedPosition까지 route를 따라감
var route:Array[layerClass] ##앞으로 지날 레이어. 마지막이 도착할 곳
var edge:Array[layerClass] ##지금 있는 길의 양 끝
var trail:Array[layerClass] ##이번에 지나온 길까지 모두. 배치도가 그림
var speed:float = 0
var yaw:float = 0
var turnSpeed:float = 0
var sway:Vector3 = Vector3.ZERO
var originalBasis:Basis = basis

func _ready()->void:
	near = NEAR
	faceCameraClass.camera = self
	noise.seed = Global.Random.randf()
	noise.noise_type = FastNoiseLite.TYPE_PERLIN # 부드러운 곡선
	noise.frequency = 0.02 # 완만한 파형 유지

func getGoal()->Transform3D: ##다 움직이고 나면 있을 자리와 방향. 휠은 이것을 기준으로 고름
	return Transform3D(originalBasis * Basis(Vector3.RIGHT, deg_to_rad(PITCHDEGREE)), receivedPosition + originalBasis*STEPBACK + Vector3(0, LIFT, 0))

func isMoving()->bool: ##눈으로 보기에 아직 움직이는 중인가
	return measure(route) > 0.5 or absf(angle_difference(yaw, getYawOf(originalBasis))) > 0.05

func getYawOf(Rb:Basis)->float:
	return atan2(Rb.z.x, Rb.z.z)

func travel(Rto:layerClass)->void: ##벽을 가로지르지 않고 통로를 따라감. 처음 한 번은 바로 그 자리에서 시작
	receivedPosition = Rto.position
	if edge.is_empty():
		pivot = Rto.position
		edge = [Rto, Rto]
		return
	var heading:Vector3 = Vector3.ZERO if route.is_empty() else pivot.direction_to(route[0].position)
	var best:Array[layerClass] = [Rto] ##길이 이어지지 않으면 곧장
	var least:float = INF
	for i in edge: ##가는 중에 바꾸면 양 끝 가운데 가까운 쪽으로 돌아서 감
		var way:Array[layerClass] = findWay(i, Rto)
		if not way.is_empty() and measure(way) < least:
			least = measure(way)
			best = way
	if route.is_empty() or best[0] != route[0]:
		if heading.dot(pivot.direction_to(best[0].position)) <= 0: ##되돌아감
			speed = 0
		trail = [edge[0] if edge[0] != best[0] else edge[1]]
	else:
		trail = trail.slice(0, trail.size() - route.size())
	trail.append_array(best)
	route = best

func findWay(Rfrom:layerClass, Rto:layerClass)->Array[layerClass]:
	var way:Array[layerClass] = [Rfrom]
	while way[-1] != Rto:
		if not way[-1].firstSteps.has(Rto):
			return []
		way.append(way[-1].firstSteps[Rto])
	return way

func measure(Rway:Array[layerClass])->float: ##지금 자리에서 길 끝까지의 거리
	var sum:float = 0
	var last:Vector3 = pivot
	for i in Rway:
		sum += last.distance_to(i.position)
		last = i.position
	return sum

func advance(Rlength:float)->void:
	while not route.is_empty():
		var left:float = pivot.distance_to(route[0].position)
		if Rlength < left - 0.01:
			pivot = pivot.move_toward(route[0].position, Rlength)
			return
		Rlength -= left
		pivot = route[0].position
		edge = [route[0], route[1] if route.size() > 1 else route[0]]
		route.pop_front()

##출발과 도착이 모두 부드러운 움직임. 남은 양과 속도를 받아 [새로 남은 양, 새 속도]를 줌. 화면 주사율과 상관없음
static func glide(Rleft:float, Rspeed:float, Rtime:float, Rdelta:float, Rmax:float = INF)->Array[float]:
	var omega:float = 2 / Rtime
	var near:float = minf(Rleft, Rmax * Rtime) if Rleft > 0 else maxf(Rleft, -Rmax * Rtime)
	var decay:float = exp(-omega * Rdelta)
	var pull:float = (-Rspeed + omega * near) * Rdelta
	return [Rleft - near + (near + pull) * decay, (Rspeed + omega * pull) * decay]
	
func setOrientation(Rb:Basis, Rwish:Vector3 = Vector3.ZERO)->void: ##Rwish는 보고 싶은 쪽. 안 주면 지금 보는 쪽
	var wish:Vector3 = Rwish if Rwish != Vector3.ZERO else -originalBasis.z
	wish.y = 0
	#if basis.z.dot(Rb.z) >= 0: ##옛 조건
	if wish.normalized().dot(-Rb.z) >= TURNDOT: ##90도 갈래에서는 0 근처라 부호만 보면 온 길을 되돌아봄
		originalBasis = Rb
	else:
		originalBasis = Rb
		originalBasis.z *= -1
		originalBasis.x *= -1

	
func adjustDrawPosition()->void:
	var res:Vector2i = GraphicManager.resolution
	var mouse:Vector2 = get_viewport().get_mouse_position().clamp(Vector2.ZERO,res) 
	var center:Vector2 = res / 2
	#var centerAndNormal:Vector2 = (mouse - center).normalized()
	#var centerAndNormal:Vector2 = Utils.expNormalizeSquareV2(mouse - center, 2.0)
	var centered:Vector2 = (mouse - center) / center
	var centerAndNormal:Vector2 = centered * centered.length()
	var converted:Vector3 = Vector3(centerAndNormal.x, -centerAndNormal.y, 0)
	targetPosition = basis * converted * DRAWAMT
	
#func randomOffsetVector()->Vector3:
	#var randval:float = Global.Random.randf_range(0, maxDistance)
	
func flip()->void:
	originalBasis.z *= -1
	originalBasis.x *= -1
	
	
	
func _process(delta):
	var left:float = measure(route)
	var moved:Array[float] = glide(left, speed, MOVETIME, delta, MAXSPEED)
	speed = moved[1]
	advance(left - moved[0] if moved[0] > 0.05 else left)
	if route.is_empty():
		speed = 0
	var turn:Array[float] = glide(angle_difference(yaw, getYawOf(originalBasis)), turnSpeed, TURNTIME, delta, MAXTURN)
	yaw = getYawOf(originalBasis) - turn[0]
	turnSpeed = turn[1]
	basis = Basis(Vector3.UP, yaw) * Basis(Vector3.RIGHT, deg_to_rad(PITCHDEGREE))
	originalPosition = pivot + Basis(Vector3.UP, yaw)*STEPBACK
	originalPosition.y += LIFT
	adjustDrawPosition()
	sway += (targetPosition - sway) * (1 - exp(-SWAYSPEED * delta))
	position = originalPosition + sway
	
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
