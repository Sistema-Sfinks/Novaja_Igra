extends "res://zz_base.gd"
var P = vojnikClass.plans
func btn(): bt.interface.find_child("rollTurnButton", true, false).button_down.emit()
func waitTurn():
	for i in 600:
		await get_tree().process_frame
		if bt.manager.phase == bt.manager.phases.PLAYER: return
func _ready():
	await open("res://battle/battleClass/testBattle.tscn", func(p):
		for n in ["vojnikRegular1","vojnikRegular2"]:
			p.get_node("factionRegular/"+n).fireRange = 3
			p.get_node("factionRegular/"+n).maxHp = 400
		p.get_node("corridor").enemyExit = p.get_node("corridor/layer4"))
	var m = bt.manager
	var r1 = V("vojnikRegular1"); var r2 = V("vojnikRegular2"); var b1 = V("vojnikRebel1"); var b2 = V("vojnikRebel2")
	b1.hp = 100; b2.hp = 100
	ok(b1.plan == P.ADVANCE and b2.plan == P.AIM, "first plans: far advances, near aims %d %d" % [b1.plan, b2.plan])
	ok(b2.visual.front.texture == b2.shotfront and is_equal_approx(b1.visual.rotation_degrees.z, 8), "poses")
	ok((-b1.global_basis.z).z > 0.99 and (-r1.global_basis.z).z < -0.99, "directions")
	await m.orderShoot(r1, b2); ok(b2.plan == P.HOLD and b2.visual.front.texture == b2.idlefront, "hit cancels plan and pose")
	btn(); ok(m.phase == m.phases.ENEMY, "enemy phase"); m.select(r2); ok(m.selected == null, "locked during enemy phase"); btn()
	await waitTurn()
	ok(m.turnCount == 2 and b1.getLayer() == L(3), "advanced to layer3, turn %d" % m.turnCount)
	ok(not r1.acted, "acted reset")
	ok(b1.plan == P.AIM and b2.plan == P.AIM, "turn2 limit 2: both aim")
	# 피해서 놓치게
	m.pack.factions[1].shootLimits.assign([1]); m.pack.factions[1].planTurn(3)
	var aims = 0
	for v in [b1,b2]: aims += int(v.plan == P.AIM)
	ok(aims == 1 and b2.plan == P.AIM, "limit 1: only nearest aims")
	# 확률: 겨눈 대상 뽑기와 명중률
	r1.shotThisTurn = true
	var c = {r1:0, r2:0}
	for i in 20000: c[b2.pickTarget()] += 1
	ok(absf(c[r1]/20000.0 - 4.0/7.0) < 0.02, "weight same distance, one shot: %.3f (4/7=0.571)" % (c[r1]/20000.0))
	r1.settle(L(2).covers[0]); c = {r1:0, r2:0}
	for i in 20000: c[b1.pickTarget()] += 1
	ok(absf(c[r1]/20000.0 - 4.0/5.0) < 0.02, "near+shot vs far: %.3f (4/5)" % (c[r1]/20000.0))
	r1.movedThisTurn = true; pass
	# 도주
	b1.role = vojnikClass.roles.RUNNER; m.finishTurn()
	ok(b1.plan == P.ESCAPE and (-b1.global_basis.z).z < -0.99, "escape pose shows back")
	btn(); await waitTurn(); ok(b1.getLayer() == L(4) and b1.plan == P.ESCAPE, "ran to exit layer")
	btn(); await waitTurn(); ok(not is_instance_valid(b1) and m.pack.factions[1].escapedCount == 1, "escaped counted")
	# 적을 지나치면 돌아보나
	r2.settle(L(4).covers[0]); r1.settle(L(1).covers[0]); b2.settle(L(2).covers[0])
	r2.adjustDirection(); ok((-r2.global_basis.z).z > 0.99, "ally past enemy turns around")
	ok((-b2.global_basis.z).z > 0.99, "enemy faces nearest ally")
	# 적 턴 중에 전원 쓰러짐 → 전투 나가기
	r1.hp = 1; r2.hp = 1; r1.settle(L(3).covers[0])
	m.pack.factions[1].shootLimits.assign([9]); m.finishTurn()
	for i in 40:
		if not is_instance_valid(bt) or bt.battlePack == null: break
		if m.phase == m.phases.PLAYER: btn()
		await frames(8)
	await frames(200)
	print("left battle: ", not is_instance_valid(bt))
	done()
