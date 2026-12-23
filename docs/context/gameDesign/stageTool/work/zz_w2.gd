extends "res://zz_stage.gd"
func _ready():
	await open("res://battle/battleClass/testBattle.tscn", mission1); dressAll(); await get_tree().create_timer(0.7).timeout
	var m = bt.manager; var c = m.playerFaction.vojniks[0]; var f = m.getEnemyFactions()[0]; var e = f.vojniks[0]; var e1 = f.vojniks[1]; var win = DisplayServer.get_name() != "headless"
	m.orderShoot(c, e); await get_tree().process_frame; await get_tree().process_frame
	if win: await shot("hit")
	ok(e.hp == 1 and e.plan == vojnikClass.plans.HOLD, "hit: hp and plan"); await get_tree().create_timer(0.5).timeout
	ok(e.visual.front.material_overlay == null and absf(e.visual.position.x) < 0.01, "flash and shake end"); c.acted = false
	e1.shoot(c, false); await get_tree().process_frame; await get_tree().process_frame
	if win: await shot("miss")
	await get_tree().create_timer(0.25).timeout
	if win: await shot("miss2")
	ok(c.hp == 4, "miss does no damage"); await get_tree().create_timer(0.6).timeout
	m.orderShoot(c, e); await get_tree().process_frame; ok(e not in f.vojniks and f.vojniks.size() == 2, "fallen one leaves at once"); await get_tree().create_timer(0.14).timeout
	if win: await shot("fall")
	await get_tree().create_timer(1.2).timeout; var left = get_tree().root.find_children("*", "hitEffectClass", true, false).size(); ok(left == 0 and not is_instance_valid(e), "effects cleaned (%d)" % left)
	done()
