extends eventClass

@export var pack:PackedScene

func action()->void:
	Global.startBattle(pack.instantiate())
