extends "res://zz_base.gd"
func _ready():
	await open("res://battle/battleClass/stage2.tscn"); var tu = bt.interface.hud.tutorial; tu.queue.clear(); tu.begin(null); var f = V("front2"); var b = V("boss")
	ok(f.idlefront.resource_path.ends_with("thugB_front_idle.png") and b.idlefront.resource_path.ends_with("boss_front_idle.png"), "own idle pictures")
	bt.manager.getEnemyFactions()[0].waiting.erase(b); bt.manager.getEnemyFactions()[0].vojniks.append(b); b.visible = true; b.settle(pk.get_node("corridor/L2/cover3")); f.settle(pk.get_node("corridor/L2/cover1")); V("front1").settle(pk.get_node("corridor/L2/cover2"))
	for i in [b, f, V("front1")]: i.setPlan(vojnikClass.plans.HOLD)
	await get_tree().create_timer(0.8).timeout
	if DisplayServer.get_name() != "headless": await RenderingServer.frame_post_draw; get_viewport().get_texture().get_image().save_png("res://zz_shot_n1.png")
	done()
