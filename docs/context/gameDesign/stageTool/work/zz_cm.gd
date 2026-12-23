extends "res://zz_base.gd"
var va; var cam
func C(n): return pk.get_node("corridor/" + n)
func onRoad(p): ## 통로 위에 있나
	for a in pk.get_node("corridor").layers.values():
		for b in a.junctions:
			if Geometry3D.get_closest_point_to_segment(p, a.position, b.position).distance_to(p) < 0.1: return true
	return false
func run(from, to, wish, flip = false): ## [90% 시간, 멈춘 시간, 한 프레임 최대 회전, 통로를 벗어났나, 출발 첫 프레임의 비율]
	va.setCursor(C(from), Vector3(1,0,0) if from == "M2" else Vector3(0,0,-1)); await sec(2.5); cam.sway = Vector3.ZERO
	var p0 = cam.pivot; var y0 = cam.yaw
	if flip: cam.flip()
	else: va.setCursor(C(to), wish)
	var whole = cam.measure(cam.route); var turn = absf(angle_difference(y0, cam.getYawOf(cam.originalBasis))); var t = 0.0; var t90 = -1.0; var t50 = -1.0; var maxTurn = 0.0; var off = false; var early = -1.0
	while cam.isMoving():
		var y = cam.yaw; await get_tree().process_frame; t += get_process_delta_time()
		maxTurn = maxf(maxTurn, absf(angle_difference(y, cam.yaw)) / get_process_delta_time()); off = off or not onRoad(cam.pivot)
		var lm = cam.measure(cam.route) / whole if whole > 0.1 else -1.0; var lt = absf(angle_difference(cam.yaw, cam.getYawOf(cam.originalBasis))) / turn if turn > 0.05 else -1.0
		var lead = 1 - (minf(lm, lt) if lm >= 0 and lt >= 0 else maxf(lm, lt)); var left = maxf(lm, lt)
		if early < 0 and t >= 0.049: early = lead
		if t50 < 0 and left < 0.5: t50 = t
		if t90 < 0 and left < 0.1: t90 = t
	return [t90 if t90 > 0 else t, t, rad_to_deg(maxTurn), off, early, t50]
func sec(s): 
	var t = 0.0
	while t < s: await get_tree().process_frame; t += get_process_delta_time()
func _ready():
	await open("res://battle/battleClass/stage2.tscn"); var tu = bt.interface.hud.tutorial; tu.queue.clear(); tu.begin(null); va = bt.interface.viewportAssembly; cam = va.camera
	var names = {"step": ["L3","L2",Vector3(0,0,-1)], "branch": ["L2","M2",Vector3(1,0,0)], "far": ["L3","R0",Vector3(0,0,-1)], "out": ["M2","R2",Vector3(0,0,-1)]}
	for k in names:
		var r = await run(names[k][0], names[k][1], names[k][2]); print("CM %s in 0.05s %d%% half %.2f t90 %.2f stop %.2f turn %d/s" % [k, r[4] * 100, r[5], r[0], r[1], r[2]])
		ok(not r[3], k + " stays inside corridors"); ok(r[4] > (0.08 if k == "far" else 0.3), k + " reacts at once"); ok(r[0] < {"step": 0.3, "branch": 0.42, "far": 0.75, "out": 0.42}[k] and r[0] > 0.18, k + " short but readable"); ok(cam.pivot.distance_to(C(names[k][1]).position) < 0.6, k + " arrives")
	var f = await run("L2", "", Vector3.ZERO, true); print("CM flip in 0.05s %d%% half %.2f t90 %.2f stop %.2f turn %d/s" % [f[4] * 100, f[5], f[0], f[1], f[2]]); ok(f[2] < 600 and f[0] < 0.5 and f[4] > 0.1, "flip reacts at once but is not a jump")
	va.setCursor(C("L3"), Vector3(0,0,-1)); await sec(2.5); va.setCursor(C("L2"), Vector3(0,0,-1)); await sec(0.06); var mid = cam.pivot; va.setCursor(C("L3"), Vector3(0,0,-1)); await sec(0.1)
	ok(cam.pivot.distance_to(C("L3").position) < mid.distance_to(C("L3").position) + 0.3, "turning back midway goes straight back"); await sec(1.5); ok(cam.pivot.distance_to(C("L3").position) < 0.1 and cam.edge == ([C("L3"), C("L3")] as Array[layerClass]), "rests on the layer")
	va.setCursor(C("L2")); await sec(0.05); va.setCursor(C("L1")); await sec(0.05); ok(cam.trail[0].name == "L3" and cam.trail[-1].name == "L1", "trail remembers where it left: " + str(cam.trail.map(func(l): return l.name)))
	va.setCursor(C("L2"), Vector3(0,0,-1)); await sec(1.0); va.setCursor(C("L2"), Vector3(0,0,1)); await sec(0.02); va.setCursor(C("L2")); cam.flip(); await sec(0.5); ok(cam.pivot.is_finite() and is_finite(cam.yaw) and cam.position.is_finite() and cam.pivot.distance_to(C("L2").position) < 0.1, "choosing the same layer again is harmless")
	var m = bt.manager; for v in m.playerFaction.vojniks: v.hp = 60
	V("sergeant").settle(C("L2/cover1")); va.setCursor(C("R3")); await sec(2.5); m.rollTurn(); var moved = false; var still = null; var n = m.ambushCount
	for i in 6000:
		moved = moved or cam.isMoving()
		if m.ambushCount > n: still = not cam.isMoving(); break
		await get_tree().process_frame
	ok(moved and still == true and va.layerCursor.name == "L2", "ambush shot waits for the camera (%s %s %s)" % [moved, still, va.layerCursor.name])
	m.phase = m.phases.PLAYER; va.setCursor(C("L3")); await sec(0.05); va.setCursor(C("R0")); await sec(0.05); var mid2 = cam.isMoving(); bt.exitBattle(); await sec(0.4); ok(mid2 and not is_instance_valid(pk), "leaving the battle mid-move is harmless")
	done()
