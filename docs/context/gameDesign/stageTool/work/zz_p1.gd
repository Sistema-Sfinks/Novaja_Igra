extends "res://zz_base.gd"
func shot(n):
	if DisplayServer.get_name() == "headless": return
	await get_tree().create_timer(0.4).timeout; await RenderingServer.frame_post_draw; get_viewport().get_texture().get_image().save_png("res://zz_shot_%s.png" % n)
func _ready():
	await open("res://battle/battleClass/stage2.tscn"); var tu = bt.interface.hud.tutorial; tu.queue.clear(); tu.begin(null); var m = bt.manager; var menu = bt.interface.battlePauseMenu
	ok(battleHudClass.PAUSEKEY.position == Vector2.ZERO, "pause key at corner"); await clickAt(Vector2(3, 3)); await frames(3); ok(menu.visible, "corner click opens pause"); ok(menu.find_children("*", "helpPageClass", true, false).size() == 1, "help page inside"); await shot("p1")
	await clickAt(battleHudClass.ENDKEY.get_center()); await frames(3); ok(m.turnCount == 1 and m.phase == m.phases.PLAYER, "battle behind is blocked"); await clickAt(screen(V("sergeant"))); await frames(2); ok(m.selected == null, "field behind is blocked")
	var close = menu.menu.get_node("menuResume"); await clickAt(close.get_global_rect().get_center()); await frames(3); ok(not menu.visible, "close works"); await clickAt(battleHudClass.PAUSEKEY.get_center()); await frames(3); await clickAt(menu.menu.get_node("menuHelp").get_global_rect().get_center()); await frames(3); ok(menu.help.visible and not menu.menu.visible, "help opens"); await clickAt(menu.help.get_node("menuBack").get_global_rect().get_center()); await frames(3); ok(menu.menu.visible and not menu.help.visible, "back to the menu"); await clickAt(close.get_global_rect().get_center()); await frames(3); await clickAt(screen(V("sergeant"))); await frames(2); ok(m.selected == V("sergeant"), "battle works again")
	await clickAt(battleHudClass.PAUSEKEY.get_center()); await frames(3); var ex = menu.menu.get_node("menuExit"); await clickAt(ex.get_global_rect().get_center()); await frames(30); ok(not is_instance_valid(bt), "exit battle works"); done()
