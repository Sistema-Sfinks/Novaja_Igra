extends "res://zz_stage.gd"
var W = DisplayServer.get_name() != "headless"
func C(i): return pk.get_node("corridor/cell%d" % i)
func ev(n): return load("res://events/battleEventClass/%s.gd" % n).new()
func prep(p):
	mission1(p); for t in p.get_children(): if t is battleTriggerClass: p.remove_child(t); t.free()
	var t = load("res://events/battleTriggerClass/trigger_turnPassed.gd").new(); t.turns = 1; var arr = ev("event_battleEventArray"); var s = ev("event_enableSupport"); var r = ev("event_radio"); r.text = "내무군이다. 이제 BTR이 쏜다."; r.seconds = 0.5
	arr.add_child(s); arr.add_child(r); arr.events.assign([s, r]); t.event = arr; t.add_child(arr); p.add_child(t)
func turn(m):
	var was = m.turnCount; await clickAt(battleHudClass.ENDKEY.get_center())
	for i in 1500:
		await get_tree().process_frame
		if m.turnCount > was and m.phase == m.phases.PLAYER: return
	ok(false, "turn did not finish")
func _ready():
	battleHudClass.showSpeech = true
	await open("res://battle/battleClass/testBattle.tscn", prep); if W: dressAll(); await get_tree().create_timer(0.8).timeout
	var m = bt.manager; var h = bt.interface.hud; var su = m.support; var cap = m.playerFaction.vojniks[0]; cap.hp = 90; var f = m.getEnemyFactions()[0]; var map = bt.interface.minimap; var dot = func(l): return map.get_global_rect().position + map.dotOf(l)
	for e in f.vojniks: e.role = R.SHOOTER
	ok(not h.supportKey.visible, "key hidden before support"); await turn(m); await frames(3); ok(su.available and h.supportKey.visible and not h.supportKey.disabled, "turn 2: support arrived")
	await clickAt(battleHudClass.SUPPORTKEY.get_center()); await frames(2); ok(su.aiming and h.getUrgent().contains("창가의 칸"), "aiming"); if W: await shot("btr1")
	await clickAt(battleHudClass.SUPPORTKEY.get_center()); await frames(2); ok(not su.aiming, "second press cancels"); await clickAt(battleHudClass.SUPPORTKEY.get_center())
	var spot = f.vojniks[0].getLayer(); var dead = f.vojniks.filter(func(e): return e.getLayer() == spot).size(); var cur = bt.interface.viewportAssembly.layerCursor
	await clickAt(dot.call(spot)); await get_tree().create_timer(0.6).timeout; ok(su.target == spot and bt.interface.viewportAssembly.layerCursor == cur, "map click picks target, camera stays"); await clickAt(battleHudClass.SUPPORTKEY.get_center()); ok(su.aiming and su.target == null, "press again: choose again"); await clickAt(dot.call(spot)); await frames(2); ok(su.target == spot and h.getUrgent() == "", "chosen again"); if W: await shot("btr2")
	var total = f.vojniks.size(); var got = [0, false]; su.S_fired.connect(func(l): got[0] += 1; got[1] = l == spot and m.phase == m.phases.ENEMY and m.turnCount == 2; if W and got[0] == 1: (func(): await get_tree().create_timer(0.25).timeout; await shot("btr3")).call())
	for e in f.vojniks: e.cover = e.cover ## 적은 제자리
	var there = func(): return f.vojniks.filter(func(e): return e.getLayer() == spot).size()
	var hpB = cap.hp
	await turn(m); ok(got[0] == 1 and got[1], "fired when my turn ended"); print("hp before BTR turn ", hpB, " after ", cap.hp); ok(total - f.vojniks.size() == dead and dead > 0 and cap.hp == hpB, "%d -> %d enemies, %d were there" % [total, f.vojniks.size(), dead])
	ok(su.coolLeft == 2 and h.supportKey.disabled, "rest turn 1 of 2"); await turn(m); ok(su.coolLeft == 1 and h.supportKey.disabled, "rest turn 2 of 2"); await turn(m); await frames(2); ok(su.isReady() and not h.supportKey.disabled, "ready again")
	su.toggleAim(); su.choose(cap.getLayer()); var gone = m.playerFaction.vojniks.size(); await turn(m); ok(m.playerFaction.vojniks.size() == gone - 1, "friendly fire kills own"); done()
