extends IBattleProperty
class_name ICorridorProperty

#var 자식 노드들 딕셔너리
@export var layers:Dictionary[int, layerClass] 
#자식으로 있는 G_ILayerProperty들 다 딕셔너리에 추가(기존 배열 키랑 안 겹치게 최대값+1부터 시작 잘 하기)
##역으로 자식 노드를 키로 가지는 것도? <-필요성이 없을수도
func setup()->void:
	var cnt:int = 0
	if layers.is_empty() == false:
		cnt = layers.keys().max() + 1
	
	var childs:Array[Node] = get_parent().get_children()
	for i in childs:
		if i is layerClass:
			layers[cnt] = i
			cnt += 1
