extends "res://zz_stage.gd"
func _ready():
	await open("res://battle/battleClass/testBattle.tscn", mission1); dressAll(); await get_tree().create_timer(0.8).timeout; await shot("wall")
	ok(not L6(4).get_node("visualLayer").visible, "dev plate hidden when wall exists"); ok(L6(4).get_node("wallClass").pieces.size() == 4, "4 pieces")
	bt.interface.viewportAssembly.setCursor(L6(3)); await get_tree().create_timer(1.0).timeout; await shot("wall2"); done()
func L6(i): return pk.get_node("corridor/cell%d" % i)
