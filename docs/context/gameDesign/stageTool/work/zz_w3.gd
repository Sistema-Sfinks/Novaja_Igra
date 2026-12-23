extends "res://zz_stage.gd"
const S = preload("res://battle/battleScenes/tutorial/tutorialStepClass.gd")
var W = DisplayServer.get_name() != "headless"
func st(p, t, spot, goal, target = null, nx = null): var s = S.new(); s.text = t; s.spot = spot; s.goal = goal; s.target = target; s.next = nx; p.add_child(s); return s
var first
func while_move(q, ev): ## steps under event, which is freed after trigger
	while q != null: q.get_parent().remove_child(q); ev.add_child(q); q = q.next
func _ready():
	battleHudClass.showSpeech = true
	await open("res://battle/battleClass/testBattle.tscn", func(p):
		mission1(p); var cap = p.get_node("factionRegular/vojnikRegular1"); var e = p.get_node("factionRebel/e0"); var P_ = S.spots; var G_ = S.goals
		var s5 = st(p, "네모난 칸이 엄폐다. 쏘면 줄고, 오래 있어도 준다.", P_.GAUGE, G_.CLICK, cap)
		var s4 = st(p, "점을 누르면 그쪽을 본다.", P_.LAYERONMAP, G_.LOOK, p.get_node("corridor/cell3"), s5)
		var s3 = st(p, "차례를 넘긴다.", P_.ENDKEY, G_.ENDTURN, null, s4)
		var s2 = st(p, "총을 겨눈 놈은 쏜다.\n먼저 맞히면 못 쏜다.", P_.VOJNIK, G_.SHOOT, e, s3)
		first = st(p, "너 자신을 고른다.", P_.VOJNIK, G_.SELECT, cap, s2)
		p.get_node("trigger_battleStarted").free(); var t = load("res://events/battleTriggerClass/trigger_battleStarted.gd").new(); var arr = load("res://events/battleEventClass/event_battleEventArray.gd").new(); var ev = load("res://events/battleEventClass/event_showTutorial.gd").new(); ev.step = first; var g = load("res://events/battleEventClass/event_setGoal.gd").new(); g.text = "지원이 올 때까지 놈들을 붙잡아 둔다."
		arr.add_child(ev); arr.add_child(g); arr.events.assign([ev, g]); var q = first; while_move(q, ev); t.event = arr; t.add_child(arr); p.add_child(t))
	dressAll(); await get_tree().create_timer(0.8).timeout
	var m = bt.manager; var h = bt.interface.hud; var tu = h.tutorial; var cap = m.playerFaction.vojniks[0]; var e = V("e0")
	ok(tu.step == first and tu.visible and h.goal != "", "starts with battle, goal set"); if W: await shot("tut1")
	await clickAt(battleHudClass.ENDKEY.get_center()); await frames(3); ok(m.turnCount == 1 and m.phase == m.phases.PLAYER, "outside of hole is blocked")
	await clickAt(tu.getHole().get_center()); await frames(3); ok(m.selected == cap and tu.step.goal == S.goals.SHOOT, "1 select -> 2"); if W: await shot("tut2")
	await clickAt(tu.getHole().get_center()); await get_tree().create_timer(0.6).timeout; ok(e.hp == 1 and tu.step.goal == S.goals.ENDTURN, "2 shoot -> 3")
	await clickAt(tu.getHole().get_center())
	for i in 900:
		await get_tree().process_frame
		if tu.step.goal == S.goals.LOOK: break
	ok(m.turnCount == 2, "3 end turn -> 4"); await clickAt(tu.getHole().get_center()); await get_tree().create_timer(0.8).timeout; print("cursor ", bt.interface.viewportAssembly.layerCursor.name, " hole ", tu.getHole()); ok(bt.interface.viewportAssembly.layerCursor == cap.getLayer() and tutorialClass.FIELD.encloses(tu.getHole()) and tu.step.spot == S.spots.GAUGE, "4 look -> 5"); if W: await shot("tut5")
	await clickAt(Vector2(600, 100)); await frames(2); ok(tu.step == null and not tu.visible, "5 click ends")
	h.say("무전이 안 터진다!", 0.4); await frames(2); ok(h.message != "", "radio line"); if W: await shot("radio")
	await get_tree().create_timer(0.6).timeout; ok(h.message == "", "radio line fades to goal"); done()
