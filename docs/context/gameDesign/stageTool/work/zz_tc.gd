extends "res://zz_base.gd"
func px(s)->Color:
	await frames(4); await RenderingServer.frame_post_draw
	var im = get_viewport().get_texture().get_image(); var p = screen(s, 2.5) * Vector2(im.get_size()) / get_viewport().get_visible_rect().size
	var c = Color(0,0,0); 
	for x in range(-6,7): for y in range(-6,7): c += im.get_pixelv(Vector2i(p) + Vector2i(x,y)) / 169.0
	return c
func _ready():
	await open(); await frames(60)
	var r1 = V("vojnikRegular1"); await clickAt(screen(r1)); print("selected ", bt.manager.selected != null, " modulate ", r1.visual.back.modulate)
	for c in [Color.WHITE, Color(1,0.95,0.5), Color(1,0.95,0.9), Color(2.2,1.9,0.9)]:
		r1.visual.setTint(c); print(c, " -> ", await px(r1))
	done()
