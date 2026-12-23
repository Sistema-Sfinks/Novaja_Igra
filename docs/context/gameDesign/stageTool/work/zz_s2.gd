extends "res://zz_base.gd"
func shot(n): await RenderingServer.frame_post_draw; get_viewport().get_texture().get_image().save_png("res://zz_shot_%s.png" % n)
func sec(t): await get_tree().create_timer(t).timeout
func C(n): return pk.get_node("corridor/" + n)
func _ready():
	await open("res://battle/battleClass/testBranch.tscn"); var m = bt.manager; var a = V("vojnik1"); var b = V("vojnik2"); var t = V("target"); var va = bt.interface.viewportAssembly; await sec(0.6); await shot("s2a")
	ok(m.support.available and t.hp == 6, "branch stage ready"); await clickAt(screen(b)); await frames(2); ok(m.selected == null, "ally behind wall not clickable"); va.setCursor(C("side1"), Vector3(-1,0,0)); await sec(0.8); await clickAt(screen(b)); await frames(2); ok(m.selected == b, "clickable where visible"); va.setCursor(C("cell2")); await sec(0.6)
	a.settle(a.cover) if false else null; ok(t.isCoveredFrom(a.getLayer()) and not t.isCoveredFrom(b.getLayer()), "target faces 1, open to 2"); ok(a.getDamageTo(t) == 1 and b.getDamageTo(t) == 2, "front 1, side 2")
	va.setCursor(C("side1"), Vector3(-1,0,0)); await sec(0.7); m.select(b); await shot("s2b"); await clickAt(screen(t, 3.4)); await sec(0.15); await shot("s2c"); await sec(0.7); ok(t.hp == 4, "clicked side shot: 6 -> %d" % t.hp)
	b.acted = false; m.select(b); var far = V("guard"); m.onVojnikClicked(far); await sec(0.35); var ls = pk.find_children("*", "Label3D", true, false).filter(func(q): return not q.get_parent() is coverGaugeClass); ok(ls.size() == 1 and ls[0].get_parent() == b.getLayer() and ls[0].text == "시야에서 벗어남", "corner: over shooter"); await shot("s2d")
	b.fireRange = 1; await sec(1.2); ok(b.whyCannotShoot(far) == "사거리를 벗어남", "range text"); b.fireRange = 3; m.onVojnikClicked(far); await sec(0.3); ls = pk.find_children("*", "Label3D", true, false)
	var y0 = ls[0].position.y if is_instance_valid(ls[0]) else 0.0; await sec(0.2); ok(is_instance_valid(ls[0]) and ls[0].position.y == y0, "text stays in place")
	m.support.toggleAim(); m.support.choose(C("cell0")); a.hp = 30; b.hp = 30; m.rollTurn()
	for i in 900:
		if m.turnCount == 2 and not m.isLocked(): break
		await get_tree().process_frame
	ok(not is_instance_valid(far), "BTR cleared cell0"); m.rollTurn()
	for i in 900:
		if m.turnCount == 3 and not m.isLocked(): break
		await get_tree().process_frame
	await frames(3); var g = V("gunner"); ok(g in m.getEnemyFactions()[0].vojniks, "gunner on turn 3"); b.adjustDirection(); b.coverGauge = 0; var h0 = b.hp; var d = g.getDamageTo(b); await g.burst(b); ok(b.hp == h0 - d and d in [2, 4], "gunner dmg %d" % d); done()
