extends "res://zz_base.gd"
var W = DisplayServer.get_name() != "headless"
func shot(n): if W: await RenderingServer.frame_post_draw; get_viewport().get_texture().get_image().save_png("res://zz_shot_%s.png" % n)
func sec(t): await get_tree().create_timer(t).timeout
func C(n): return pk.get_node("corridor/" + n)
func _ready():
	await open("res://battle/battleClass/stage2.tscn"); var va = bt.interface.viewportAssembly; var m = bt.manager; await sec(0.7); await shot("m2a"); ok(m.ambushes.size() == 2 and m.playerFaction.vojniks.size() == 4, "setup")
	var tu = bt.interface.hud.tutorial; tu.queue.clear(); tu.begin(null)
	va.setCursor(C("L2")); await sec(0.7); await shot("m2b"); va.setCursor(C("M2"), Vector3(1,0,0)); await sec(0.7); await shot("m2c"); va.setCursor(C("L1"), Vector3(0,0,-1)); await sec(0.7); await shot("m2d"); va.setCursor(C("M1"), Vector3(-1,0,0)); await sec(0.7); await shot("m2e"); va.setCursor(C("R1"), Vector3(0,0,-1)); await sec(0.7); await shot("m2f"); done()
