extends "res://zz_base.gd"
# 안내가 시키는 대로만 눌러 임무 2를 진행. 단계마다 엉뚱한 곳을 먼저 눌러 막히는지도 봄
var W = DisplayServer.get_name() != "headless"; var log = []; var shots = 0
func shot(n): if W: await RenderingServer.frame_post_draw; get_viewport().get_texture().get_image().save_png("res://zz_shot_%s.png" % n)
func sec(t): await get_tree().create_timer(t).timeout
func follow(m, tu): ## 떠 있는 안내를 모두 따라 함
	var guard = 0
	while tu.step != null and guard < 40:
		guard += 1; await sec(0.35)
		if tu.step == null: break
		if tu.step.passive: tu.begin(tu.step.next); continue
		var st = tu.step; var h = tu.getHole(); log.append(st.text); if W and shots < 24: await shot("f%02d" % shots); shots += 1
		await sec(0.5); await frames(20); await frames(20); if tu.step != st: continue ## 카메라가 멈춘 뒤 (다시 맞추는 것까지)
		h = tu.getHole(); ok(tu.modulate.a > 0.2 or tu.isWaiting() == false, "guide visible once still: " + st.text) if tu.modulate.a < 0.2 else null
		if not Rect2(0, 0, 1152, 648).encloses(h) or h.size.x < 20: ok(false, "hole off screen: %s %s" % [st.text, h])
		if h.size == Vector2.ZERO: ok(false, "no hole for: " + st.text); return
		if st.goal != tutorialStepClass.goals.CLICK:
			var before = [m.turnCount, m.selected]; await clickAt(battleHudClass.ENDKEY.get_center() if not h.has_point(battleHudClass.ENDKEY.get_center()) else Vector2(600, 60)); await frames(2); if tu.step != st or m.turnCount != before[0]: ok(false, "skipped without doing: " + st.text)
		await clickAt(h.get_center())
		for i in 200:
			if tu.step != st: break
			await get_tree().process_frame
		if tu.step == st: ok(false, "stuck at: " + st.text); return
func turnTo(m, n):
	for i in 3000:
		if m.turnCount >= n and not m.isLocked(): return true
		await get_tree().process_frame
	return false
func _ready():
	await open("res://battle/battleClass/stage2.tscn"); var m = bt.manager; var tu = bt.interface.hud.tutorial; for v in m.playerFaction.vojniks: v.hp = 60
	await follow(m, tu); V("sergeant").settle(pk.get_node("corridor/L2/cover1")); V("patrol1").settle(pk.get_node("corridor/L2/cover3")); V("patrol2").settle(pk.get_node("corridor/R2/cover1"))
	for t in range(2, 9):
		if t == 7:
			for q in [["sergeant","L2/cover1"],["patrol1","L2/cover3"],["patrol2","R2/cover1"],["patrol3","R2/cover3"]]:
				var cv = pk.get_node("corridor/" + q[1]); if cv.slot == null: V(q[0]).settle(cv)
		var n0 = log.size(); m.rollTurn(); if not await turnTo(m, t): ok(false, "turn %d" % t); break
		await frames(5); await follow(m, tu); print("STEP turn ", t, " ", log.slice(n0))
	var all = "/".join(log); ok(all.contains("측면의 적을 사격한다"), "flank: made to shoot"); ok(all.contains("투척 전에 사격한다/적이 수류탄을 떨어뜨렸다"), "thrower: made to shoot, drops"); ok(all.contains("이 엄폐물로 피한다"), "grenade: made to run"); ok(all.contains("적이 후방에 출현했다"), "made to turn around"); ok(all.contains("배치도에서 사격할 칸을"), "made to call BTR"); done()
