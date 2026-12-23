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
	await frames(40); await shot("hudE")
	done()
