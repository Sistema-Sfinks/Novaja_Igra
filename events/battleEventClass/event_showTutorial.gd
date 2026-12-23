extends battleEventClass

@export var step:tutorialStepClass ##첫 단계. 다음은 step.next가 이어 줌

func action()->void:
	var tutorial:tutorialClass = get_tree().current_scene.interface.hud.tutorial
	var i:tutorialStepClass = step
	while i != null and i.get_parent() != tutorial: ##트리거가 발동하면 밑의 노드까지 지워지므로 옮겨 둠
		i.reparent(tutorial)
		i = i.next
	tutorial.start(step)
