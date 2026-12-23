extends "res://zz_base.gd"
var W = DisplayServer.get_name() != "headless"
func shot(n): if W: await RenderingServer.frame_post_draw; get_viewport().get_texture().get_image().save_png("res://zz_shot_%s.png" % n)
func sec(t): await get_tree().create_timer(t).timeout
func start(stage): ## 컷씬을 넘기지 않고 엶
	pk = load(stage).instantiate(); var dummy = Node.new(); get_tree().root.add_child(dummy); get_tree().current_scene = dummy; Global.startBattle(pk); bt = get_tree().current_scene; await sec(0.8)
func key(k): var e = InputEventKey.new(); e.keycode = k; e.physical_keycode = k; e.pressed = true; Input.parse_input_event(e); await get_tree().process_frame; await get_tree().process_frame; var u = e.duplicate(); u.pressed = false; Input.parse_input_event(u); await get_tree().process_frame
func _ready():
	var part = "" if OS.get_cmdline_user_args().is_empty() else OS.get_cmdline_user_args()[0]
	await get_tree().process_frame
	for q in ([["stage1","opening1",15], ["stage2","opening2",16], ["stage3","opening3",12]] if part != "b" else []):
		await start("res://battle/battleClass/%s.tscn" % q[0]); var c = bt.interface.cutScenes[StringName(q[1])]; var m = bt.manager; var hud = bt.interface.hud
		ok(c.is_visible_in_tree() and m.isLocked() and hud.tutorial.step == null and hud.goal == "", q[0] + " opens with the cutscene, battle waits"); ok(c.bakedCutScene.size() == q[2], "%d lines" % c.bakedCutScene.size())
		for i in q[2]:
			await sec(0.12); var want = c.bakedCutScene[i].line; if not c.textBox.endPlay: await clickAt(Vector2(600, 300)); await get_tree().process_frame
			ok(c.textBox.line.text == want, "line %d: %s" % [i + 1, want]); ok(c.textBox.line.get_line_count() * 40 < 150 and c.textBox.line.size.x < 1152, "fits"); await sec(0.3); await shot("%s_%d" % [q[1], i + 1])
			var t0 = m.turnCount; await clickAt(Vector2(600, 300)); await get_tree().process_frame; ok(m.turnCount == t0, "no turn passes")
		await sec(0.9); ok(not is_instance_valid(c), "cutscene gone"); ok(hud.goal != "", "then the goal: " + hud.goal)

		if true: ok(not m.isLocked(), "then the battle")
		if q[0] == "stage3b":
			var e = bt.interface.cutScenes[&"ending"]; await key(KEY_SPACE); await key(KEY_ENTER); ok(e.currentSceneNum == 0, "space does not advance the hidden ending")
		bt.exitBattle(); await sec(0.6)
	for q in ([["stage1","ending1"],["stage2","middle1"],["stage2b","middle2"],["stage2c","ending2"],["stage3","board"],["stage3b","ending"]] if part != "a" else []): ## ending_shots
		await start("res://battle/battleClass/%s.tscn" % q[0]); hideCuts(); await sec(0.6); var c = bt.interface.cutScenes[StringName(q[1])]; ok(not c.visible and c.bakedCutScene.size() >= 2, q[1] + " waits"); bt.interface.playCutScene(StringName(q[1])); await sec(0.8)
		for i in mini(4, c.bakedCutScene.size()): c.textBox.showFullLine(); await sec(0.35); await shot("%s_%d" % [q[1], i + 1]); if i < 3: c.rollCutScene()
		bt.exitBattle(); await sec(0.6)
	await start("res://battle/battleClass/stage1.tscn"); bt.showResult(false, "", "시험"); await sec(0.2); bt.retry(); await sec(1.0); bt = get_tree().current_scene; ok(not bt.interface.cutScenes[&"opening1"].visible and not bt.manager.isLocked() and bt.interface.hud.goal != "" and bt.interface.hud.tutorial.step != null, "retry skips the opening and starts the battle")
	bt.exitBattle(); await sec(0.6); await start("res://battle/battleClass/stage1.tscn"); ok(bt.interface.cutScenes[&"opening1"].visible, "next visitor sees it again")
	done()
