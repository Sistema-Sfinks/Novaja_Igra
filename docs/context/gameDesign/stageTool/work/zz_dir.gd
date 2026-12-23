extends "res://zz_base.gd"
func _ready(): ## 인자: 장면 번호, 연출 여부. --fixed-fps 60
	var a = OS.get_cmdline_user_args(); await open("res://battle/battleClass/stage2.tscn"); var tu = bt.interface.hud.tutorial; tu.queue.clear(); tu.begin(null); var va = bt.interface.viewportAssembly; var cam = va.camera; pass
	var N = Vector3(0,0,-1); var E = Vector3(1,0,0); var C = func(n): return pk.get_node("corridor/" + n)
	var k = [["in","L2","M2",N,E,20],["out","M2","R2",E,N,20],["far","L3","R0",N,N,46],["flip","L2","",N,N,24],["step","L3","L2",N,N,20]][int(a[0])]
	va.setCursor(C.call(k[1]), k[3]); for i in 160: await get_tree().process_frame
	if k[2] == "": cam.flip()
	else: va.setCursor(C.call(k[2]), k[4])
	var stop = -1; var f = 0
	for i in k[5] * 2:
		if true: await RenderingServer.frame_post_draw; var im = get_viewport().get_texture().get_image(); im.resize(576, 324, Image.INTERPOLATE_BILINEAR); im.save_png("res://zz_dir_%s_%s_%03d.png" % [k[0], a[1], f]); f += 1
		if stop < 0 and not cam.isMoving(): stop = i
		await get_tree().process_frame
	print("DIR %s directed %s stop %.2f s" % [k[0], a[1], stop / 60.0]); done()
