extends "res://zz_base.gd"
# 신고하신 경우: 한 칸 앞 엄폐물 뒤에 두 칸 앞 적이 겹친 자리를 누름
func sec(t): await get_tree().create_timer(t).timeout
func _ready():
	await open("res://battle/battleClass/stage1.tscn"); var tu = bt.interface.hud.tutorial; tu.queue.clear(); tu.begin(null); var m = bt.manager; var c = V("sergeant"); var va = bt.interface.viewportAssembly; await sec(0.8)
	var near = pk.get_node("corridor/cell3/cover3"); var foe = V("runner1"); await frames(3); m.select(c)
	var p = Vector2.ZERO; var best = 99999.0
	for y in range(100, 480, 3):
		for x in range(300, 1000, 3): ## 엄폐물 그림 위이면서 적의 클릭 상자와도 겹치는 점
			var h = va.pickAll(Vector2(x, y) - va.position); var ns = h.map(func(q): return q.node)
			if ns.has(near) and ns.has(foe) and ns[0] == near and va.isDrawnAt(near, h[0].position): p = Vector2(x, y); break
		if p != Vector2.ZERO: break
	ok(p != Vector2.ZERO, "found overlapping point %s" % p); var hp = foe.hp; await clickAt(p); await sec(0.7); ok(c.getLayer() == near.getLayer() and c.cover == near and foe.hp == hp, "moves to near cover, does not shoot")
	done()
