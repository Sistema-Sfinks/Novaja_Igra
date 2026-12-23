extends Node3D
class_name layerClass

@export var junctions:Array[layerClass]
var degrees:Dictionary[layerClass, float]
const STRAIGHTDOT:float = 0.8 ##이보다 덜 꺾이면 곧은 길로 침
var distances:Dictionary[layerClass, int] ##몇 칸 떨어졌나
var firstSteps:Dictionary[layerClass, layerClass] ##그리로 가려면 처음 밟을 이웃
var straights:Dictionary[layerClass, bool] ##거기까지 길이 곧은가
@onready var area:Area3D = $"%Area3D"

var covers:Array[coverClass]

func _ready()->void:
	add_to_group("G_Layer")
	measureDegrees()
	measureDistances()
	var childs:Array[Node] = get_children()
	for i in childs:
		if i is coverClass:
			covers.append(i)
	
	
func measureDegrees()->void:
	for i in junctions:
		degrees[i] = Utils.getZXDegree(self, i)
		
func measureDistances()->void:
	distances = {self: 0}
	firstSteps = {self: self}
	straights = {self: true}
	var prevs:Dictionary[layerClass, layerClass] = {}
	var queue:Array[layerClass] = [self]
	while not queue.is_empty():
		var now:layerClass = queue.pop_front()
		for next in now.junctions:
			if distances.has(next):
				continue
			distances[next] = distances[now] + 1
			prevs[next] = now
			queue.append(next)
			if now == self:
				firstSteps[next] = next
				straights[next] = true
			else:
				firstSteps[next] = firstSteps[now]
				var before:Vector3 = prevs[now].position.direction_to(now.position)
				var after:Vector3 = now.position.direction_to(next.position)
				straights[next] = straights[now] and before.dot(after) >= STRAIGHTDOT

func hasWindow()->bool:
	return get_children().any(func(i): return i is wallClass and i.hasWindow())

func getEmptyCover()->coverClass:
	for i in covers:
		if i.slot == null:
			return i
	return null

func enableArea()->void:
	area.collision_layer = 1<<7
func disableArea()->void:
	area.collision_layer = 1<<0
	
func getJunctionWith(Rdegree:float)->layerClass:
	var min:float = 999999
	var layerAtMin:layerClass = null
	for i in degrees:
		var val:float = rad_to_deg(angle_difference(deg_to_rad(degrees[i]),deg_to_rad(Rdegree)))
		if abs(val) < abs(min):
			min = val
			layerAtMin = i
	return layerAtMin

"""
@export var corridor:corridorClass
@export var layerName:String
@export var layerNum:int
##@export 
#@export var layerPos:float ##원래 거리재는 용으로 있는 건데, (화면상 보이는 거랑 실제 거리랑 다르게 구현할 필요가 있을 때 쓰게) 일단 안씀
var layerPos:float #복도 방향에 따라 vojnik에서 vector3 에서 뭘 꺼낼지 짜는게 애매해서 그냥 미리 계산해두는 변수
@export var covers:Array[coverClass]
@export var vojniks:Array[vojnikClass]
@export var junction:layerClass
##@export var coordinate:Vector2 실제xyz로 대체하기로 함

#func _ready():
	#pass
	#layerPos = position[corridor.orient]
	##adjustCovers()

func initialize():
	var newbasis:Basis = Basis.from_euler(corridor.orient * PI / 180.0)
	var front:Vector3 = -newbasis.x
	if (abs(front.x) == 1):
		layerPos = position.x
	elif (abs(front.y) == 1):
		layerPos = position.y
	elif (abs(front.z) == 1):
		layerPos = position.z
##### 일단 그냥 battleclass에서 일일히 위치 조정하기
func adjustCovers()->void:
	if (covers.size() <= 0): return
	#var gap = 1920 / covers.size()
	var gap:float = 20 / (covers.size() + 3)
	for i in covers.size(): ##미완성. 복도의 방향도 고려해야함
		covers[i].setPosition(gap * (i * 2 + 1) - 10, 0, 0)
####

func Layer_activateVojnikArea3DbyFaction(Rrange:float, dir:bool, Rfaction:factionClass)->void:
	if (Rrange <= 0):
		return
	else:
		for i in vojniks:
			i.Vojnik_activateVojnikArea3DbyFaction(Rfaction)
		var distance:float
		if (dir):
			if (corridor.layers.size() - 1 >= layerNum + 1):
				distance = position.distance_to(corridor.layers[layerNum + 1].position)
				corridor.layers[layerNum + 1].Layer_activateVojnikArea3DbyFaction(Rrange - distance, dir, Rfaction)
		else:
			if (0 <= layerNum - 1):
				distance = position.distance_to(corridor.layers[layerNum - 1].position)
				corridor.layers[layerNum - 1].Layer_activateVojnikArea3DbyFaction(Rrange - distance, dir, Rfaction)
func Layer_deactivateVojnikArea3DbyFaction(Rrange:float, dir:bool, Rfaction:factionClass)->void:
	if (Rrange <= 0):
		return
	else:
		for i in vojniks:
			i.Vojnik_deactivateVojnikArea3DbyFaction(Rfaction)
		var distance:float
		if (dir):
			if (corridor.layers.size() - 1 >= layerNum + 1):
				distance = position.distance_to(corridor.layers[layerNum + 1].position)
				corridor.layers[layerNum + 1].Layer_deactivateVojnikArea3DbyFaction(Rrange - distance, dir, Rfaction)
		else:
			if (0 <= layerNum - 1):
				distance = position.distance_to(corridor.layers[layerNum - 1].position)
				corridor.layers[layerNum - 1].Layer_deactivateVojnikArea3DbyFaction(Rrange - distance, dir, Rfaction)

func Layer_activateCoverArea3D(Rrange:float, dir:bool)->void:
	if (Rrange <= 0):
		return
	else:
		for i in covers:
			i.Cover_activateCoverArea3D()
		var distance:float
		if (dir):
			if (corridor.layers.size() - 1 >= layerNum + 1):
				distance = position.distance_to(corridor.layers[layerNum + 1].position)
				corridor.layers[layerNum + 1].Layer_activateCoverArea3D(Rrange - distance, dir)
		else:
			if (0 <= layerNum - 1):
				distance = position.distance_to(corridor.layers[layerNum - 1].position)
				corridor.layers[layerNum - 1].Layer_activateCoverArea3D(Rrange - distance, dir)
func Layer_deactivateCoverArea3D(Rrange:float, dir:bool)->void:
	if (Rrange <= 0):
		return
	else:
		for i in covers:
			i.Cover_deactivateCoverArea3D()
		var distance:float
		if (dir):
			if (corridor.layers.size() - 1 >= layerNum + 1):
				distance = position.distance_to(corridor.layers[layerNum + 1].position)
				corridor.layers[layerNum + 1].Layer_deactivateCoverArea3D(Rrange - distance, dir)
		else:
			if (0 <= layerNum - 1):
				distance = position.distance_to(corridor.layers[layerNum - 1].position)
				corridor.layers[layerNum - 1].Layer_deactivateCoverArea3D(Rrange - distance, dir)

func Layer_someoneMoves(mover:vojnikClass, delta:float, fromLayer:layerClass)->void:
	for i in vojniks.size():
		vojniks[i].counterAttack(mover, delta, fromLayer)
		
#func explosiveDamage(center:coverClass, amt:float, side:bool):
func explosiveDamage(amt:float, side:bool):
	var dis:float
	for i in covers:
		#일단 보류
		#dis = (center.global_position - i.global_position).length()
		if side:
			if i.vojnikBack != null:
				for j in Global.GFCR.BodyParts:
					i.vojnikBack.takeDamage(j, amt)
		else:
			if i.vojnikFront != null:
				for j in Global.GFCR.BodyParts:
					i.vojnikFront.takeDamage(j, amt)
		
func unload()->void:
	for i in covers:
		i.unload()
	call_deferred("queue_free")
"""
