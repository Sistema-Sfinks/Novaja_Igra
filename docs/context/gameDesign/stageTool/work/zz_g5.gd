extends "res://zz_base.gd"
var W = DisplayServer.get_name() != "headless"
func shot(n): if W: await RenderingServer.frame_post_draw; get_viewport().get_texture().get_image().save_png("res://zz_shot_%s.png" % n)
func sec(t): await get_tree().create_timer(t).timeout
func C(n): return pk.get_node("corridor/" + n)
func turnTo(m, n):
	for i in 2500:
		if m.turnCount >= n and not m.isLocked(): return true
		await get_tree().process_frame
	return false
func ev(n): return load("res://events/battleEventClass/%s.gd" % n).new()
func prep(p):
	for t in p.get_children(): if t is battleTriggerClass: p.remove_child(t); t.free()
	var g = p.get_node("factionRebel/gunner"); var t = load("res://events/battleTriggerClass/trigger_battleStarted.gd").new(); var a = ev("event_ambush"); a.ambusher = g; a.victims.assign([p.get_node("corridor/cell1")]); a.blockers.assign([p.get_node("corridor/side1")]); t.event = a; t.add_child(a); p.add_child(t)
func _ready():
	await open("res://battle/battleClass/testBranch.tscn", prep); var m = bt.manager; var a = V("vojnik1"); var b = V("vojnik2"); var t = V("target"); var f = m.getEnemyFactions()[0]; a.hp = 40; b.hp = 40; ok(m.ambushes.size() == 1, "ambush registered")
	t.role = vojnikClass.roles.GRENADIER; b.settle(C("cell3").covers[0]); f.planTurn(1); ok(t.plan == vojnikClass.plans.THROW, "grenadier plans throw"); await sec(0.5); await shot("g1")
	V("guard").holds = true; V("guard").fireRange = 0; m.rollTurn(); ok(await turnTo(m, 2), "turn 2"); await sec(0.3); var g = m.getNearGrenade(); ok(g != null and g.getLayer() == a.getLayer() and t.grenades == 1, "grenade lands in ally layer"); ok(bt.interface.hud.getLine().begins_with("수류탄"), "panel warns"); await shot("g2")
	var h = a.hp; m.support.fire if false else null; (func(): await sec(0.42); await shot("g3")).call(); t.setPlan(vojnikClass.plans.HOLD); t.role = vojnikClass.roles.SHOOTER; t.fireRange = 0; m.rollTurn(); await turnTo(m, 3); ok(a.hp == h - 2 and m.grenades.is_empty(), "explodes at my turn end: %d -> %d" % [h, a.hp])
	h = a.hp; t.role = vojnikClass.roles.GRENADIER; t.setPlan(vojnikClass.plans.HOLD); m.addGrenade(grenadeClass.throwTo(a.getLayer(), Vector3.ZERO)); a.settle(C("cell3").covers[1]); m.rollTurn(); await turnTo(m, 4); ok(a.hp == h, "moved away: safe")
	var drops = 0
	for i in 400:
		t.hp = 5; t.plan = vojnikClass.plans.THROW; m.grenades.clear(); t.grenades = 2; t.tryDrop(); drops += m.grenades.size()
	ok(absf(drops / 400.0 - 0.5) < 0.09, "drop chance %.2f" % (drops / 400.0)); m.grenades.clear()
	t.hp = 2; t.plan = vojnikClass.plans.THROW; seed(1); m.addGrenade(grenadeClass.throwTo(t.getLayer(), Vector3.ZERO)); var foe0 = f.vojniks.size(); m.rollTurn(); await turnTo(m, 5); ok(not is_instance_valid(t) and f.vojniks.size() == foe0 - 1, "own grenade kills thrower")
	a.settle(C("cell1").covers[0]); b.settle(C("cell2").covers[1]); h = a.hp; m.rollTurn(); await sec(0.75); await shot("g4"); await turnTo(m, 6); ok(m.ambushCount == 1 and a.hp == h - 4, "ambush by gunner: %d -> %d" % [h, a.hp]); done()
