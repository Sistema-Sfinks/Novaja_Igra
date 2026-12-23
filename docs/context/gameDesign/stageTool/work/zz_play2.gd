extends "res://zz_base.gd"
var R = vojnikClass.roles
var P = vojnikClass.plans
var thrown = 0; var dropped = 0
func prep(p):
	for t in ["win","lose"]: var n = p.get_node(t); p.remove_child(n); n.free()
func layer(n): return pk.get_node("corridor/" + n)
func slotOf(l): return l.getEmptyCover()
func col(v): return "L" if v.name in ["sergeant","patrol1"] else "R"
func act(v, pol):
	var m = bt.manager; var f = m.getEnemyFactions()[0]; var here = v.getLayer()
	var noise = {"good":0.0,"novice":0.35,"novice20":0.2,"rush":0.0,"rushnov":0.3,"careful":0.08}[pol]
	if randf() < noise:
		var k = randi() % 3
		if k == 0: return
		if k == 1:
			var ls = here.junctions.filter(func(l): return slotOf(l) != null)
			if ls.size(): await m.orderMove(v, slotOf(ls.pick_random()))
			return
		var ts = v.getTargets()
		if ts.size(): await m.orderShoot(v, ts.pick_random())
		return
	if m.hasGrenade(here):
		var ls = here.junctions.filter(func(l): return slotOf(l) != null and not m.hasGrenade(l)); 
		if ls.size(): ls.sort_custom(func(a, b): return danger(a) < danger(b)); await m.orderMove(v, slotOf(ls[0])); return
	var best = null; var sc = -1.0
	for t in v.getTargets():
		var d = v.getDamageTo(t); var s = 1.0 + (10.0 if t.plan == P.THROW else 0.0) + (4.0 if t.plan == P.AIM else 0.0) + (3.0 if d >= t.hp else 0.0) + d
		if s > sc: sc = s; best = t
	if best != null: await m.orderShoot(v, best); return
	var rows = {"L":3,"R":3}
	for u in m.playerFaction.vojniks: if String(u.getLayer().name).substr(0,1) in ["L","R"]: var c = String(u.getLayer().name).substr(0,1); rows[c] = mini(rows[c], int(String(u.getLayer().name).substr(1)))
	var goal = null; var c = col(v) if not pol.begins_with("rush") else "L"; var nm = String(here.name)
	if f.vojniks.size() > 0 and (rows["L"] <= 1 or rows["R"] <= 1): goal = here.firstSteps.get(v.getNearestFoe().getLayer())
	elif nm.begins_with(c): var r = int(nm.substr(1)); if r > 1 and (pol.begins_with("rush") or rows["R" if c == "L" else "L"] <= r): goal = layer(c + str(r - 1))
	elif nm.begins_with("E"): goal = here.junctions[0]
	else: goal = here.firstSteps.get(layer(c + "2"))
	if goal == null or goal == here or m.hasGrenade(goal) or slotOf(goal) == null: return
	await m.orderMove(v, slotOf(goal))
func danger(l): var n = 0; for e in bt.manager.getEnemyFactions()[0].vojniks: n += int(e.getLayer().distances.get(l, 9) <= 2 and e.getLayer().straights[l]); return n
func play(pol)->Dictionary:
	await open(OS.get_cmdline_user_args()[2], prep); var m = bt.manager; var f = m.getEnemyFactions()[0]; var dead = false
	while m.turnCount < 30:
		if m.support.isReady():
			var bl = null; var bn = 0
			for l in pk.corridor.layers.values():
				var n = 0
				for c in l.covers: if c.slot != null: n += (1 if c.slot.faction == f else -9)
				if n > bn: bn = n; bl = l
			if bl != null: m.support.toggleAim(); m.support.choose(bl)
		for v in m.playerFaction.vojniks.duplicate():
			if is_instance_valid(v) and not v.acted: await act(v, pol)
		if f.checkEmpty(): break
		var t = m.turnCount; var g0 = m.grenades.size(); m.rollTurn(); var n = 0
		while (m.turnCount == t or m.isLocked()) and n < 5000:
			if m.playerFaction.vojniks.size() <= 1: dead = true; break
			await get_tree().process_frame; n += 1
		if dead or n >= 5000: break
		if f.checkEmpty(): break
	var left = m.playerFaction.vojniks.size(); var hp = 0
	for v in m.playerFaction.vojniks: hp += v.hp
	var r = {"win": left > 1 and f.checkEmpty(), "left": left, "hp": hp, "turn": m.turnCount, "amb": m.ambushCount}
	bt.unloadBattle(); await frames(2); var old = bt; get_tree().current_scene = null; old.queue_free(); Global.pageStack.clear(); await frames(2)
	return r
func _ready():
	Engine.time_scale = 100; Engine.max_fps = 0; var a = OS.get_cmdline_user_args(); var pol = a[0]; vojnikClass.dropChance = float(a[1]); var t0 = Time.get_ticks_msec(); var n = 0; var w = 0; var s = {"left":0,"hp":0,"turn":0,"amb":0}
	while Time.get_ticks_msec() - t0 < 40000 and n < 200:
		var r = await play(pol); n += 1; w += int(r.win)
		for k in s: s[k] += r[k]
	print("RESULT ", OS.get_cmdline_user_args()[2].get_file(), " %-8s drop %.1f n %d win %.0f%% left %.1f hp %.1f turns %.1f ambush %.1f" % [pol, float(a[1]), n, 100.0*w/n, float(s.left)/n, float(s.hp)/n, float(s.turn)/n, float(s.amb)/n]); get_tree().quit()
