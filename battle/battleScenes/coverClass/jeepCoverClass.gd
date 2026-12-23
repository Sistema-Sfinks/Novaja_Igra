extends coverClass
class_name jeepCoverClass ##차선 하나. 우리가 탄 차나, 지금 옮겨 갈 수 있는 자리가 보임

const GHOST:Color = Color(0.55, 0.8, 1.0, 0.62) ##갈 수 있는 자리

@export var lane:int = 1 ##0 왼쪽, 1 가운데, 2 오른쪽
@export var seats:Array[coverClass] ##운전석, 조장, 내무군

var arriving:bool = false

func isAboard()->bool:
	return slot != null

func getLanes()->Array: ##같은 칸의 세 차선
	return getLayer().covers.filter(func(i): return i is jeepCoverClass)

func getAhead()->layerClass: ##수송기 쪽 옆 칸
	var goal:layerClass = getLayer()
	var foe:vojnikClass = slot.faction.hostile[0].vojniks[0]
	for i in getLayer().junctions:
		if i.distances.get(foe.getLayer(), 99) < goal.distances.get(foe.getLayer(), 99):
			goal = i
	return goal

func getNext()->jeepCoverClass: ##같은 차선의 앞 칸. 차에 가려 누르기 어려워서 차를 한 번 더 누르면 감
	for i in getAhead().covers:
		if i is jeepCoverClass and i.lane == lane:
			return i
	return null

func arrive(Rfrom:coverClass)->void: ##앞의 자리에서 여기까지 미끄러져 옴
	arriving = true
	visual.setTint(battleManager.SELECTEDTINT)
	visual.position = to_local(Rfrom.global_position)
	var tween:Tween = create_tween()
	tween.tween_property(visual, "position", Vector3.ZERO, vojnikClass.MOVETIME)
	await tween.finished
	arriving = false

func _process(_delta:float)->void:
	var manager:battleManager = get_tree().current_scene.get("manager")
	if manager == null or manager.pack == null or arriving:
		return
	var picked:vojnikClass = manager.selected
	var canCome:bool = picked != null and is_instance_valid(picked) and not picked.acted and not manager.isLocked() and picked.canMoveTo(self)
	visual.position.y = 0.0 if isAboard() or canCome else -60.0 ##안 보일 때는 눌리지도 않게 땅 밑으로
	if isAboard(): ##고른 색을 차에 입힘
		visual.setTint(battleManager.SELECTEDTINT if picked == slot else (battleManager.DONETINT if slot.acted else Color.WHITE))
	elif canCome:
		visual.setTint(GHOST)
