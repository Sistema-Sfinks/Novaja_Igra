extends "res://zz_base.gd"
var R = vojnikClass.roles
func tx(n:String)->Texture2D: return load("res://zz_ui/%s.png" % n)
func dressCover(c, n):
	for s in [c.visual.spriteBack, c.visual.spriteFront]: s.texture = tx(n); s.pixel_size = 0.011; s.offset = Vector2(0, 244)
func dress(v, back, front, sback, sfront):
	v.idleback = tx(back); v.idlefront = tx(front); v.shotback = tx(sback); v.shotfront = tx(sfront)
	for s in [v.visual.front, v.visual.back]: s.pixel_size = 0.011; s.offset = Vector2(0, 356)
	v.setPlan(v.plan)
func dressAll():
	for l in pk.corridor.layers.values():
		var k = 0
		for c in l.covers: dressCover(c, ["drumA","pipe","drumB"][(k + l.get_index()) % 3]); k += 1
	for f in pk.factions.values():
		for v in f.vojniks + f.waiting:
			if f.factionName == "Regular": dress(v, "sergeant_back_idle", "sergeant_front_idle", "sergeant_back_shot", "sergeant_front_shot")
			else: var n = ["thugA","thugB","boss"][v.get_index() % 3]; dress(v, "thugA_back_shot", "thugA_front_idle", "thugA_back_shot", n + "_front_shot")
func line(p, n:int, walls := true): ## 직선 회랑 n칸. 0이 가장 먼 쪽
	var cor = p.get_node("corridor"); var made = []
	for i in n:
		var l = load("res://battle/battleScenes/layerClass/layerClass.tscn").instantiate(); l.name = "cell%d" % i; l.position = Vector3(0,0,-10*(n-1-i))
		for k in 3: var c = load("res://battle/battleScenes/coverClass/coverClass.tscn").instantiate(); c.name = "c%d" % k; c.position = Vector3([-5,0,5][k],-5.4,0); l.add_child(c)
		if walls: var w = load("res://battle/battleScenes/layerClass/wallClass.tscn").instantiate(); l.add_child(w)
		made.append(l)
	for i in n:
		var a:Array[layerClass] = []
		if i > 0: a.append(made[i-1])
		if i < n-1: a.append(made[i+1])
		made[i].junctions = a
	for c in cor.get_children(): cor.remove_child(c); c.free()
	for l in made: cor.add_child(l)
	if walls:
		for z in [10, -10*n]: var w = load("res://battle/battleScenes/layerClass/wallClass.tscn").instantiate(); w.position = Vector3(0,0,z); p.add_child(w)
	cor.entrance = made[n-2]; cor.enemyExit = made[0]; return made
func shot(n:String):
	await frames(4); await RenderingServer.frame_post_draw; get_viewport().get_texture().get_image().save_png("res://zz_shot_%s.png" % n)
func mission1(p):
	var made = line(p, 6); var f = p.get_node("factionRebel"); var vo = f.get_node("vojnikRebel1"); var cap = p.get_node("factionRegular/vojnikRegular1"); p.get_node("factionRegular/vojnikRegular2").free()
	cap.cover = made[4].get_node("c0"); cap.maxHp = 4; cap.fireRange = 3; var n = 0
	for e in [[1,R.SHOOTER],[1,R.SHOOTER],[1,R.SHOOTER]]: var v = vo.duplicate(); v.name = "e%d" % n; v.spawnTurn = e[0]; v.role = e[1]; v.cover = made[[2,2,1][n]].get_node("c%d" % [0,2,1][n]); f.add_child(v); n += 1
	for x in ["vojnikRebel1","vojnikRebel2"]: f.get_node(x).free()
	p.get_node("bg").visible = false; RenderingServer.set_default_clear_color(Color(0.05,0.05,0.045))
