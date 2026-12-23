extends "res://zz_base.gd"
const SH = 60.0
const BAR = 132.0
var hud:Control
func tex(n:String)->Texture2D:
	var im = Image.load_from_file("res://zz_ui/%s.png" % n); im.generate_mipmaps(); return ImageTexture.create_from_image(im)
func put(n:String, r:Rect2)->TextureRect:
	var t = TextureRect.new(); t.texture = tex(n); t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; t.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	hud.add_child(t); t.position = r.position; t.size = r.size; return t
func num(v:int, x:float, red:bool):
	var s = "%2d" % v
	for i in 2:
		if s[i] == " ": continue
		var t = put("digitsRed" if red else "digitsTeal", Rect2(x + i*21, 648-BAR + 39*1.5, 21, 33)); var a = AtlasTexture.new(); a.atlas = t.texture; a.region = Rect2(int(s[i])*56, 0, 56, 88); t.texture = a
func dress(v, names:Array): ## 발 위치를 옛 그림에 맞춤
	var ims = names.map(func(n): return tex(n)); var oldFeet = (120.0 + 130.0 - 260.0) * 0.022
	v.idleback = ims[0]; v.idlefront = ims[1]; v.shotback = ims[2]; v.shotfront = ims[3]
	var used = ims[0].get_image().get_used_rect(); 
	for s in [v.visual.front, v.visual.back]: s.pixel_size = 0.011; s.offset = Vector2(0, oldFeet / 0.011 - 384 + used.end.y)
	v.setPlan(v.plan)
func build(floating:bool):
	if hud: hud.free()
	hud = Control.new(); bt.interface.add_child(hud); hud.set_anchors_preset(Control.PRESET_FULL_RECT); hud.mouse_filter = Control.MOUSE_FILTER_IGNORE
	put("panel", Rect2(0, 648-BAR, 864, BAR)); put("minimap", Rect2(864, 354, 288, 294))
	var glass = Control.new(); hud.add_child(glass); glass.position = Vector2(864+15, 354+33); glass.size = Vector2(258, 246)
	var mm = minimapClass.new(); glass.add_child(mm); mm.setup(pk.corridor, bt.interface.viewportAssembly)
	num(bt.manager.turnCount, 42, false); num(2, 156, false); num(2, 270, true)
	put("keyEnd", Rect2(864-201-8, 648-BAR-50-8, 201, 50) if floating else Rect2(864-201-22, 648-BAR+(BAR-50)/2, 201, 50))
	put("keyCam", Rect2(1152-66-8, 354-42-8, 66, 42) if floating else Rect2(1152-49-9, 354+2, 47, 30))
func shot(n):
	await frames(4); await RenderingServer.frame_post_draw; get_viewport().get_texture().get_image().save_png("res://zz_shot_%s.png" % n)
func _ready():
	await open("res://battle/battleClass/testBattle.tscn", func(p): p.get_node("factionRebel/vojnikRebel1").cover = p.get_node("corridor/layer3/cover3"))
	var sg = ["sergeant_back_shot","sergeant_front_idle","sergeant_back_shot","sergeant_front_shot"]
	dress(V("vojnikRegular1"), sg); dress(V("vojnikRegular2"), sg)
	dress(V("vojnikRebel1"), ["thugA_front_shot","thugA_front_shot","thugA_front_shot","thugA_front_shot"]); dress(V("vojnikRebel2"), ["thugB_front_shot","thugB_front_shot","thugB_front_shot","thugB_front_shot"])
	for n in ["level1","level2","forMiniMap"]: bt.interface.get_node(n).visible = false
	bt.interface.viewportAssembly.position.y -= SH; pk.get_node("bg").position.y -= SH
	var pb = bt.interface.get_node("pause"); var st = StyleBoxTexture.new(); st.texture = tex("keyPause"); st.set_texture_margin_all(20)
	for n in ["normal","hover","pressed","focus"]: pb.add_theme_stylebox_override(n, st)
	pb.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS; pb.set_anchors_preset(Control.PRESET_TOP_LEFT); pb.position = Vector2(10, 10); pb.size = Vector2(100, 42)
	await frames(40); build(false); await shot("hudA"); build(true); await shot("hudB")
	done()
