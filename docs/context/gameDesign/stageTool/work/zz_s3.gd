extends "res://zz_base.gd"
func shot(n): await RenderingServer.frame_post_draw; get_viewport().get_texture().get_image().save_png("res://zz_shot_%s.png" % n)
func sec(t): await get_tree().create_timer(t).timeout
func _ready():
	await open("res://battle/battleClass/stage1.tscn"); var tu = bt.interface.hud.tutorial; tu.queue.clear(); tu.begin(null); var va = bt.interface.viewportAssembly; await sec(0.6); await shot("s3a")
	va.setCursor(pk.get_node("corridor/cell1")); await sec(0.8); await shot("s3b"); va.camera.flip(); va.setCursor(pk.get_node("corridor/cell2")); await sec(0.8); await shot("s3c"); va.setCursor(pk.get_node("corridor/cell4")); await sec(0.8); await shot("s3d"); done()
