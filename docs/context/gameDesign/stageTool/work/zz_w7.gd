extends "res://zz_stage.gd"
var W = DisplayServer.get_name() != "headless"
func ev(n): return load("res://events/battleEventClass/%s.gd" % n).new()
func prep(p):
	mission1(p); for t in p.get_children(): if t is battleTriggerClass: p.remove_child(t); t.free()
	var t = load("res://events/battleTriggerClass/trigger_battleStarted.gd").new(); var c = ev("event_startChase"); var won = ev("event_radio"); won.text = "올라탔다."; won.seconds = 9; var lost = ev("event_endBattle"); lost.won = false; lost.reason = "비행기가 떠 버렸다."
	c.whenCaught = won; c.whenLost = lost; c.add_child(won); c.add_child(lost); t.event = c; t.add_child(c); p.add_child(t)
func start(): await open("res://battle/battleClass/testBattle.tscn", prep); if W: dressAll(); await get_tree().create_timer(0.5).timeout
func chase(): var a = get_tree().root.find_children("*", "chaseClass", true, false); return a[0] if a.size() else null
func pick(c, m):
	c.keys[m].pressed.emit(); await get_tree().process_frame
	for i in 600:
		if not is_instance_valid(c) or not c.busy or c.over: return
		await get_tree().process_frame
func _ready():
	battleHudClass.showSpeech = true
	await start(); var c = chase(); var m = bt.manager; var M = chaseClass.moves; ok(c != null and m.isLocked(), "chase covers battle"); if W: await shot("ch1")
	var t0 = m.turnCount; await clickAt(battleHudClass.ENDKEY.position + Vector2(170, 6)); await clickAt(battleHudClass.CAMERAKEY.get_center()); await frames(5); print("key rects ", c.keys[M.COVER].get_global_rect()); ok(m.turnCount == t0 and not c.busy and m.phase == m.phases.PLAYER, "battle below not clickable")
	c.lane = 0; c.aimedLane = 0; ok(not c.canChoose(M.LEFT) and c.canChoose(M.RIGHT), "edge lane"); await clickAt(c.keys[M.RIGHT].global_position + c.keys[M.RIGHT].size / 2); await frames(2); ok(c.busy and c.lane == 1, "click right key");
	for i in 200:
		if c.busy: await get_tree().process_frame
	ok(c.distance == 18 - 7 and c.turn == 2, "dodge: 18-(9-2)=11"); c.aimedLane = 2 if c.lane != 2 else 0; await pick(c, M.STRAIGHT); ok(c.distance == 4, "straight, not aimed: 11-7=4")
	if W: c.aimedLane = c.lane; await frames(20); await shot("ch2")
	c.keys[M.COVER].pressed.emit(); if W: await get_tree().create_timer(0.3).timeout; await shot("ch3")
	for i in 200:
		if not c.over: await get_tree().process_frame
	for i in 6000: ## 뛰어오르는 동안 기다림
		if not m.isLocked(): break
		await get_tree().process_frame
	ok(c.over and c.coverLeft == 1 and not m.isLocked(), "cover 4-5 -> caught, leap, battle on"); ok(bt.interface.hud.message == "올라탔다.", "whenCaught runs"); await get_tree().create_timer(0.9).timeout; ok(chase() == null, "overlay gone"); if W: await shot("ch4")
	bt.exitBattle(); await frames(20); await start(); c = chase()
	for i in 5: c.aimedLane = 0; c.lane = 1; await pick(c, [M.LEFT, M.RIGHT][i % 2])
	ok(c.over and c.distance > 0, "only dodging fails (%d left)" % c.distance); await frames(10); ok(get_tree().root.find_children("*", "resultClass", true, false).size() == 1, "lost -> result window"); if W: await get_tree().create_timer(0.3).timeout; await shot("ch5")
	done()
