extends "res://zz_stage.gd"
func branch(p): ## 직선 4칸 + 두 번째 칸에서 오른쪽 90도로 두 칸
	var made = line(p, 4, false); var cor = p.get_node("corridor"); var mk2 = func(n, pos, deg):
		var l = load("res://battle/battleScenes/layerClass/layerClass.tscn").instantiate(); l.name = n; l.position = pos; l.rotation_degrees.y = deg
		for k in 2: var c = load("res://battle/battleScenes/coverClass/coverClass.tscn").instantiate(); c.name = "c%d" % k; c.position = Vector3([-4,4][k],-5.4,0); l.add_child(c)
		cor.add_child(l); return l
	var side1 = mk2.call("side1", made[2].position + Vector3(20,0,0), -90); var side2 = mk2.call("side2", made[2].position + Vector3(30,0,0), -90)
	made[2].junctions.append(side1); side1.junctions.assign([made[2], side2]); side2.junctions.assign([side1]); cor.entrance = made[3]
	var f = p.get_node("factionRebel"); p.get_node("factionRegular/vojnikRegular1").cover = made[3].get_node("c0"); p.get_node("factionRegular/vojnikRegular2").cover = made[3].get_node("c2"); f.get_node("vojnikRebel1").cover = made[0].get_node("c1"); f.get_node("vojnikRebel2").cover = side2.get_node("c0")
	var g = f.get_node("vojnikRebel1").duplicate(); g.name = "gun"; g.role = R.GUNNER; g.spawnTurn = 0; g.cover = side2.get_node("c1"); f.add_child(g)
	var t = load("res://events/battleTriggerClass/trigger_layerReached.gd").new(); t.layers.assign([side1]); var arr = load("res://events/battleEventClass/event_battleEventArray.gd").new(); var s = load("res://events/battleEventClass/event_spawnVojnik.gd").new(); s.vojniks.assign([g]); var ra = load("res://events/battleEventClass/event_radio.gd").new(); ra.text = "자동소총이다! 지원 요청해!"
	arr.add_child(s); arr.add_child(ra); arr.events.assign([s, ra]); t.event = arr; t.add_child(arr); p.add_child(t)
func C(n): return pk.get_node("corridor/" + n)
func _ready():
	battleHudClass.showSpeech = true
	await open("res://battle/battleClass/testBattle.tscn", branch); var va = bt.interface.viewportAssembly; var m = bt.manager; var a = V("vojnikRegular1"); var b = V("vojnikRegular2"); var g = V("gun"); var e = V("vojnikRebel2")
	var look = func(): return -va.camera.originalBasis.z
	var go = func(from, to, back): va.setCursor(from); va.setCursor(to, (to.position - from.position) * (-1 if back else 1)); return look.call()
	var good = 0; var n = 0
	for start in [false, true]: ## 보는 방향 두 가지에서 갈래로 드나들기
		for pair in [["cell2","side1"],["side1","cell2"],["side1","side2"],["side2","side1"]]:
			for back in [false, true]:
				va.setCursor(C("cell3")); if (look.call().z < 0) == start: va.camera.flip()
				var d = go.call(C(pair[0]), C(pair[1]), back); var way = (C(pair[1]).position - C(pair[0]).position).normalized() * (-1 if back else 1); n += 1; good += int(d.dot(way) > -0.3)
	ok(good == n, "camera never looks back when entering branch %d/%d" % [good, n])
	va.setCursor(C("cell3")); va.setCursor(C("cell2"), Vector3(0,0,-1)); va.setCursor(C("side1"), Vector3(1,0,0)); ok(look.call().dot(Vector3(1,0,0)) > 0.9, "forward into branch looks into branch")
	ok(not g in m.getEnemyFactions()[0].vojniks, "gunner waits"); a.settle(C("side1").covers[0]); await frames(4); ok(g in m.getEnemyFactions()[0].vojniks and bt.interface.hud.message.begins_with("자동소총"), "deep layer reached -> gunner + radio")
	b.settle(C("side1").covers[1]); a.hp = 50; b.hp = 50; a.coverGauge = 0; b.coverGauge = 0; g.adjustDirection(); await g.burst(a); ok(a.hp == 50 - g.getDamageTo(a) and b.hp == 50 and g.getDamageTo(a) >= 2, "burst hits one target once %d %d" % [a.hp, b.hp])
	## 옆구리: 적은 앞(cell3 쪽)을 보고, 다른 조가 옆 갈래에서 쏨
	var x = V("vojnikRebel1"); x.hp = 9; x.settle(C("cell2").covers[1]); b.settle(C("cell3").covers[0]); x.place(true)
	ok(b.getDamageTo(x) == 1 and a.getDamageTo(x) == 2 and x.getDamageTo(a) == (1 if a.isCoveredFrom(x.getLayer()) else 2), "flank doubles: front %d side %d enemy %d" % [b.getDamageTo(x), a.getDamageTo(x), x.getDamageTo(a)])
	done()
