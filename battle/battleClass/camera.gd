extends Camera3D

const maxDistance:float = 3
const DRAWAMT:float = 0.35
const SWEIGHAMT:float = 0.25
const SWEIGHSPEED:float = 5
const STEPBACK:Vector3 = Vector3(0, 0, 20)
const LIFT:float = 2
const PITCHDEGREE:float = -7
const TURNDOT:float = -0.3
const MOVETIME:float = 0.1 ##클수록 천천히 감. 누르자마자 가장 빠르고 갈수록 느려짐. 90%까지 이 값의 2.3배
const TURNTIME:float = 0.1 ##클수록 천천히 돎
const MAXSPEED:float = 130 ##1초에 가는 최대 거리. 먼 칸으로 갈 때 휙 지나가지 않게
const MAXTURN:float = 10 ##1초에 도는 최대 각도(라디안). 뒤돌 때 휙 돌지 않게
const HOLDBACK:float = 0.3 ##꺾을 때 나중에 움직이는 쪽(몸이나 시선)의 처음 빠르기. 1이면 동시에 움직임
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
var yaw:float = 0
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
	forgetFreed()
	if edge.is_empty():
		pivot = Rto.position
		edge = [Rto, Rto]
		return
	var best:Array[layerClass] = [Rto] ##길이 이어지지 않으면 곧장
	var least:float = INF
	for i in edge: ##가는 중에 바꾸면 양 끝 가운데 가까운 쪽으로 돌아서 감
		var way:Array[layerClass] = findWay(i, Rto)
		if not way.is_empty() and measure(way) < least:
			least = measure(way)
			best = way
	if route.is_empty() or best[0] != route[0]:
		trail = [edge[0] if edge[0] != best[0] else edge[1]]
		if trail[0] == best[0]: ##칸에 서 있다가 출발함
			trail.clear()
	else:
		trail = trail.slice(0, trail.size() - route.size())
	trail.append_array(best)
	route = best

func forgetFreed()->void: ##전투가 끝나 칸이 지워졌으면 길도 잊음
	if not edge.is_empty() and not is_instance_valid(edge[0]):
		edge.clear()
		route.clear()
		trail.clear()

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

##이번 프레임에 갈 양. 누른 바로 다음 프레임부터 움직이고 도착할 때만 부드러움. 화면 주사율과 상관없음
static func approach(Rleft:float, Rtime:float, Rmax:float, Rdelta:float)->float:
	return clampf(Rleft * (1 - exp(-Rdelta / Rtime)), -Rmax * Rdelta, Rmax * Rdelta)

##꺾을 때의 순서. x는 몸, y는 시선의 빠르기(0~1). 옆 통로로 들어갈 때는 먼저 보고, 나올 때는 먼저 나감
func getPace(Rleft:float, Raway:float)->Vector2:
	if route.is_empty() or Raway < 0.05 or trail.size() < 2:
		return Vector2.ONE
	var last:float = trail[-2].position.distance_to(trail[-1].position)
	if last < 0.01:
		return Vector2.ONE
	var into:float = trail[-2].position.direction_to(trail[-1].position).dot(-originalBasis.z)
	if into > 0.7: ##도착해서 볼 쪽으로 감
		return Vector2(clampf(1 - Raway / (PI / 2), HOLDBACK, 1), 1)
	if absf(into) < 0.5: ##도착해서 볼 쪽과 직각으로 감
		return Vector2(1, clampf(1 - Rleft / last, HOLDBACK, 1))
	return Vector2.ONE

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
	forgetFreed()
	var left:float = measure(route)
	var away:float = angle_difference(yaw, getYawOf(originalBasis))
	var pace:Vector2 = getPace(left, absf(away))
	advance(left if left < 0.05 else approach(left, MOVETIME, MAXSPEED, delta) * pace.x)
	yaw += approach(away, TURNTIME, MAXTURN, delta) * pace.y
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
