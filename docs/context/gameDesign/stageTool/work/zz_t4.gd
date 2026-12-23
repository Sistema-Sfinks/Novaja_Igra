extends "res://zz_base.gd"
func _ready():
	await open()
	var m = bt.manager
	var a = bt.interface.viewportAssembly
	ok(L(1).distances[L(4)] == 3 and L(3).distances[L(5)] == 3, "bfs values")
	await clickAt(screen(V("vojnikRegular1")))
	ok(m.selected == V("vojnikRegular1"), "click ally1 selects: %s" % m.selected)
	ok(V("vojnikRegular1").visual.back.modulate != Color.WHITE, "tint on")
	await clickAt(screen(V("vojnikRegular2")))
	ok(m.selected == V("vojnikRegular2") and V("vojnikRegular1").visual.back.modulate == Color.WHITE, "switch to ally2")
	var got = []
	a.S_vojnikClicked.connect(func(v): got.append(v.name))
	a.S_coverClicked.connect(func(c): got.append(str(c.getLayer().name)+"/"+str(c.name)))
	a.S_nothingClicked.connect(func(): got.append("nothing"))
	a.setCursor(L(4)); await frames(60); await get_tree().physics_frame
	await clickAt(screen(V("vojnikRebel1")))
	ok(str(got) == "[&\"vojnikRebel1\"]", "enemy behind its cover is clickable %s" % [got]); got.clear()
	await clickAt(screen(V("vojnikRebel1"),0.0) + Vector2(70,-40))
	ok(str(got) == "[&\"vojnikRebel1\"]", "edge of occupied cover -> its vojnik %s" % [got]); got.clear()
	a.setCursor(L(3)); await frames(60); await get_tree().physics_frame
	await clickAt(screen(L(3).covers[0],1.5))
	ok(got == ["layer3/cover2"], "empty cover %s" % [got]); got.clear()
	await clickAt(Vector2(576,20))
	ok(got == ["nothing"] and m.selected == null, "sky clears selection %s" % [got]); got.clear()
	# 화면에 안 보이는(카메라와 가까운 뒤 레이어) 병력은 안 눌려야 함
	a.setCursor(L(2)); await frames(60); await get_tree().physics_frame
	var hits = []
	for x in range(0,1152,16):
		for y in range(0,480,16):
			var hs = a.pickAll(Vector2(x,y)).filter(func(q): return q.node is vojnikClass); var h = hs[0].node if hs.size() else null
			if h != null and not hits.has(str(h.name)): hits.append(str(h.name))
	ok(not hits.has("vojnikRegular1") and not hits.has("vojnikRegular2"), "clipped layer1 allies not hit, seen: %s" % [hits])
	# 컷신이 떠 있으면 전장이 안 눌려야 함
	a.setCursor(L(1)); await frames(60); await get_tree().physics_frame; got.clear()
	for k in bt.interface.cutScenes:
		print("cut ", k, " alive ", is_instance_valid(bt.interface.cutScenes[k]))
		if is_instance_valid(bt.interface.cutScenes[k]): bt.interface.cutScenes[k].visible = true
	await frames(2)
	await clickAt(screen(V("vojnikRegular1")))
	ok(got == [], "cutscene blocks click %s" % [got])
	done()
