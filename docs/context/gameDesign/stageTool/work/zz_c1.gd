extends Node
func _ready():
	var c = load("res://campaign/campaign.tscn").instantiate(); await get_tree().process_frame; get_tree().root.add_child(c); get_tree().current_scene = c; Global.stg1 = false; c.chkProgress(); await get_tree().create_timer(0.5).timeout
	if DisplayServer.get_name() != "headless": await RenderingServer.frame_post_draw; get_viewport().get_texture().get_image().save_png("res://zz_shot_c1.png")
	var n = 0
	for b in c.get_node("CanvasLayer/MarginContainer/VBoxContainer/ScrollContainer/actualField").get_children(): print("BTN ", b.name, " ", b.visible, " ", b.battlePack.resource_path); n += 1
	c.get_node("%campaignButton" if c.has_node("%campaignButton") else "CanvasLayer/MarginContainer/VBoxContainer/ScrollContainer/actualField/campaignButton").activeField(); await get_tree().create_timer(1.0).timeout
	print("BTN started ", get_tree().current_scene.battlePack.name, " scene path ", get_tree().current_scene.battlePack.scene_file_path); var bt = get_tree().current_scene; bt.manager.playerFaction.vojniks[0].takeHit(9); await get_tree().create_timer(0.5).timeout
	if DisplayServer.get_name() != "headless": await RenderingServer.frame_post_draw; get_viewport().get_texture().get_image().save_png("res://zz_shot_c2.png")
	var w = get_tree().root.find_children("*", "resultClass", true, false); print("BTN result windows ", w.size()); w[0].find_children("*", "Button", true, false)[0].pressed.emit(); await get_tree().create_timer(0.8).timeout; print("BTN retried ", get_tree().current_scene.battlePack.name, " turn ", get_tree().current_scene.manager.turnCount, " tutorial ", get_tree().current_scene.interface.hud.tutorial.step != null); get_tree().current_scene.exitBattle(); await get_tree().create_timer(0.5).timeout; print("BTN back to ", get_tree().current_scene.name); get_tree().quit()
