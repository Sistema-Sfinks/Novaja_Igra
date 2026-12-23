extends "res://zz_base.gd"
func _ready(): ## --fixed-fps 60 으로 돌림. 촬영이 느려도 시간은 정확함
	await open("res://battle/battleClass/stage2.tscn"); var tu = bt.interface.hud.tutorial; tu.queue.clear(); tu.begin(null); var va = bt.interface.viewportAssembly
	var N = Vector3(0,0,-1); var C = func(n): return pk.get_node("corridor/" + n)
	var k = [["step","L3","L2",N,N],["branch","L2","M2",N,Vector3(1,0,0)],["flip","L2","",N,N],["far","L3","R0",N,N]][int(OS.get_cmdline_user_args()[0])]
	va.setCursor(C.call(k[1]), k[3]); for i in 200: await get_tree().process_frame
	if k[2] == "": va.camera.flip()
	else: va.setCursor(C.call(k[2]), k[4])
	var gap = 12 if k[0] == "far" else 6
	for i in 12 * gap:
		if i % gap == 0: await RenderingServer.frame_post_draw; get_viewport().get_texture().get_image().save_png("res://zz_cam_%s_%d.png" % [k[0], i / gap])
		await get_tree().process_frame
	done()
