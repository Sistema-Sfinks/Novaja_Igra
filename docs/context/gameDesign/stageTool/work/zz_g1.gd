extends "res://zz_base.gd"
func _ready():
	await open(); await frames(60); await RenderingServer.frame_post_draw; get_viewport().get_texture().get_image().save_png("res://zz_shot_game.png"); done()
