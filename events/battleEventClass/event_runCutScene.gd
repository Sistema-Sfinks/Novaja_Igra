extends battleEventClass

@export var cutSceneStringName:StringName
@export var endsBattle:bool = false ##전투가 끝난 뒤의 컷신인가. 켜면 다른 승패가 끼어들지 않음
@export var whenEnded:battleEventClass ##컷신이 끝난 뒤에 할 일. 비워도 됨

func action()->void:
	if cutSceneClass.skipsOpening and not endsBattle:
		cutSceneClass.skipsOpening = false
		if whenEnded != null:
			whenEnded.action()
		return
	var battle:Node = get_tree().current_scene
	var scene:cutSceneClass = battle.interface.cutScenes[cutSceneStringName]
	if endsBattle:
		battle.eventManager.turnOff()
	battle.manager.busy = true ##컷신 동안 전투를 멈춰 둠
	for i in [whenEnded, self]: ##트리거가 발동하면 밑의 이벤트까지 지워지므로 컷신 밑으로 옮겨 둠
		if i != null:
			i.reparent(scene)
	scene.S_ended.connect(finish.bind(battle), CONNECT_ONE_SHOT)
	battle.interface.playCutScene(cutSceneStringName)

func delete()->void: ##컷신이 사라질 때 같이 지워짐
	pass

func finish(Rbattle:Node)->void:
	Rbattle.manager.busy = false
	if whenEnded != null:
		whenEnded.action()
