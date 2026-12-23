extends "res://zz_base.gd"
var R = vojnikClass.roles
var P = vojnikClass.plans
func prep(p):
	var cor = p.get_node("corridor")
	var lay = cor.get_node("layer2"); var vo = p.get_node("factionRebel/vojnikRebel1"); var cap = p.get_node("factionRegular/vojnikRegular1")
	var made = []
	for i in 6:
		var l = load("res://battle/battleScenes/layerClass/layerClass.tscn").instantiate(); l.name = "cell%d" % i; l.position = Vector3(0,0,-10*(5-i))
		for k in 3:
			var c = load("res://battle/battleScenes/coverClass/coverClass.tscn").instantiate(); c.name = "c%d" % k; c.position = Vector3(-6+6*k,-5.4,0); l.add_child(c)
		made.append(l)
	for i in 6:
		var a:Array[layerClass] = []
		if i > 0: a.append(made[i-1])
		if i < 5: a.append(made[i+1])
		made[i].junctions = a
	for c in cor.get_children(): cor.remove_child(c); c.free()
	for l in made: cor.add_child(l)
	cor.entrance = made[4]; cor.enemyExit = made[0]
	p.get_node("factionRegular/vojnikRegular2").free()
	cap.cover = made[4].get_node("c1"); cap.maxHp = 4; cap.fireRange = 3
	var f = p.get_node("factionRebel")
	var n = 0
	for e in [[1,R.RUNNER],[1,R.SHOOTER],[2,R.SHOOTER],[3,R.RUNNER],[4,R.SHOOTER],[4,R.SHOOTER]]:
		var v = vo.duplicate(); v.name = "e%d" % n; v.spawnTurn = e[0]; v.role = e[1]; v.cover = made[2].get_node("c%d" % (n % 3)); f.add_child(v); n += 1
	for x in ["vojnikRebel1","vojnikRebel2"]: f.get_node(x).free()
	for t in p.get_children(): if t is battleTriggerClass: p.remove_child(t); t.free()
func idle():
	for i in 4000:
		if not bt.manager.busy and bt.manager.phase == bt.manager.phases.PLAYER: return true
		if bt.manager.playerFaction.vojniks.is_empty(): return false
		await get_tree().process_frame
	print("STUCK"); return false
func danger(cap, atLayer, gauge)->float: return 0.0
var caught:int = 0
func best(cap):
	var foes = cap.getTargets(); var pickd = null; var sc = -1
	for v in foes:
		var s = 0
		if v.plan == P.AIM: s = 4
		elif v.role == R.RUNNER: s = 10 if caught == 0 else 0
		else: s = 1
		if v.hp == 1: s += 1
		if s > sc: sc = s; pickd = v
	return pickd
func moves(cap):
	var r = []
	for l in cap.getLayer().junctions:
		var c = l.getEmptyCover()
		if c != null: r.append(c)
	return r
func play(pol)->Dictionary:
	await open("res://battle/battleClass/stage1.tscn", func(p): (func(): for t in p.get_children(): if t is battleTriggerClass: p.remove_child(t); t.free()).call())
	var m = bt.manager; var cap = m.playerFaction.vojniks[0]; var f = m.getEnemyFactions()[0]; var moved = 0; var maxaim = 0
	caught = 0
	while m.turnCount <= 6:
		var aim = 0
		for v in f.vojniks: aim += int(v.plan == P.AIM)
		maxaim = maxi(maxaim, aim)
		var t = best(cap); var mv = moves(cap); var act = ""
		if pol == "stay": act = "shoot"
		elif pol == "move": act = "move"
		else:
			var bad = cap.coverGauge <= 2 and aim > 0
			act = "move" if bad and not (t != null and t.role == R.RUNNER and caught == 0) else "shoot"
			if randf() < {"good":0.0,"novice":0.4, "novice20":0.2}[pol]: act = ["move","shoot","none"].pick_random()
		if act == "shoot" and t != null: 
			var wasRunner = t.role == R.RUNNER and t.hp <= cap.getDamageTo(t)
			await m.orderShoot(cap, t)
			caught += int(wasRunner)
		elif act == "move" and not mv.is_empty(): moved += 1; await m.orderMove(cap, mv.pick_random())
		m.rollTurn()
		if not await idle(): break
	var alive = not m.playerFaction.vojniks.is_empty()
	var r = {"win": alive and f.escapedCount < 2, "alive": alive, "esc": f.escapedCount, "hp": cap.hp if alive else 0, "moved": moved, "aim": maxaim, "turn": m.turnCount}
	bt.unloadBattle(); await frames(2); var old = bt; get_tree().current_scene = null; old.queue_free(); Global.pageStack.clear(); await frames(2)
	return r
func _ready():
	Engine.time_scale = 100; Engine.max_fps = 0
	var pol = OS.get_cmdline_user_args()[0]; var t0 = Time.get_ticks_msec(); var n = 0; var w = 0; var dead = 0; var esc2 = 0; var mv = 0; var aimmax = 0
	while Time.get_ticks_msec() - t0 < 24000 and n < 300:
		var r = await play(pol); n += 1; w += int(r.win); dead += int(not r.alive); esc2 += int(r.esc >= 2); mv += r.moved; aimmax = maxi(aimmax, r.aim)
	print("RESULT %s: n %d win %.0f%% dead %.0f%% both escaped %.0f%% moves/game %.1f max aiming %d" % [pol, n, 100.0*w/n, 100.0*dead/n, 100.0*esc2/n, float(mv)/n, aimmax])
	get_tree().quit()
