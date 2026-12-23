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
func drop(p): ## 추격과 안내, 승패 트리거를 떼고 전투만
	for t in p.get_children(): if t is battleTriggerClass: p.remove_child(t); t.free()
func play(pol, path, turns)->Dictionary:
	await open(path, drop); var m = bt.manager; m.busy = false; var cap = m.playerFaction.vojniks[0]; var f = m.getEnemyFactions()[0]; var acts = 0; caught = 9
	var left = func(): return f.vojniks.size() + f.get_children().filter(func(v): return v is vojnikClass and not v in f.vojniks and v.spawnTurn > m.turnCount).size()
	while m.turnCount <= turns and left.call() > 0:
		var aim = f.vojniks.filter(func(v): return v.plan == P.AIM).size(); var t = best(cap); var mv = moves(cap); var act = "shoot"
		if pol == "careful" and cap.coverGauge <= 1 and aim > 1: act = "move"
		if randf() < {"good":0.0,"careful":0.0,"novice":0.4,"novice20":0.2}[pol]: act = ["move","shoot","none"].pick_random()
		if act == "shoot" and t != null: await m.orderShoot(cap, t)
		elif (act == "move" or t == null) and act != "none" and not mv.is_empty(): await m.orderMove(cap, mv.pick_random() if t != null else mv[0])
		if left.call() == 0: break
		m.rollTurn()
		if not await idle(): break
	var alive = not m.playerFaction.vojniks.is_empty(); var win = alive and left.call() == 0
	var r = {"win": win, "alive": alive, "hp": cap.hp if alive else 0, "turn": m.turnCount}
	bt.unloadBattle(); await frames(2); var old = bt; get_tree().current_scene = null; old.queue_free(); Global.pageStack.clear(); await frames(2)
	return r
func _ready():
	Engine.time_scale = 100; Engine.max_fps = 0; var a = OS.get_cmdline_user_args(); var t0 = Time.get_ticks_msec(); var n = 0; var w = 0; var dead = 0; var hp = 0; var tn = 0
	while Time.get_ticks_msec() - t0 < 30000 and n < 300:
		var r = await play(a[0], a[1], int(a[2])); n += 1; w += int(r.win); dead += int(not r.alive); if r.win: hp += r.hp; tn += r.turn
	print("RESULT %s %-9s n %d win %.0f%% dead %.0f%% timeout %.0f%% | win: hp %.1f turn %.1f" % [a[1].get_file(), a[0], n, 100.0*w/n, 100.0*dead/n, 100.0*(n-w-dead)/n, float(hp)/maxi(w,1), float(tn)/maxi(w,1)]); get_tree().quit()
