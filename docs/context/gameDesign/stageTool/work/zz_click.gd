extends "res://zz_base.gd"
# 화면에 실제로 그려진 것(번호 색)과 클릭 결과를 점마다 비교
const SH = "shader_type spatial; render_mode unshaded, cull_back; uniform vec4 c; uniform sampler2D t; void fragment(){ if (texture(t, UV).a < 0.3) discard; ALBEDO = c.rgb; }"
var got = null
var shown = 0
var CUT = [0.16, 0.5, 0.83]
func sec(t): await get_tree().create_timer(t).timeout
func check(stage, cur, wish, label, free_scene := true):
	var va = bt.interface.viewportAssembly; va.camera.set_process(true); va.camera.set_physics_process(true); va.setCursor(pk.get_node("corridor/" + cur), wish); await sec(1.0); va.camera.set_process(false); va.camera.set_physics_process(false); bt.interface.hud.visible = false; await frames(3)
	var ids = {}; var k = 1; var saved = []
	var things = []
	for l in pk.corridor.layers.values(): things.append_array(l.covers)
	for f in pk.factions.values(): things.append_array(f.vojniks)
	var shader = Shader.new(); shader.code = SH; var wallShader = Shader.new(); wallShader.code = SH.replace("cull_back", "cull_disabled")
	for t in things:
		var col = Color([0.0, 0.33, 0.66, 1.0][k % 4], [0.0, 0.33, 0.66, 1.0][(k / 4) % 4], [0.0, 0.33, 0.66, 1.0][(k / 16) % 4]); ids[k] = t; k += 1
		for sp in ([t.visual.spriteBack, t.visual.spriteFront] if t is coverClass else [t.visual.back, t.visual.front]):
			var m = ShaderMaterial.new(); m.shader = shader; m.set_shader_parameter("c", col); m.set_shader_parameter("t", sp.texture); sp.material_override = m; saved.append(sp)
	for w in pk.find_children("*", "wallClass", true, false):
		for sp in w.pieces: var m = ShaderMaterial.new(); m.shader = wallShader; m.set_shader_parameter("c", Color.BLACK); m.set_shader_parameter("t", sp.texture); sp.material_override = m; saved.append(sp)
	for g in pk.find_children("*", "coverGaugeClass", true, false): g.visible = false; g.set_process(false)
	await frames(3); await RenderingServer.frame_post_draw; var im = get_viewport().get_texture().get_image(); var scale = im.get_width() / get_viewport().get_visible_rect().size.x
	if label.ends_with("L3") or label.ends_with("cell4"): 
		var seen = {}
		for y in range(20, 480, 4):
			for x in range(20, 1140, 4):
				var q = im.get_pixel(int(x * scale), int(y * scale))
				for v in [q.r, q.g, q.b]:
					var kk = snappedf(v, 0.01); seen[kk] = seen.get(kk, 0) + 1
		var top = seen.keys().filter(func(z): return seen[z] > 150); top.sort(); print("CLICK levels ", top)
	var n = 0; var bad = 0; var badOld = 0; var by = {}
	va.S_vojnikClicked.disconnect(bt.manager.onVojnikClicked); va.S_coverClicked.disconnect(bt.manager.onCoverClicked)
	var cv = func(x): got = x
	va.S_vojnikClicked.connect(cv); va.S_coverClicked.connect(cv)
	var lvl = func(v): return 0 if v < CUT[0] else (1 if v < CUT[1] else (2 if v < CUT[2] else 3))
	for y in range(20, 480, 5):
		for x in range(20, 1140, 5):
			var c = im.get_pixel(int(x * scale), int(y * scale)); var id = lvl.call(c.r) + 4 * lvl.call(c.g) + 16 * lvl.call(c.b)
			if not ids.has(id): continue
			var same = true ## 가장자리는 빼고 안쪽만
			for d in [Vector2i(-3,0), Vector2i(3,0), Vector2i(0,-3), Vector2i(0,3)]: var c2 = im.get_pixel(int(x * scale) + d.x, int(y * scale) + d.y); same = same and absf(c2.r - c.r) + absf(c2.g - c.g) + absf(c2.b - c.b) < 0.05
			if not same: continue
			var want = ids[id]; if want is coverClass and want.slot != null: want = want.slot
			got = null; va.click(Vector2(x, y) - va.position); n += 1
			if got == null and shown < 5:
				shown += 1; var th = ids[id]; var sp = (th.visual.spriteBack if th is coverClass else th.visual.back); var sc = va.camera.unproject_position(th.global_position + Vector3(0, 5, 0)); var ft = va.camera.unproject_position(th.global_position)
				print("CLICK none at ", Vector2(x, y) - va.position, " head ", sc.round(), " foot ", ft.round(), " ", tag(th), " hits ", va.pickAll(Vector2(x, y) - va.position).map(func(h): return tag(h.node)))
			if got != want: bad += 1; by[tag(want) + "->" + (tag(got) if got else "none")] = by.get(tag(want) + "->" + (tag(got) if got else "none"), 0) + 1
			var o = old(va, Vector2(x, y) - va.position); if o != want: badOld += 1
	va.S_vojnikClicked.disconnect(cv); va.S_coverClicked.disconnect(cv); va.S_vojnikClicked.connect(bt.manager.onVojnikClicked); va.S_coverClicked.connect(bt.manager.onCoverClicked)
	for sp in saved: sp.material_override = null
	pass
	bt.interface.hud.visible = true; print("CLICK %-22s points %d  old wrong %d (%.1f%%)  new wrong %d (%.1f%%) %s" % [label, n, badOld, 100.0 * badOld / maxi(n, 1), bad, 100.0 * bad / maxi(n, 1), str(by).left(420)]); ok(n > 500 and bad * 50 <= n, label)
func tag(t): return ("" if t is vojnikClass else str(t.getLayer().name) + "/") + str(t.name)
func ray(va, p, mask):
	var q = PhysicsRayQueryParameters3D.create(va.camera.project_position(p, va.camera.near), va.camera.project_position(p, va.camera.far), mask); q.collide_with_areas = true; q.collide_with_bodies = false
	var r = va.camera.get_world_3d().direct_space_state.intersect_ray(q); if r.is_empty(): return null
	var nd = r.collider
	while nd != null and not (nd is vojnikClass or nd is coverClass): nd = nd.get_parent()
	return nd
func old(va, p): var h = ray(va, p, 1<<9); if h == null: h = ray(va, p, 1<<8); return h.slot if h is coverClass and h.slot != null else h
func _ready():
	var which = OS.get_cmdline_user_args()[0]
	await open("res://battle/battleClass/%s.tscn" % which); var tu = bt.interface.hud.tutorial; tu.queue.clear(); tu.begin(null)
	if which == "stage1": await check("", "cell4", Vector3(0,0,-1), "stage1 cell4"); await check("", "cell3", Vector3(0,0,-1), "stage1 cell3"); await check("", "cell1", Vector3(0,0,1), "stage1 reversed")
	elif which == "stage2": await check("", "L3", Vector3(0,0,-1), "stage2 L3"); await check("", "L2", Vector3(0,0,-1), "stage2 L2"); await check("", "M1", Vector3(1,0,0), "stage2 M1 side")
	else: await check("", "side1", Vector3(-1,0,0), "branch side1"); await check("", "cell2", Vector3(0,0,-1), "branch cell2")
	done()
