extends "res://zz_base.gd"
func shot(n): await RenderingServer.frame_post_draw; get_viewport().get_texture().get_image().save_png("res://zz_shot_%s.png" % n)
func sec(t): await get_tree().create_timer(t).timeout
func _ready():
	await open("res://battle/battleClass/stage2b.tscn"); await sec(1.0); bt.manager.select(V("sergeant")); await sec(0.3); await shot("fd1"); bt.interface.viewportAssembly.setCursor(bt.manager.pack.get_node("corridor/B3"), Vector3(0,0,-1)); await sec(1.0); await clickAt(battleHudClass.SUPPORTKEY.get_center()); await sec(0.3); await shot("fd2")
	bt.exitBattle(); await sec(0.6); await open("res://battle/battleClass/stage2c.tscn"); await sec(1.0); await shot("fd3"); for v in bt.manager.playerFaction.vojniks: v.hp = 60
	for t in 3: bt.manager.rollTurn(); await sec(0.2); while bt.manager.isLocked(): await get_tree().process_frame
	bt.interface.viewportAssembly.setCursor(bt.manager.pack.get_node("corridor/C3"), Vector3(0,0,-1)); await sec(1.0); await shot("fd4"); done()
