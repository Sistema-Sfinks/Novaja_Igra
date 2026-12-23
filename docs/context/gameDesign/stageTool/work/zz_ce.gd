extends "res://zz_base.gd"
func _ready():
	for st in ["stage1", "testBattle"]:
		await open("res://battle/battleClass/%s.tscn" % st); var tu = bt.interface.hud.tutorial; tu.queue.clear(); tu.begin(null); await get_tree().create_timer(0.7).timeout; await RenderingServer.frame_post_draw; get_viewport().get_texture().get_image().save_png("res://zz_shot_ce_%s.png" % st); ok(bt.interface.hud.cards.roster.size() == bt.manager.playerFaction.vojniks.size(), st + " cards"); bt.exitBattle(); await frames(20)
	done()
