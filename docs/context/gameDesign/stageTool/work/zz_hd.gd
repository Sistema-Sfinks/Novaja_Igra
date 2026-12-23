extends "res://zz_base.gd"
func shot(n): await RenderingServer.frame_post_draw; get_viewport().get_texture().get_image().save_png("res://zz_shot_%s.png" % n)
func sec(t): await get_tree().create_timer(t).timeout
func C(n): return pk.get_node("corridor/" + n)
func clear(): var tu = bt.interface.hud.tutorial; tu.queue.clear(); tu.begin(null)
func _ready():
	await open("res://battle/battleClass/stage2.tscn"); clear(); var va = bt.interface.viewportAssembly; var f = bt.manager.getEnemyFactions()[0]; await sec(0.7); await shot("hd1")
	V("sergeant").settle(C("L2/cover1")); V("patrol1").settle(C("L2/cover3")); var a = V("ambusher"); f.waiting.erase(a); f.vojniks.append(a); a.visible = true; a.cover = bt.manager.getAmbushCover(a, V("sergeant")); ok(a.cover.name == "cover1", "picks cover on the left side"); a.settle(a.cover); a.place(true); a.showShot(true); va.setCursor(C("L2"), Vector3(0,0,-1)); await sec(0.9); clear(); await frames(3); await shot("hd2")
	ok(a.visual.back.texture == a.sideshot and not a.visual.back.flip_h, "ambusher side pose looks left at us"); Engine.time_scale = 0.15; a.shoot(V("patrol1"), true); await sec(0.012); await shot("hd3"); Engine.time_scale = 1.0; await sec(0.8)
	V("patrol2").settle(C("R2/cover1")); a.settle(bt.manager.getAmbushCover(a, V("patrol2"))); ok(a.cover.name == "cover2", "picks cover on the right side"); a.place(false); a.showShot(true); va.setCursor(C("R2"), Vector3(0,0,-1)); await sec(0.9); await shot("hd4"); ok(a.visual.back.flip_h, "looks right from the other side"); va.setCursor(C("M2"), Vector3(-1,0,0)); await sec(0.9); await shot("hd5"); va.setCursor(C("L0"), Vector3(0,0,-1)); await sec(0.9); await shot("hd6"); done()
