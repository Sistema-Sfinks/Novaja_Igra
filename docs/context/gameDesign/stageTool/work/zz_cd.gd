extends "res://zz_base.gd"
func shot(n):
	if DisplayServer.get_name() == "headless": return
	await get_tree().create_timer(0.7).timeout; await RenderingServer.frame_post_draw; get_viewport().get_texture().get_image().save_png("res://zz_shot_%s.png" % n)
func _ready():
	await open("res://battle/battleClass/stage2.tscn"); var tu = bt.interface.hud.tutorial; tu.queue.clear(); tu.begin(null); var m = bt.manager; var c = bt.interface.hud.cards; var va = bt.interface.viewportAssembly
	ok(c.roster.size() == 4 and c.names == ["조장", "운전병", "하사", "대원"], "four cards %s" % [c.names]); await shot("cd1")
	var at = func(i): return c.position + c.getFace(i).get_center()
	await clickAt(at.call(2)); await frames(3); ok(m.selected == V("patrol2") and va.layerCursor == V("patrol2").getLayer(), "card selects and looks"); ok(range(4).filter(c.canAct).size() == 4, "4 can act")
	await m.orderMove(V("patrol2"), pk.get_node("corridor/R2/cover1")); await frames(2); ok(range(4).filter(c.canAct).size() == 3 and not c.canAct(2), "one acted"); await clickAt(at.call(0)); await frames(2); V("patrol1").takeHit(3); V("sergeant").coverGauge = 2; await shot("cd2")
	V("patrol3").takeHit(9); await frames(3); ok(c.roster.size() == 4 and not c.isAlive(3), "fallen keeps slot"); await clickAt(at.call(3)); await frames(2); ok(m.selected == V("sergeant"), "fallen card does nothing"); await shot("cd3"); done()
