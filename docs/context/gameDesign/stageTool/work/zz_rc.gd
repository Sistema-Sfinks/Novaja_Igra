extends "res://zz_base.gd"
func press(p, b = MOUSE_BUTTON_RIGHT):
	for down in [true, false]: var e = InputEventMouseButton.new(); e.button_index = b; e.pressed = down; e.position = p; e.global_position = p; get_viewport().push_input(e, true)
	await frames(3)
func shot(n): if DisplayServer.get_name() != "headless": await get_tree().create_timer(0.3).timeout; await RenderingServer.frame_post_draw; get_viewport().get_texture().get_image().save_png("res://zz_shot_%s.png" % n)
func _ready():
	await open("res://battle/battleClass/stage2.tscn"); var va = bt.interface.viewportAssembly; var cam = va.camera; var tu = bt.interface.hud.tutorial; var m = bt.manager; var z = func(): return signf(cam.originalBasis.z.z)
	for i in 30:
		if tu.step == null or (tu.step.goal == tutorialStepClass.goals.SELECT or tu.step.goal == tutorialStepClass.goals.SHOOT): break
		tu.begin(tu.step.next)
	if tu.step == null: var st = tutorialStepClass.new(); st.text = "시험"; st.spot = tutorialStepClass.spots.VOJNIK; st.target = V("sergeant"); st.goal = tutorialStepClass.goals.SELECT; tu.begin(st)
	await frames(60); await press(Vector2(500, 250)); await frames(60); await frames(60); ok(tutorialClass.FIELD.encloses(tu.getHole()), "guide target comes back into view after right click: " + str(tu.getHole())); ok(tu.step != null and m.selected == null, "right click does not finish the step")
	tu.queue.clear(); tu.begin(null); va.setCursor(pk.get_node("corridor/L3"), Vector3(0,0,-1)); await frames(60)
	var a = z.call(); await press(Vector2(500, 250)); ok(z.call() == -a, "right click turns around"); ok(m.selected == null, "right click selects nobody"); await press(Vector2(560, 590)); ok(z.call() == a, "works over the panel too")
	var k = InputEventKey.new(); k.physical_keycode = KEY_F; k.keycode = KEY_F; k.pressed = true; get_viewport().push_input(k, true); await frames(3); ok(z.call() == a, "F no longer turns")
	await clickAt(battleHudClass.CAMERAKEY.get_center()); await frames(3); ok(z.call() == -a, "camera button still works"); await press(Vector2(500, 250)); await frames(60); await shot("rc1")
	bt.interface.battlePauseMenu.visible = true; var c = va.layerCursor; await press(Vector2(500, 250)); await press(Vector2(576, 230), MOUSE_BUTTON_WHEEL_UP); ok(z.call() == a and va.layerCursor == c, "nothing moves behind the pause window"); await shot("rc2"); bt.interface.battlePauseMenu.visible = false
	await press(Vector2(500, 250)); ok(z.call() == -a, "works again after closing"); done()
