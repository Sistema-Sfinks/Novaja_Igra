extends "res://zz_base.gd"
var W = DisplayServer.get_name() != "headless"
func shot(n): if W: await RenderingServer.frame_post_draw; get_viewport().get_texture().get_image().save_png("res://zz_shot_%s.png" % n)
func sec(t): await get_tree().create_timer(t).timeout
func turnTo(m, n):
	for i in 1500:
		if m.turnCount >= n and not m.isLocked(): return true
		await get_tree().process_frame
	return false
func _ready():
	await open("res://battle/battleClass/stage1.tscn"); var m = bt.manager; var h = bt.interface.hud; var tu = h.tutorial; var cap = V("sergeant"); await sec(0.6)
	ok(cap.hp == 5 and cap.getLayer().name == "cell4" and m.getEnemyFactions()[0].vojniks.size() == 2 and m.getEnemyFactions()[0].waiting.size() == 4, "setup"); ok(tu.step != null and h.goal != "", "tutorial 1 on"); await shot("s1a"); ok(tu.step.text.begins_with("6턴 동안"), "first: what to do"); await clickAt(Vector2(600, 330)); await frames(3); ok(tu.step.spot == 4, "then hp and cover"); await clickAt(Vector2(600, 330)); await frames(3)
	await clickAt(tu.getHole().get_center()); await frames(3); ok(m.selected == cap, "select by click"); await sec(0.2); await shot("s1b"); var r = V("runner1"); ok(r.plan == vojnikClass.plans.ESCAPE, "runner shows back"); await clickAt(tu.getHole().get_center()); await sec(0.12); await shot("s1c"); await sec(0.7); ok(not is_instance_valid(r) and tu.step.spot == 5, "shot runner -> end key")
	await clickAt(tu.getHole().get_center()); ok(await turnTo(m, 2), "turn 2"); await frames(4); ok(tu.step != null and not tu.step.passive, "turn 2 lesson is forced"); await sec(0.4); await shot("s1d")
	await clickAt(battleHudClass.ENDKEY.get_center()); await frames(3); ok(m.turnCount == 2 and m.phase == m.phases.PLAYER, "cannot skip"); await clickAt(tu.getHole().get_center()); await frames(3); ok(m.selected == cap, "select"); await clickAt(tu.getHole().get_center()); await sec(0.8); ok(cap.shotThisTurn and tu.step == null, "shot, lesson over")
	await clickAt(battleHudClass.ENDKEY.get_center()); ok(await turnTo(m, 3), "turn 3"); await frames(4); await sec(0.3); await shot("s1e"); ok(tu.step != null and tu.step.spot == 4, "gauge lesson"); await clickAt(Vector2(600, 100)); await frames(3); ok(tu.step != null and tu.step.goal == tutorialStepClass.goals.LOOK, "look lesson"); await clickAt(tu.getHole().get_center()); await frames(4); ok(bt.interface.viewportAssembly.layerCursor.name == "cell2", "map click done"); ok(tu.step != null and tu.step.spot == 6, "turn-around lesson"); var z0 = bt.interface.viewportAssembly.camera.originalBasis.z.z; await sec(0.9); await clickAt(battleHudClass.CAMERAKEY.get_center()); await sec(0.8); ok(bt.interface.viewportAssembly.camera.originalBasis.z.z * z0 < 0, "its button really turns"); bt.interface.viewportAssembly.camera.flip(); await sec(0.8); if tu.step != null: print("STEPNOW ", tu.step.text.left(20), " q", tu.queue.size(), " gauge ", cap.coverGauge)
	ok(tu.step == null, "light tip fades")
	bt.interface.viewportAssembly.setCursor(pk.get_node("corridor/cell3")); await frames(3); bt.interface.viewportAssembly.setCursor(pk.get_node("corridor/cell4")); cap.hp = 60; Global.stg1 = false
	for f in m.getEnemyFactions()[0].vojniks + m.getEnemyFactions()[0].waiting: f.role = vojnikClass.roles.SHOOTER
	await clickAt(battleHudClass.ENDKEY.get_center()); await turnTo(m, 4); await frames(4); ok(tu.step == null or tu.step.spot != 3, "knows the map -> no map tip"); tu.queue.clear(); tu.begin(null)
	for t in [5,6]:
		if tu.step != null: tu.queue.clear(); tu.begin(null)
		await clickAt(battleHudClass.ENDKEY.get_center()); await turnTo(m, t)
		pass
	if tu.step != null: tu.queue.clear(); tu.begin(null)
	await clickAt(battleHudClass.ENDKEY.get_center()); await sec(4.0); var e = bt.interface.cutScenes[&"ending1"]; ok(is_instance_valid(e) and e.visible and not Global.stg1, "6 turns held -> ending cutscene")
	for i in 20: if is_instance_valid(e) and not e.is_queued_for_deletion(): e.rollCutScene(); await sec(0.05)
	await sec(1.2); ok(not is_instance_valid(bt) and Global.stg1, "then recorded and left"); done()
