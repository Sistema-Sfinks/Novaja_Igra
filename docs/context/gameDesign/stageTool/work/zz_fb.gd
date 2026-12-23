extends "res://zz_base.gd"
func shot(n): await RenderingServer.frame_post_draw; get_viewport().get_texture().get_image().save_png("res://zz_shot_%s.png" % n)
func sec(t): await get_tree().create_timer(t).timeout
func mouse(p): var mo = InputEventMouseMotion.new(); var q = get_viewport().get_screen_transform() * p; mo.position = q; mo.global_position = q; Input.parse_input_event(mo); await sec(0.35)
func tip(p): ## 마우스가 거기 있다고 치고 명판을 그려 봄
	var g = bt.interface.hud.guide; var t = g.getTip(p[0]); var paint = func(): g.drawTip(t, p[1])
	g.draw.connect(paint); await sec(0.15); await shot(p[2]); g.draw.disconnect(paint)
func _ready():
	await open("res://battle/battleClass/stage2.tscn"); var tu = bt.interface.hud.tutorial; var m = bt.manager; tu.queue.clear(); tu.begin(null); await sec(0.4); m.select(V("sergeant")); var f = V("front1")
	await tip([f, screen(f) + Vector2(20, 16), "fb1"]); V("patrol1").acted = true; m.select(V("sergeant")); f.place(false if f.lookingBack else true); f.maxHp = 3; f.hp = 3; await tip([f, screen(f) + Vector2(20, 16), "fb2"])
	bt.exitBattle(); await sec(0.6); await open("res://battle/battleClass/stage1.tscn"); tu = bt.interface.hud.tutorial; await sec(0.5); tu.begin(tu.step.next); await sec(0.4); await shot("fb3"); tu.begin(tu.step.next.next); await sec(0.4); await shot("fb4"); done()
