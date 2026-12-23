extends battleEventClass ##이긴 뒤 캠페인으로 돌아가지 않고 이어지는 전투로 감. 지면 그 전투부터 다시

@export_file("*.tscn") var path:String

func action()->void:
	get_tree().current_scene.exitBattle()
	Global.startBattle(load(path).instantiate())
