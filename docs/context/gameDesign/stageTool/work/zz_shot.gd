extends "res://zz_base.gd"
func shot(n:String):
	await frames(3); await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("res://zz_shot_%s.png" % n)
func turn():
	bt.manager.rollTurn()
	for i in 900:
		await get_tree().process_frame
		if not is_instance_valid(bt) or bt.battlePack == null or bt.manager.phase == bt.manager.phases.PLAYER: return
func _ready():
	await open("res://battle/battleClass/testBattle.tscn", func(p): p.get_node("factionRebel").shootLimits.assign([9]); p.get_node("corridor").enemyExit = p.get_node("corridor/layer4"); p.get_node("factionRebel/vojnikRebel1").role = 1; p.get_node("factionRebel/vojnikRebel1").cover = p.get_node("corridor/layer3/cover2"))
	var m = bt.manager; var r1 = V("vojnikRegular1"); var r2 = V("vojnikRegular2"); r1.hp = 1
	await frames(60); await shot("a_start")
	await clickAt(screen(r1)); print("selected ", m.selected); await shot("b_selected")
	m.select(null); await turn(); await shot("c_turn2")
	bt.interface.viewportAssembly.setCursor(L(2)); await frames(90); await shot("d_layer2")
	await turn(); await turn(); bt.interface.viewportAssembly.setCursor(L(1)); await frames(90); await shot("e_turn4")
	done()
