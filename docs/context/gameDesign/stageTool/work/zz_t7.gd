extends "res://zz_base.gd"
func _ready():
	await open("res://battle/battleClass/testBattle.tscn", func(p): p.get_node("factionRegular/vojnikRegular1").fireRange = 3)
	var m = bt.manager; var r1 = V("vojnikRegular1"); var b1 = V("vojnikRebel1"); var b2 = V("vojnikRebel2")
	b1.settle(L(3).covers[0])
	var hide = []; var shoot = []
	for i in 5: hide.append(roundi(r1.getHitChance(b1)*100)); r1.updateGauge()
	ok(hide == [20,10,10,20,40], "hide only %s" % [hide])
	r1.settle(L(1).covers[0]) if r1.cover.slot == null else null
	r1.cover.slot = null; r1.settle(r1.cover)
	b1.hp = 999
	for i in 5: r1.coverGauge = maxi(r1.coverGauge-1,0); shoot.append(roundi(r1.getHitChance(b1)*100)); r1.updateGauge()
	ok(shoot == [40,40,40,80,100], "shoot every turn %s" % [shoot])
	r1.cover.slot = null; r1.settle(r1.cover); r1.shoot(b1, true); ok(r1.coverGauge == 3, "real shot costs 1")
	r1.settle(L(2).covers[0]); ok(r1.coverGauge == 4 and r1.stayed == 0, "new cover resets")
	r1.settle(L(3).covers[1]); r1.adjustDirection(); ok(r1.getHitChance(b1) == 1.0 and r1.isFlanked(), "same layer: no cover")
	r1.settle(L(1).covers[0]); r1.place(true); ok(not r1.isCoveredFrom(L(3)), "back turned: no cover")
	r1.place(false); ok(r1.isCoveredFrom(L(3)) and r1.isCoveredFrom(L(5)), "front ok (layer5 dot 0.59)")
	await frames(3); var gc = r1.find_children("*", "", true, false).filter(func(q): return q is coverGaugeClass)[0]
	ok(gc.hpLabel.text == "체력 %d" % r1.hp, "hp number"); r1.takeHit(1); await frames(3); ok(gc.hpLabel.text == "체력 %d" % r1.hp and r1.hp == r1.maxHp - 1, "hp number after hit")
	ok(gc.coverLabel.text == coverGaugeClass.getCoverText(r1), "cover number"); ok(b1.get_children().filter(func(c): return c is coverGaugeClass).is_empty(), "enemies have none")
	done()
