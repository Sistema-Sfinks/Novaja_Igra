extends "res://zz_base.gd"
func sec(t): await get_tree().create_timer(t).timeout
func _ready():
	Engine.time_scale = 0.3
	await open("res://battle/battleClass/stage1.tscn"); var tu = bt.interface.hud.tutorial; tu.queue.clear(); tu.begin(null); var c = V("sergeant"); var e = V("shooter1"); e.settle(pk.get_node("corridor/cell3/cover2")); e.setPlan(vojnikClass.plans.AIM); Engine.time_scale = 1.0; await sec(0.9); Engine.time_scale = 0.3; bt.interface.hud.visible = false
	for w in pk.find_children("*", "coverGaugeClass", true, false): w.visible = false; w.set_process(false)
	var k = 0
	for st in fallEffectClass.styles.values():
		fallEffectClass.style = st; seed(3); e.visual.visible = true; c.visual.visible = true; await sec(0.2)
		for v in [e, c]: var b = v.visual.back.global_basis.z.dot(faceCameraClass.getLook()) > 0; fallEffectClass.play(v.getLayer(), v.visual.back if b else v.visual.front, v.global_position, b); v.visual.visible = false
		var T = 0.0; var i = 0
		for t in [20, 180, 270, 360, 520, 1080, 1250]:
			while T < t / 1000.0:
				await get_tree().process_frame; T += get_process_delta_time()
			await RenderingServer.frame_post_draw; get_viewport().get_texture().get_image().save_png("res://zz_fall_%d_%d.png" % [k, i]); i += 1
		await sec(0.5); k += 1
	ok(get_tree().root.find_children("*", "fallEffectClass", true, false).is_empty(), "effects cleaned"); done()
