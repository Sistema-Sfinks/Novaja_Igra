extends "res://zz_base.gd"
## 임무 3의 끝 네 가지. 창 제목과 까닭, 다음 임무 기록
func chase(): var a = get_tree().root.find_children("*", "chaseClass", true, false); return a[0] if a.size() else null
func words(): var a = get_tree().root.find_children("*", "resultClass", true, false); return "" if a.is_empty() else " / ".join(a[0].find_children("*", "Label", true, false).map(func(l): return l.text)) + " | " + ", ".join(a[0].find_children("*", "Button", true, false).map(func(l): return l.text))
func waitFor(f, ms = 9000): ## 실제 시간으로
	var t0 = Time.get_ticks_msec()
	while Time.get_ticks_msec() - t0 < ms:
		if f.call(): return true
		await get_tree().process_frame
func board(): var c = chase(); c.finish(true); await waitFor(func(): return not bt.manager.isLocked()); await frames(5)
func _ready():
	Engine.time_scale = 4; var kind = OS.get_cmdline_user_args()[0]; Global.stg3 = false
	var packs = load("res://campaign/campaign.tscn").instantiate(); var b3 = packs.find_child("campaignButton3", true, false); ok(b3.battlePack.resource_path.ends_with("stage3.tscn"), "chapter 3 opens stage3"); packs.free()
	await open("res://battle/battleClass/stage3%s.tscn" % ("" if kind == "missed" else "b")); var m = bt.manager; await frames(5)
	if kind == "missed":
		for q in bt.interface.cutScenes.values(): if is_instance_valid(q) and q.visible: for z in 6: if is_instance_valid(q) and not q.is_queued_for_deletion(): q.rollCutScene(); await get_tree().process_frame
		m.busy = false; for v in m.playerFaction.vojniks: v.hp = 90
		m.turnCount = 10; m.rollTurn(); await waitFor(func(): return words() != ""); ok(words().contains("수송기가 이륙했습니다") and words().contains("다시 하기"), words())
	else:
		var tu = bt.interface.hud.tutorial; tu.queue.clear(); tu.begin(null); var s = m.playerFaction.vojniks[0]; var f = m.getEnemyFactions()[0]
		if kind == "won":
			for t in 6:
				if words() != "": break
				var foes = s.getTargets(); if not foes.is_empty(): foes[0].hp = 1; await m.orderShoot(s, foes[0]); s.hp = 5
				await frames(5); if words() != "" or f.vojniks.is_empty() and bt.interface.cutScenes[&"ending"].visible: break
				m.rollTurn(); await waitFor(func(): return words() != "" or not m.isLocked())
			var c = bt.interface.cutScenes[&"ending"]; await waitFor(func(): return is_instance_valid(c) and c.visible); await get_tree().create_timer(2.0).timeout; ok(c.visible and words() == "", "ending cutscene after the win"); var t9 = m.turnCount; await clickAt(battleHudClass.ENDKEY.get_center()); await frames(3); ok(m.turnCount == t9 and is_instance_valid(c), "end-turn key is covered")
			c.currentSceneNum = 9; c.setCutScene(c.bakedCutScene[9])
			Engine.time_scale = 1; var said = []
			for i in 1:
				await get_tree().create_timer(0.5).timeout; c.textBox.showFullLine(); said.append(c.textBox.line.text)
				if DisplayServer.get_name() != "headless": await RenderingServer.frame_post_draw; get_viewport().get_texture().get_image().save_png("res://zz_shot_end%d.png" % i)
			ok(said[0].begins_with("보고:\nИл-76, 활주로 이탈."), " / ".join(said)); ok(not Global.stg3, "not recorded before the last line"); for z in 3: if is_instance_valid(c) and not c.is_queued_for_deletion(): c.rollCutScene(); await get_tree().process_frame
			await get_tree().create_timer(1.2).timeout
			ok(Global.stg3 and not is_instance_valid(bt), "recorded, back to the campaign"); done(); return
		elif kind == "late":
			for t in 12:
				if words() != "" or not is_instance_valid(s): break
				s.hp = 90
				m.rollTurn(); await waitFor(func(): return words() != "" or not m.isLocked())
			ok(words().contains("이륙했습니다") and not Global.stg3, words()); ok(m.turnCount == 9, "after six turns: %d" % m.turnCount)
		elif kind == "dead":
			for t in 12:
				if not is_instance_valid(s) or words() != "" or m.turnCount > 6: break
				s.hp = 1
				for v in f.vojniks: if v.plan != v.plans.AIM: v.setPlan(v.plans.AIM)
				s.coverGauge = 0; m.rollTurn(); await waitFor(func(): return words() != "" or not m.isLocked())
			await waitFor(func(): return words() != ""); ok(words().contains("조장이 쓰러졌습니다") or m.turnCount > 6, words())
	var again = get_tree().root.find_children("*", "Button", true, false).filter(func(x): return x.text == "다시 하기" and x.is_visible_in_tree())
	if not again.is_empty(): again[0].pressed.emit(); await frames(3); bt = get_tree().current_scene; await get_tree().create_timer(1.0).timeout; ok(bt.battlePack.scene_file_path.ends_with("stage3%s.tscn" % ("" if kind == "missed" else "b")), "retry stays in this battle")
	done()
