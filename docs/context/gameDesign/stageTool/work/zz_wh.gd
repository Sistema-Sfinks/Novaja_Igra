extends "res://zz_base.gd"
func wheel(up):
	var e = InputEventMouseButton.new(); e.button_index = MOUSE_BUTTON_WHEEL_UP if up else MOUSE_BUTTON_WHEEL_DOWN; e.pressed = true; e.position = mouseAt; e.global_position = mouseAt; get_viewport().push_input(e, false)
var mouseAt = Vector2.ZERO
func point(p): ## 화면 1152x648 기준 자리로 마우스를 옮김
	mouseAt = get_viewport().get_screen_transform() * p; var mo = InputEventMouseMotion.new(); mo.position = mouseAt; mo.global_position = mouseAt; Input.parse_input_event(mo); await frames(3)
func _ready():
	var tot = 0; var badTurn = 0; var badWay = 0; var short = 0; var ex = []; var kind = int(OS.get_cmdline_user_args()[0])
	var st = [["stage1", ["cell5","cell4","cell3","cell2","cell1","cell0"]], ["stage2", ["L3","L2","L1","L0"]], ["stage2", ["R3","R2","R1","R0"]], ["testBranch", ["cell3","cell2","cell1","cell0"]]][kind]
	await open("res://battle/battleClass/%s.tscn" % st[0]); var tu = bt.interface.hud.tutorial; tu.queue.clear(); tu.begin(null); var va = bt.interface.viewportAssembly; var cam = va.camera
	await point(Vector2(576, 230)); print("WHEEL mouse ", va.get_local_mouse_position().round())
	for gap in [0, 1, 2, 4, 8, 16]:
		for up in [true, false]:
			var line = st[1].duplicate(); if not up: line.reverse()
			va.setCursor(pk.get_node("corridor/" + line[0]), Vector3(0,0,-1)); await get_tree().create_timer(0.5).timeout; var seen = [line[0]]
			for i in line.size() + 4: ## 끝을 지나 더 돌림
				wheel(up); await frames(gap); if gap == 0 and i % 2 == 1: await frames(1)
				if String(va.layerCursor.name) != seen[-1]: seen.append(String(va.layerCursor.name))
			tot += 1; var turned = (-cam.originalBasis.z).z > 0; badTurn += int(turned); badWay += int(seen != line)
			if (turned or seen != line) and ex.size() < 6: ex.append("gap %d %s %s%s" % [gap, "up" if up else "down", seen, " TURNED" if turned else ""])
	print("WHEEL %s runs %d turned %d wrong path %d" % [st, tot, badTurn, badWay]); for e in ex: print("WHEEL  ", e)
	ok(badTurn == 0 and badWay == 0, "wheel follows corridor at any speed")
	if kind == 1: ## 옆을 가리키면 옆 통로로
		va.setCursor(pk.get_node("corridor/L2"), Vector3(0,0,-1)); await get_tree().create_timer(0.6).timeout; await point(Vector2(1000, 260)); wheel(true); await frames(3); ok(va.layerCursor.name == "M2" and (-cam.originalBasis.z).x > 0.9, "pointing right enters passage and looks into it: " + str(va.layerCursor.name)); wheel(false); await frames(3); ok(va.layerCursor.name == "L2", "wheel back returns: " + str(va.layerCursor.name))
	if kind == 0: cam.flip(); await point(Vector2(576, 230)); va.setCursor(pk.get_node("corridor/cell2")); await get_tree().create_timer(0.6).timeout; var f0 = cam.originalBasis.z.z; wheel(true); await frames(1); wheel(true); await frames(3); ok(va.layerCursor.name == "cell4" and signf(cam.originalBasis.z.z) == signf(f0) and f0 < 0, "after F, forward is the other way: " + str(va.layerCursor.name))
	done()
