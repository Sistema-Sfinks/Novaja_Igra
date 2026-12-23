extends "res://zz_base.gd"
func shot(n): await get_tree().create_timer(0.8).timeout; await RenderingServer.frame_post_draw; get_viewport().get_texture().get_image().save_png("res://zz_shot_%s.png" % n)
func C(n): return pk.get_node("corridor/" + n)
func _ready():
	await open("res://battle/battleClass/stage2.tscn"); var tu = bt.interface.hud.tutorial; tu.queue.clear(); tu.begin(null); var va = bt.interface.viewportAssembly; var f = bt.manager.getEnemyFactions()[0]
	V("sergeant").settle(C("L2/cover1")); V("patrol2").settle(C("R2/cover1")); var a = V("ambusher"); f.waiting.erase(a); f.vojniks.append(a); a.visible = true; a.cover = C("M2/cover1"); a.settle(C("M2/cover1")); a.lookingBack = true; a.place(true); a.showShot(true)
	va.setCursor(C("L2"), Vector3(0,0,-1)); await shot("an1"); a.place(false); va.setCursor(C("R2"), Vector3(0,0,-1)); await shot("an2")
	V("sergeant").settle(C("M2/cover2")); V("front1").settle(C("L2/cover2")); V("front1").place(true); V("front1").showShot(true); a.settle(C("M1/cover1")); va.setCursor(C("M2"), Vector3(-1,0,0)); await shot("an3")
	var ang = []
	for p in ["ambusher"]: ang.append(faceCameraClass.getTurn(a.visual))
	a.settle(C("M2/cover1")); a.place(true); a.sideshot = a.idleback; a.showShot(true); va.setCursor(C("L2"), Vector3(0,0,-1)); await get_tree().create_timer(0.5).timeout; ok(a.visual.back.texture == a.sideshot and not a.visual.back.flip_h, "side slot: faces left"); a.place(false); await frames(3); ok(a.visual.back.flip_h, "side slot: flipped to the right"); done()
