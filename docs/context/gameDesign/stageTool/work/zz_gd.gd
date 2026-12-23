extends "res://zz_base.gd"
func shot(n):
	if DisplayServer.get_name() == "headless": return
	await get_tree().create_timer(0.5).timeout; await RenderingServer.frame_post_draw; get_viewport().get_texture().get_image().save_png("res://zz_shot_%s.png" % n)
func _ready():
	await open("res://battle/battleClass/stage2.tscn"); var tu = bt.interface.hud.tutorial; tu.queue.clear(); tu.begin(null); var m = bt.manager; var g = bt.interface.hud.guide; var h = bt.interface.hud; bt.interface.hud.message = ""
	var s = V("sergeant"); var f = V("front1"); ok(h.getHint() == "병력을 선택한다", "hint: pick"); ok(g.getTip(f)[0] == "병력을 먼저 선택한다", "tip: pick first"); m.select(s); ok(h.getHint().begins_with("푸른 엄폐물"), "hint: act")
	ok(g.getTip(f)[0].begins_with("사격: 체력"), "tip front: " + g.getTip(f)[0]); f.place(false if f.lookingBack else true); ok(g.getTip(f)[0] == "사격: 제압", "tip back kills: " + g.getTip(f)[0]); f.hp = 5; ok(g.getTip(f)[0] == "측면 사격: 체력 5 → 3", "tip back: " + g.getTip(f)[0]); f.adjustDirection()
	ok(g.getTip(pk.get_node("corridor/L2/cover1"))[0] == "이동" and g.getTip(pk.get_node("corridor/L1/cover1"))[0].begins_with("이동 거리 밖"), "tip cover"); s.fireRange = 1; ok(g.getTip(f)[0] == "사거리를 벗어남", "tip range"); s.fireRange = 3
	await shot("gd1"); for v in m.playerFaction.vojniks: v.acted = true
	ok(h.getHint().begins_with("전원"), "hint: end turn"); await shot("gd2"); m.phase = m.phases.ENEMY; ok(h.getHint() == "적 행동 중", "hint: enemy"); done()
