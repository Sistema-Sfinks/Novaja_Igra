extends "res://zz_base.gd"
func _ready():
	await open("res://battle/battleClass/testBattle.tscn", func(p):
		for n in ["vojnikRegular1","vojnikRegular2"]:
			p.get_node("factionRegular/"+n).fireRange = 3
			p.get_node("factionRegular/"+n).maxHp = 4)
	var m = bt.manager
	var a = bt.interface.viewportAssembly
	var r1 = V("vojnikRegular1"); var r2 = V("vojnikRegular2"); var b1 = V("vojnikRebel1"); var b2 = V("vojnikRebel2")
	ok(r1.hp == 4 and b1.hp == 2, "hp %d %d" % [r1.hp, b1.hp])
	ok(r1.canShoot(b1) and r1.canShoot(b2) and not b1.canShoot(r1), "range 3 vs 2")
	ok(not b1.canShoot(b2) , "far/bent blocked")
	await clickAt(screen(r1))
	ok(b1.visual.front.modulate != Color.WHITE, "target tint"); ok(L(2).covers[0].visual.spriteBack.modulate != Color.WHITE and L(3).covers[0].visual.spriteBack.modulate == Color.WHITE, "movable tint only 1 step")
	a.setCursor(L(2)); await frames(60); await get_tree().physics_frame
	await clickAt(screen(L(2).covers[0],1.5) + Vector2(-60,-10))
	var o1 = V("corridor").get_node("layer1/cover1")
	ok(r1.cover == L(2).covers[0] and o1.slot == null and r1.acted, "moved by click")
	ok(m.busy, "busy while moving")
	await r1.wait(0.5)
	ok(not m.busy and r1.position.distance_to(L(2).covers[0].global_position) < 0.4, "arrived, not busy")
	await clickAt(screen(L(2).covers[0],1.0)); await m.orderShoot(r2, b1)
	ok(b1.hp == 1 and r2.acted, "shot 1 hp %d" % b1.hp)
	ok(not r2.canMoveTo(r1.cover), "occupied refused")
	a.setCursor(L(4)); await frames(60); await get_tree().physics_frame
	m.select(r2); var h = b1.hp; await clickAt(screen(b1)); await r1.wait(0.1)
	ok(b1.hp == h, "acted cannot shoot again")
	r2.acted = false; m.select(r2); await clickAt(screen(b1)); await r2.wait(0.6)
	ok(not is_instance_valid(b1) and L(4).covers[0].slot == null and V("factionRebel").vojniks.size() == 1, "two shots kill, cover emptied")
	ok(not m.busy, "not busy after kill")
	r2.acted = false; await m.orderShoot(r2, b2); r2.acted = false; m.orderShoot(r2, b2); ok(m.busy, "busy at last shot")
	ok(pk.factions[1].checkEmpty(), "all down -> checkEmpty")
	await frames(40)
	ok(bt.battlePack == null and not m.busy and m.pack == null, 'win -> unloaded cleanly, busy reset')
	print("stg1 ", Global.stg1, " pack ", bt.battlePack)
	done()
