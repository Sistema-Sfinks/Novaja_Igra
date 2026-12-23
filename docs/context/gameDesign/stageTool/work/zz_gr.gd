extends "res://zz_base.gd"
func shot(n): await get_tree().create_timer(0.75).timeout; await RenderingServer.frame_post_draw; get_viewport().get_texture().get_image().save_png("res://zz_shot_%s.png" % n)
func _ready():
	await open("res://battle/battleClass/stage2.tscn"); var tu = bt.interface.hud.tutorial; tu.queue.clear(); tu.begin(null); var m = bt.manager; var f = m.getEnemyFactions()[0]; var e = V("grenadier"); var g = V("gunner")
	for q in [[e, "L2/cover1"], [g, "L2/cover2"]]: f.waiting.erase(q[0]); f.vojniks.append(q[0]); q[0].visible = true; q[0].cover = pk.get_node("corridor/" + q[1]); q[0].settle(q[0].cover)
	V("front2").settle(pk.get_node("corridor/L2/cover3")); V("front2").setPlan(vojnikClass.plans.HOLD); g.setPlan(vojnikClass.plans.AIM); e.setPlan(vojnikClass.plans.THROW); await shot("gr0"); ok(e.handGrenade == null or not e.handGrenade.visible, "no floating grenade"); tu.queue.clear(); tu.begin(null); await get_tree().create_timer(0.1).timeout; bt.interface.viewportAssembly.setCursor(pk.get_node("corridor/L3")); await shot("gr1")
	bt.interface.viewportAssembly.setCursor(pk.get_node("corridor/L3")); bt.interface.viewportAssembly.camera.flip(); await shot("gr3"); bt.interface.battlePauseMenu.visible = true; await shot("gr2"); done()
