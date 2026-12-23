extends "res://zz_base.gd"
func shot(n): await RenderingServer.frame_post_draw; get_viewport().get_texture().get_image().save_png("res://zz_shot_%s.png" % n)
func sec(t): await get_tree().create_timer(t).timeout
func at(p): return bt.interface.viewportAssembly.camera.unproject_position(p) + bt.interface.viewportAssembly.position
func _ready():
	await open("res://battle/battleClass/stage3.tscn"); await sec(0.8); for c in bt.interface.cutScenes.values(): if is_instance_valid(c) and c.visible: for i in 15: if is_instance_valid(c) and not c.is_queued_for_deletion(): c.rollCutScene(); await get_tree().process_frame
	var tu = bt.interface.hud.tutorial; await sec(0.8); tu.queue.clear(); tu.begin(null); var m = bt.manager; await frames(3); for v in m.playerFaction.vojniks: v.hp = 90
	m.select(V("jeep")); await sec(0.3); await shot("fe1"); await clickAt(at(m.pack.get_node("corridor/r4/cover1").global_position + Vector3(0, 1.6, 0))); await sec(0.9)
	print("layers ", m.playerFaction.vojniks.map(func(v): return [v.name, v.getLayer().name, v.cover.name, v.acted])); await shot("fe2")
	m.rollTurn(); await sec(0.3); while m.isLocked(): await get_tree().process_frame
	await sec(1.3); print("grenades ", m.grenades.map(func(g): return [g.lane, g.getLayer().name, g.position])); await shot("fe3")
	var h = V("sergeant").hp + V("troop1").hp; m.rollTurn(); var got = false
	while m.isLocked():
		await get_tree().process_frame
		if not got and not m.grenades.is_empty() == false: got = true; await sec(0.75); await shot("fe4")
	print("same lane: lost ", h - V("sergeant").hp - V("troop1").hp); await sec(1.3); await shot("fe5")
	m.select(V("jeep")); await frames(3); m.orderMove(V("jeep"), m.pack.get_node("corridor/r4/cover9")); await sec(0.15); await shot("fe6"); await sec(0.8); m.select(V("patrol1")); await frames(4); await shot("fe7"); h = V("sergeant").hp + V("troop1").hp
	for v in m.getEnemyFactions()[0].vojniks: v.setPlan(v.plans.HOLD)
	m.rollTurn(); while m.isLocked(): await get_tree().process_frame
	print("other lane: lost ", h - V("sergeant").hp - V("troop1").hp); done()
