extends "res://zz_base.gd"
func _ready(): ## --fixed-fps 60
	await open("res://battle/battleClass/stage1.tscn"); var tu = bt.interface.hud.tutorial; tu.queue.clear(); tu.begin(null); var va = bt.interface.viewportAssembly
	var pic = V("shooter1").fallfront; var W = DisplayServer.get_name() != "headless"
	var v = V("shooter1"); va.setCursor(pk.get_node("corridor/cell3"), Vector3(0,0,-1)); for i in 40: await get_tree().process_frame
	var layer = v.getLayer(); var before = layer.get_children().filter(func(c): return c is fallEffectClass).size(); v.setPlan(v.plans.AIM); for i in 10: await get_tree().process_frame
	v.fall(); await get_tree().process_frame; var fx = layer.get_children().filter(func(c): return c is fallEffectClass); ok(fx.size() == before + 1 and fx[-1].lower.get_child(0).texture == pic, "uses the fall picture")
	for i in 44:
		if W and i % 4 == 0: await RenderingServer.frame_post_draw; get_viewport().get_texture().get_image().save_png("res://zz_ff_%02d.png" % (i / 4))
		await get_tree().process_frame
	ok(layer.get_children().filter(func(c): return c is fallEffectClass).is_empty(), "cleans itself up")
	var w = V("runner1") if V("runner1") != null else m_other(); var b = w.visual.back.global_basis.z.dot(faceCameraClass.getLook()) > 0; var l2 = w.getLayer(); w.fall(); await get_tree().process_frame; var f2 = l2.get_children().filter(func(c): return c is fallEffectClass)
	ok(f2.size() == 1 and (f2[0].upper != null) == b, "seen from behind keeps the old way (back seen: %s)" % b); done()
func m_other(): return bt.manager.getEnemyFactions()[0].vojniks[0]
