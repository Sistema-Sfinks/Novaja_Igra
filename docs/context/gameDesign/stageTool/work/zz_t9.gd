extends "res://zz_base.gd"
var P = vojnikClass.plans
const VS = preload("res://battle/battleScenes/vojnikClass/vojnikClass.tscn")
const SPAWN = preload("res://events/battleEventClass/event_spawnVojnik.gd")
const PASSED = preload("res://events/battleTriggerClass/trigger_turnPassed.gd")
const ELIM = preload("res://events/battleTriggerClass/trigger_enemyEliminated.gd")
const ARR = preload("res://events/battleEventClass/event_battleEventArray.gd")
const EXIT = preload("res://events/battleEventClass/event_exitBattle.gd")
const CUT = preload("res://events/battleEventClass/event_runCutScene.gd")
func mk(p, n, cov):
	var v = VS.instantiate(); v.name = n; v.spawnTurn = 0; v.cover = p.get_node(cov); p.get_node("factionRebel").add_child(v); return v
func trig(p, t, e, at := -1):
	t.event = e; t.add_child(e); p.add_child(t)
	if at >= 0: p.move_child(t, at)
func turn():
	bt.manager.rollTurn()
	for i in 600:
		await get_tree().process_frame
		if not is_instance_valid(bt) or bt.manager.phase == bt.manager.phases.PLAYER: return
func _ready():
	await open("res://battle/battleClass/testBattle.tscn", func(p):
		for n in ["vojnikRegular1","vojnikRegular2"]:
			p.get_node("factionRegular/"+n).fireRange = 3; p.get_node("factionRegular/"+n).maxHp = 400
		p.get_node("factionRebel").shootLimits.assign([9])
		p.get_node("trigger_battleStarted").free() # 시작 컷신 대신 이벤트 묶음에서 틂
		var a = mk(p, "evA", "corridor/layer2/cover2"); var b = mk(p, "evB", "corridor/layer3/cover2"); var c = mk(p, "evC", "corridor/layer3/cover2")
		# 2턴이 시작될 때: 병력 등장 + 컷신
		var t = PASSED.new(); t.turns = 1
		var arr = ARR.new(); var s = SPAWN.new(); s.vojniks.assign([a]); var cs = CUT.new(); cs.cutSceneStringName = &"testcuts"
		arr.add_child(s); arr.add_child(cs); arr.events.assign([s, cs]); trig(p, t, arr)
		# 전멸하면 2차 등장, 승리보다 위
		p.get_node("trigger_enemyTerminated").free()
		var e1 = ELIM.new(); var s2 = SPAWN.new(); s2.vojniks.assign([b, c]); trig(p, e1, s2)
		var e2 = ELIM.new(); trig(p, e2, EXIT.new()))
	var m = bt.manager; var f = m.pack.factions[1]; var a = V("evA"); var b = V("evB"); var c = V("evC")
	ok(f.vojniks.size() == 2 and f.waiting.size() == 3 and not a.visible, "event-only units hidden at start")
	await turn()
	ok(m.turnCount == 2 and a in f.vojniks and a.visible and a.cover.slot == a, "turn2: spawned by event")
	ok(a.plan == P.AIM and a.visual.front.texture == a.shotfront, "planned in the same turn, plan %d" % a.plan)
	ok(not is_instance_valid(bt.interface.cutScenes[&"testcuts"]) or bt.interface.cutScenes[&"testcuts"].visible, "cutscene in same event array")
	await turn(); ok(m.turnCount == 3, "next turn ok"); await frames(5)
	ok(f.waiting.size() == 2 and b not in f.vojniks, "2nd wave still waiting")
	for v in f.vojniks.duplicate(): v.takeHit(99)
	ok(f.checkEmpty(), "event-only units do not block elimination")
	await frames(4)
	ok(is_instance_valid(bt) and bt.battlePack != null and b in f.vojniks and c in f.vojniks, "elimination -> 2nd wave, not victory")
	ok(b.cover != c.cover and b.cover.slot == b and c.cover.slot == c and c.getLayer() == L(3), "same cover given: second one takes another in the layer")
	ok(b.plan == P.HOLD, "mid-turn spawn waits this turn")
	await turn(); ok(b.plan != P.HOLD or c.plan != P.HOLD, "acts from next turn")
	for v in f.vojniks.duplicate(): v.takeHit(99)
	await frames(40); ok(not is_instance_valid(bt), "2nd elimination -> left battle")
	done()
