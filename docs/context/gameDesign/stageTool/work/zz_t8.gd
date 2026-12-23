extends "res://zz_base.gd"
var P = vojnikClass.plans
func btn(): bt.interface.find_child("rollTurnButton", true, false).button_down.emit()
func waitTurn():
	for i in 600:
		await get_tree().process_frame
		if not is_instance_valid(bt) or bt.battlePack == null or bt.manager.phase == bt.manager.phases.PLAYER: return
func trig(p, script, prop, val, ev):
	var t = Node.new(); t.set_script(load(script)); t.set(prop, val); t.name = script.get_file().get_basename()
	var e = Node.new(); e.set_script(load(ev)); t.add_child(e); t.event = e; p.add_child(t); p.move_child(t, 0)
func prep(p, turns):
	var f = p.get_node("factionRebel")
	p.get_node("corridor").enemyExit = p.get_node("corridor/layer4")
	for n in ["vojnikRegular1","vojnikRegular2"]: p.get_node("factionRegular/"+n).maxHp = 900
	for k in 3:
		var v = f.get_child(0).duplicate(); v.name = "late%d" % k; v.spawnTurn = 2 + int(k == 2); v.cover = p.get_node("corridor/layer3/cover2" if k < 2 else "corridor/layer4/cover2"); f.add_child(v)
	trig(p, "res://events/battleTriggerClass/trigger_turnPassed.gd", "turns", turns, "res://events/battleEventClass/event_exitBattle.gd")
func _ready():
	await open("res://battle/battleClass/testBattle.tscn", prep.bind(4))
	var m = bt.manager; var f = V("factionRebel")
	ok(f.vojniks.size() == 2 and f.waiting.size() == 3, "3 waiting")
	ok(not V("late0").visible and V("late0").cover.slot != V("late0"), "waiting not seated")
	for v in f.vojniks.duplicate(): v.leave()
	ok(not f.checkEmpty(), "not eliminated while waiting"); await frames(5); ok(bt.battlePack != null, "no early win")
	V("vojnikRegular2").settle(L(3).covers[0])
	btn(); await waitTurn()
	ok(f.vojniks.size() == 1 and f.waiting.size() == 2, "spot taken -> other cover; second waits (%d,%d)" % [f.vojniks.size(), f.waiting.size()])
	ok(V("late0").cover == L(3).covers[1] and V("late0").visible, "late0 used layer3's other cover")
	ok(bt.interface.find_child("rollTurnButton", true, false).text == "행동 종료" and m.turnCount == 2 and bt.interface.hud.visible, "turn text apart from button")
	V("late0").settle(L(5).covers[0]); btn(); await waitTurn()
	ok(f.waiting.size() == 0, "waiting one came when free, layer4 one came on turn 3: %d" % f.waiting.size())
	btn(); await waitTurn(); ok(is_instance_valid(bt) and m.turnCount == 4, "turn 4 still on")
	btn(); await waitTurn(); await frames(30)
	ok(not is_instance_valid(bt), "after turn 4 passed -> exit battle")
	# 도주 두 명
	await open("res://battle/battleClass/testBattle.tscn", func(p):
		p.get_node("corridor").enemyExit = p.get_node("corridor/layer4")
		for n in ["vojnikRegular1","vojnikRegular2"]: p.get_node("factionRegular/"+n).maxHp = 900
		trig(p, "res://events/battleTriggerClass/trigger_escaped.gd", "limit", 1, "res://events/battleEventClass/event_exitBattle.gd")
		p.get_node("factionRebel/vojnikRebel1").role = vojnikClass.roles.RUNNER)
	btn(); await waitTurn(); await frames(30); ok(not is_instance_valid(bt), "escape limit -> exit battle")
	done()
