extends "res://zz_base.gd"
# 임무 3 앞 전투: 차에 타고 추격. 뒷문을 제압하고 차를 붙이면 화물칸으로
func sec(t): await get_tree().create_timer(t).timeout
func L(n): return bt.manager.pack.get_node("corridor/" + n)
func _ready():
	await open("res://battle/battleClass/stage3.tscn"); await sec(0.5); var m = bt.manager; var o = bt.interface.cutScenes[&"opening3"]; if is_instance_valid(o) and o.visible: for i in 20: if is_instance_valid(o) and not o.is_queued_for_deletion(): o.rollCutScene(); await get_tree().process_frame
	await sec(0.6); var tu = bt.interface.hud.tutorial; tu.queue.clear(); tu.begin(null); await frames(3)
	ok(not m.isLocked(), "fight begins"); ok(bt.interface.hud.goal.begins_with("이륙 전에 뒷문을"), "goal"); ok(m.destination.size() == 1 and m.destination[0].name == "r2", "destination marked"); ok(m.playerFaction.vojniks.size() == 4, "car, driver and two shooters")
	var cam = bt.interface.viewportAssembly.camera; ok(cam.far > 150, "sees far outdoors"); var d = V("patrol1"); var s = V("sergeant"); var t = V("troop1"); var foe = V("g1")
	var c4 = L("r4").covers; var c5 = L("r5").covers; var j = V("jeep")
	ok([0, 4, 8].all(func(q): return j.canMoveTo(c4[q])) and j.canMoveTo(c5[0]) and j.canMoveTo(c5[8]) and not j.canMoveTo(c4[1]), "three lanes, here and ahead"); ok([d, s, t].all(func(v): return not v.canMoveTo(c4[0])), "nobody walks"); ok(not d.canShoot(foe) and not j.canShoot(foe) and s.canShoot(foe) and t.canShoot(foe), "only two shoot"); ok(d.acted and not j.acted, "driver cannot act"); ok(foe.getTargets().size() == 2, "only two are shot at")
	ok(V("gren").plan == vojnikClass.plans.THROW, "thrower ready on turn one"); m.select(j); await frames(5); m.onVojnikClicked(j); while m.busy: await get_tree().process_frame
	await sec(0.6); ok([j, d, s, t].all(func(v): return v.getLayer() == L("r4")) and j.cover == c4[4] and s.cover == c4[6], "second click drives on, all ride along"); ok(j.acted and not s.acted, "only the car spent the turn"); ok(c4[4].visual.position.y == 0 and c5[4].visual.position.y < -10 and c4[0].visual.position.y < -10, "one car")
	for v in m.playerFaction.vojniks: v.hp = 90
	var hp = func(): return s.hp + t.hp
	m.rollTurn(); while m.isLocked(): await get_tree().process_frame
	ok(m.grenades.size() == 1 and m.grenades[0].lane == 1 and m.grenades[0].getLayer() == L("r3"), "grenade on the road ahead, same lane"); ok(not j.canMoveTo(c5[4]), "never backs up"); for v in m.getEnemyFactions()[0].vojniks: v.setPlan(v.plans.HOLD)
	var h0 = hp.call(); m.rollTurn(); while m.isLocked(): await get_tree().process_frame
	ok(hp.call() == h0 - 4, "stayed in the lane: hit %d" % (h0 - hp.call())); m.rollTurn(); while m.isLocked(): await get_tree().process_frame
	ok(m.grenades.size() >= 1, "keeps throwing"); for v in m.getEnemyFactions()[0].vojniks: v.setPlan(v.plans.HOLD)
	var bad = m.grenades.map(func(g): return g.lane); var free = [0, 1, 2].filter(func(q): return not q in bad); ok(not free.is_empty(), "one lane is free"); await m.orderMove(j, c4[free[0] * 4]); h0 = hp.call(); m.rollTurn(); while m.isLocked(): await get_tree().process_frame
	ok(hp.call() == h0, "changed lanes: safe"); for q in ["r3", "r2"]: j.acted = false; await m.orderMove(j, L(q).covers[0])
	m.rollTurn(); await sec(2.5); var c0 = bt.interface.cutScenes.get(&"board"); ok(not (is_instance_valid(c0) and c0.visible), "not over while they still hold the ramp")
	while m.isLocked(): await get_tree().process_frame
	var f = m.getEnemyFactions()[0]
	for i in 12:
		for v in f.vojniks.duplicate(): v.hp = 1; v.coverGauge = 0
		for v in f.vojniks.duplicate(): if is_instance_valid(v) and s.canShoot(v): await m.orderShoot(s, v)
		await sec(0.3); if f.checkEmpty(): break
		m.rollTurn(); await sec(0.3); while m.isLocked() and not f.checkEmpty(): await get_tree().process_frame
	ok(f.checkEmpty(), "ramp cleared"); await sec(2.5); var c = bt.interface.cutScenes.get(&"board"); ok(is_instance_valid(c) and c.visible, "boarding scene")
	for i in 8: if is_instance_valid(c) and not c.is_queued_for_deletion(): c.rollCutScene(); await get_tree().process_frame
	await sec(1.2); bt = get_tree().current_scene; ok(bt.battlePack.scene_file_path.ends_with("stage3b.tscn"), "then the cargo hold"); ok(bt.interface.viewportAssembly.camera.far < 100, "indoors again"); ok(bt.manager.playerFaction.vojniks.size() == 1 and not bt.manager.isLocked(), "sergeant alone"); done()
