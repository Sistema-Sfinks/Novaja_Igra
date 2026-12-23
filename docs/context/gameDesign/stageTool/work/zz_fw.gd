extends "res://zz_base.gd"
func _ready():
	await open("res://battle/battleClass/stage2.tscn"); await get_tree().create_timer(0.5).timeout; var o = bt.interface.cutScenes.values()[0]; for i in 25: if is_instance_valid(o) and not o.is_queued_for_deletion(): o.rollCutScene(); await get_tree().process_frame
	await get_tree().create_timer(1.2).timeout
	var tu = bt.interface.hud.tutorial; ok(tu.step != null and tu.step.text.contains("휠을 앞으로"), "wheel step"); await RenderingServer.frame_post_draw; get_viewport().get_texture().get_image().save_png("res://zz_shot_fw0.png"); done()
