extends "res://zz_base.gd"
const SH = 90.0
const BAR = 162.0
var hud:Control; var endB; var camB; var nums = []
func tex(n:String)->Texture2D:
	var im = Image.load_from_file("res://zz_ui/%s.png" % n); im.generate_mipmaps(); return ImageTexture.create_from_image(im)
func place(t, r:Rect2):
	t.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS; hud.add_child(t); t.position = r.position; t.size = r.size; return t
func put(n:String, r:Rect2):
	var t = TextureRect.new(); t.texture = tex(n); t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; t.mouse_filter = Control.MOUSE_FILTER_STOP; return place(t, r)
func button(n:String, r:Rect2, f:Callable):
	var t = TextureButton.new(); t.texture_normal = tex(n); t.texture_pressed = tex(n + "Down"); t.ignore_texture_size = true; t.stretch_mode = TextureButton.STRETCH_SCALE; t.focus_mode = Control.FOCUS_NONE; t.pressed.connect(f); return place(t, r)
func num(v:int, x:float, red:bool):
	var s = "%2d" % v
	for i in 2:
		if s[i] == " ": continue
		var t = put("digitsRed" if red else "digitsTeal", Rect2(x + i*21, 648-BAR + 58*1.5, 21, 33)); var a = AtlasTexture.new(); a.atlas = t.texture; a.region = Rect2(int(s[i])*56, 0, 56, 88); t.texture = a; nums.append(t)
func count():
	for n in nums: n.free()
	nums.clear(); var m = bt.manager; num(m.turnCount, 42, false); num(m.playerFaction.vojniks.size(), 156, false); num(m.getEnemyFactions()[0].vojniks.size(), 270, true)
func dress(v, names:Array):
	var ims = names.map(func(n): return tex(n)); v.idleback = ims[0]; v.idlefront = ims[1]; v.shotback = ims[2]; v.shotfront = ims[3]
	for s in [v.visual.front, v.visual.back]: s.pixel_size = 0.011; s.offset = Vector2(0, -20 - 384 + 741)
	v.setPlan(v.plan)
func build(inside:bool):
	if hud: nums.clear(); hud.free()
	hud = Control.new(); bt.interface.add_child(hud); bt.interface.move_child(hud, 1); hud.set_anchors_preset(Control.PRESET_FULL_RECT); hud.mouse_filter = Control.MOUSE_FILTER_IGNORE
	put("panelTall", Rect2(0, 648-BAR, 864, BAR)); put("minimap", Rect2(864, 354, 288, 294))
	var glass = Control.new(); hud.add_child(glass); glass.position = Vector2(879, 387); glass.size = Vector2(258, 246); glass.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var mm = minimapClass.new(); glass.add_child(mm); mm.setup(pk.corridor, bt.interface.viewportAssembly); bt.interface.minimap = mm
	endB = button("keyEnd", Rect2(864-241-18, 648-BAR+82, 241, 60) if inside else Rect2(864-241-6, 648-BAR-60-4, 241, 60), bt.interface._on_roll_turn_button_button_down)
	camB = button("keyCam", Rect2(1152-132-6, 354-60-4, 132, 60), bt.interface.viewportAssembly.camera.flip)
	button("keyPause", Rect2(8, 8, 96, 64), bt.interface._on_exit_pressed)
	var l = Label.new(); l.text = "총을 겨눈 놈은 쏜다. 먼저 맞히면 못 쏜다."; l.add_theme_font_override("font", load("res://assets/fonts/KCC-KP-CheonRiMa-Normal-KP-2011KPS.ttf")); l.add_theme_font_size_override("font_size", 22); l.modulate = Color(0.86, 0.9, 0.78); hud.add_child(l); l.position = Vector2(404, 648-BAR+(28 if inside else 60))
	count()
func shot(n):
	await frames(4); await RenderingServer.frame_post_draw; get_viewport().get_texture().get_image().save_png("res://zz_shot_%s.png" % n)
func mid(c): return c.get_global_rect().get_center()
func _ready():
	await open("res://battle/battleClass/testBattle.tscn", func(p): p.get_node("factionRebel/vojnikRebel1").cover = p.get_node("corridor/layer3/cover3"))
	var sg = ["sergeant_back_shot","sergeant_front_idle","sergeant_back_shot","sergeant_front_shot"]; var m = bt.manager; var va = bt.interface.viewportAssembly
	dress(V("vojnikRegular1"), sg); dress(V("vojnikRegular2"), sg)
	for x in [["vojnikRebel1","thugA_front_shot"],["vojnikRebel2","thugB_front_shot"]]: dress(V(x[0]), [x[1],x[1],x[1],x[1]])
	for n in ["level1","level2","forMiniMap","pause"]: bt.interface.get_node(n).visible = false
	va.position.y -= SH; pk.get_node("bg").position.y -= SH
	await frames(40); build(true); await shot("hudC"); build(false); await shot("hudB2")
	for inside in [false, true]:
		build(inside); await frames(3); var t = m.turnCount; var z = va.camera.originalBasis.z.z
		await clickAt(mid(camB)); await frames(3); ok(va.camera.originalBasis.z.z * z < 0, "camera button flips (inside %s)" % inside); await clickAt(mid(camB)); await frames(60)
		await clickAt(screen(V("vojnikRegular1")) + Vector2(0, -SH)); ok(m.selected == V("vojnikRegular1"), "unit click after raising the view")
		await clickAt(mid(endB)); 
		for i in 400:
			await get_tree().process_frame
			if m.turnCount > t: break
		ok(m.turnCount == t + 1, "end button advances turn"); m.select(null)
	var mv = InputEventMouseMotion.new(); var c2 = L(2); mv.position = va.camera.unproject_position(c2.global_position) + Vector2(0, -SH); mv.global_position = mv.position; get_viewport().push_input(mv, true); await frames(3)
	var hit = va.raycast(false); ok(hit == c2, "wheel ray hits layer2: %s" % hit)
	await clickAt(Vector2(60, 40)); ok(bt.interface.battlePauseMenu.visible, "pause opens")
	done()
