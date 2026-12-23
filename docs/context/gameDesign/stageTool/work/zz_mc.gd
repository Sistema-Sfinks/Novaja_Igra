extends "res://zz_base.gd"
# 메뉴: 눈에 보이는 카드와 눌리는 카드가 같은가
func sec(t): await get_tree().create_timer(t).timeout
func find(n): 
	if n.get_script() != null and n.get_script().resource_path.ends_with("carouselClass.gd"): return n
	for c in n.get_children(): var r = find(c); if r != null: return r
	return null
func _ready():
	var s = load("res://mainMenu/mainMenu.tscn").instantiate(); get_tree().root.add_child.call_deferred(s); await sec(1.0); var c = find(s); ok(c != null, "carousel")
	for f in 3:
		c.front = f; await sec(1.2); var bad = 0; var n = 0; var seen = {}
		for x in range(20, 1140, 28):
			for y in range(150, 520, 28):
				var p = Vector2(x, y); var top = null
				for i in range(f, c.cards.size()): if c.cards[i].visible and c.cards[i].get_global_rect().has_point(p): top = c.cards[i]; break
				get_viewport().warp_mouse(p); var e = InputEventMouseMotion.new(); e.position = p; e.global_position = p; get_viewport().push_input(e, true)
				var h = get_viewport().gui_get_hovered_control(); if not h in c.cards: h = null
				if top != null: n += 1; seen[top.get_index()] = 1; bad += int(h != top)
		ok(bad == 0, "front %d: %d points, %d wrong, cards %d" % [f, n, bad, seen.size()])
	done()
