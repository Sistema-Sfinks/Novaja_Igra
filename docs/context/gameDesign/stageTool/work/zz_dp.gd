extends "res://zz_base.gd"
func shot(n): await RenderingServer.frame_post_draw; get_viewport().get_texture().get_image().save_png("res://zz_shot_%s.png" % n)
func sec(t): await get_tree().create_timer(t).timeout
func C(n): return pk.get_node("corridor/" + n)
func _ready():
	await open("res://battle/battleClass/stage2.tscn"); var tu = bt.interface.hud.tutorial; tu.queue.clear(); tu.begin(null); var m = bt.manager; var s = V("sergeant"); s.settle(C("L3/cover2")); await sec(0.7)
	var g = grenadeClass.throwTo(C("L2"), Vector3.ZERO); m.addGrenade(g); var g2 = grenadeClass.throwTo(C("L3"), Vector3.ZERO); m.addGrenade(g2); await sec(0.8); g.position.x = 0.6; g2.position.x = -3.2; await shot("dp1")
	tu.queue.clear(); tu.begin(null); m.grenades.erase(g); g.explode(); await sec(0.24); await shot("dp2"); await sec(0.8); m.grenades.clear(); g2.queue_free(); tu.queue.clear(); tu.begin(null); V("front1").settle(C("L2/cover3")); V("front1").showShot(true); await sec(0.2)
	Engine.time_scale = 0.15; s.shoot(V("front1"), false); await sec(0.012); await shot("dp3"); Engine.time_scale = 1.0; await sec(0.9); Engine.time_scale = 0.15; V("front1").shoot(s, false); await sec(0.012); await shot("dp4"); Engine.time_scale = 1.0; ok(true, "drawn"); done()
