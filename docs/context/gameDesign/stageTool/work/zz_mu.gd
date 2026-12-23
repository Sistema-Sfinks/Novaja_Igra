extends "res://zz_base.gd"
# 시작 화면 음악 단추, 하단 글이 안 뜨는지
func sec(t): await get_tree().create_timer(t).timeout
func shot(n): await RenderingServer.frame_post_draw; get_viewport().get_texture().get_image().save_png("res://zz_shot_%s.png" % n)
func _ready():
	var s = load("res://startScreen/startScreen.tscn").instantiate(); get_tree().root.add_child.call_deferred(s); await sec(1.5)
	var p = s.get_node("backgroundMusicPlayer"); var k = s.find_child("musicKey", true, false); ok(p.playing and not p.stream_paused and k.text == "음악 끄기", "music on at first"); ok(k.get_global_rect().end.x <= 1152 and k.get_global_rect().position.x > 850 and k.position.y < 60, "top right"); await shot("mu1")
	await clickAt(k.get_global_rect().get_center()); await sec(0.2); ok(p.stream_paused and k.text == "음악 켜기", "off"); await shot("mu2"); await clickAt(k.get_global_rect().get_center()); await sec(0.2); ok(not p.stream_paused and p.playing, "on again"); s.queue_free(); await sec(0.2)
	await open("res://battle/battleClass/stage1.tscn"); await sec(0.5); var o = bt.interface.cutScenes.values()[0]; for i in 25: if is_instance_valid(o) and not o.is_queued_for_deletion(): o.rollCutScene(); await get_tree().process_frame
	await sec(0.8); ok(bt.interface.hud.message == "" and bt.interface.hud.goal != "", "no line above the panel, goal stays"); bt.interface.hud.tutorial.queue.clear(); bt.interface.hud.tutorial.begin(null); await frames(3); await shot("mu3"); done()
