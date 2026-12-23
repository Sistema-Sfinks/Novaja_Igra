extends "res://zz_base.gd"
func tex(n:String)->Texture2D:
	var im = Image.load_from_file("res://zz_ui/%s.png" % n); return ImageTexture.create_from_image(im)
func dress(v, names:Array):
	var ims = names.map(func(n): return tex(n)); v.idleback = ims[0]; v.idlefront = ims[1]; v.shotback = ims[2]; v.shotfront = ims[3]
	for s in [v.visual.front, v.visual.back]: s.pixel_size = 0.011; s.offset = Vector2(0, -20 - 384 + 741)
	v.setPlan(v.plan)
func shot(n):
	await frames(4); await RenderingServer.frame_post_draw; get_viewport().get_texture().get_image().save_png("res://zz_shot_%s.png" % n)
func at(r:Rect2)->Vector2: return r.get_center() * battleHudClass.UNIT
func _ready():
	await open("res://battle/battleClass/testBattle.tscn", func(p): p.get_node("factionRebel/vojnikRebel1").cover = p.get_node("corridor/layer3/cover3"))
	var sg = ["sergeant_back_shot","sergeant_front_idle","sergeant_back_shot","sergeant_front_shot"]; var m = bt.manager; var va = bt.interface.viewportAssembly; var h = bt.interface.hud
	dress(V("vojnikRegular1"), sg); dress(V("vojnikRegular2"), sg)
	for x in [["vojnikRebel1","thugA_front_shot"],["vojnikRebel2","thugB_front_shot"]]: dress(V(x[0]), [x[1],x[1],x[1],x[1]])
	pk.get_node("bg").position.y -= battleHudClass.RAISE; h.message = "총을 겨눈 놈은 쏜다. 먼저 맞히면 못 쏜다."; V("vojnikRegular2").hp = 1
	get_window().content_scale_size = Vector2i(1152,648); get_window().size = Vector2i(1920,1080); await frames(60); await shot("hud1080"); done(); return
	var z = va.camera.originalBasis.z.z; await clickAt(at(h.CAMERAKEY)); await frames(3); ok(va.camera.originalBasis.z.z * z < 0, "camera key flips"); await clickAt(at(h.CAMERAKEY)); await frames(60)
	await clickAt(screen(V("vojnikRegular1"))); ok(m.selected == V("vojnikRegular1"), "unit click")
	var c = L(5).get_node("cover2"); await clickAt(screen(V("vojnikRebel2"))); await frames(40); ok(V("vojnikRebel2").hp == 1, "shoot branch enemy above map, hp %d" % V("vojnikRebel2").hp)
	while m.busy: await get_tree().process_frame
	var t = m.turnCount; await clickAt(at(Rect2(230, 300, 40, 10))); ok(m.turnCount == t, "bar body does nothing")
	await clickAt(at(h.ENDKEY))
	for i in 400:
		await get_tree().process_frame
		if m.turnCount > t: break
	ok(m.turnCount == t + 1, "end key")
	var mv = InputEventMouseMotion.new(); mv.position = screen(L(2), 0); mv.global_position = mv.position; get_viewport().push_input(mv, true); await frames(3); ok(va.raycast(false) == L(2), "wheel ray")
	await clickAt(at(h.PAUSEKEY)); ok(bt.interface.battlePauseMenu.visible, "pause"); await shot("hudE_pause")
	done()
