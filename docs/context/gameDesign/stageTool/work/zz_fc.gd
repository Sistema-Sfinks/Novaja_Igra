extends "res://zz_base.gd"
func shot(n): await RenderingServer.frame_post_draw; get_viewport().get_texture().get_image().save_png("res://zz_shot_%s.png" % n)
func sec(t): await get_tree().create_timer(t).timeout
func _ready():
	await open("res://battle/battleClass/stage2.tscn"); var tu = bt.interface.hud.tutorial; var m = bt.manager; tu.queue.clear(); tu.begin(null); await sec(0.4); var a = bt.interface.viewportAssembly
	V("sergeant").settle(bt.manager.pack.get_node("corridor/L2/cover1")); V("patrol1").settle(bt.manager.pack.get_node("corridor/M2/cover1")); var f = V("front1"); f.settle(bt.manager.pack.get_node("corridor/M2/cover2"))
	a.setCursor(bt.manager.pack.get_node("corridor/L2"), Vector3(1, 0, 0)); await sec(1.2); await shot("fc1")
	V("patrol1").showShot(true); f.showShot(true); a.setCursor(bt.manager.pack.get_node("corridor/M2"), Vector3(0, 0, -1)); await sec(1.0); await shot("fc2")
	bt.interface.hud.letterbox.play("조장: 자동소총이다! 엄폐해!", 1.5); await sec(0.8); await shot("fc3"); await sec(1.6)
	await clickAt(battleHudClass.PAUSEKEY.get_center()); await sec(0.3); await shot("fc4"); var pm = bt.interface.find_children("*", "", true, false).filter(func(q): return q.get("menu") != null and q.get("help") != null)[0]
	await clickAt(pm.menu.get_node("menuHelp").get_global_rect().get_center()); await sec(0.3); await shot("fc5"); done()
