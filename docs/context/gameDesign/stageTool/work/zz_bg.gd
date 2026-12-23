extends "res://zz_base.gd"
func still(stage, cell, out):
	await open(stage); var tu = bt.interface.hud.tutorial; tu.queue.clear(); tu.begin(null); bt.interface.hud.visible = false
	for v in get_tree().root.find_children("*", "vojnikClass", true, false): v.visible = false; v.visual.visible = false; v.visual.set_process(false)
	for g in get_tree().root.find_children("*", "coverGaugeClass", true, false): g.set_process(false); g.visible = false
	bt.interface.viewportAssembly.position.y = 0; bt.interface.viewportAssembly.setCursor(pk.get_node("corridor/" + cell), Vector3(0,0,-1)); for i in 90: await get_tree().process_frame
	await RenderingServer.frame_post_draw; get_viewport().get_texture().get_image().save_png("res://" + out); bt.exitBattle(); await frames(5)
func _ready():
	await still("res://battle/battleClass/stage2.tscn", "L2", "zz_bgHideout.png"); done()
