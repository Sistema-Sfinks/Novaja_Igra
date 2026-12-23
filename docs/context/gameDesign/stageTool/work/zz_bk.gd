extends "res://zz_base.gd"
var mouseAt = Vector2.ZERO
func point(p): mouseAt = get_viewport().get_screen_transform() * p; var mo = InputEventMouseMotion.new(); mo.position = mouseAt; mo.global_position = mouseAt; Input.parse_input_event(mo); await get_tree().process_frame; await get_tree().process_frame
func wheel(up): var e = InputEventMouseButton.new(); e.button_index = MOUSE_BUTTON_WHEEL_UP if up else MOUSE_BUTTON_WHEEL_DOWN; e.pressed = true; e.position = mouseAt; e.global_position = mouseAt; get_viewport().push_input(e, false)
func face(b): var z = -b.z; return ("동" if z.x > 0 else "서") if absf(z.x) > absf(z.z) else ("남" if z.z > 0 else "북")
func at(): return "%s %s" % [va.layerCursor.name, face(cam.originalBasis)]
var va; var cam
const D = {"북": Vector3(0,0,-1), "남": Vector3(0,0,1), "동": Vector3(1,0,0), "서": Vector3(-1,0,0)}
func from(l, d, h = Vector3.ZERO): va.setCursor(l, D[d]); va.heading = h; await get_tree().process_frame
func _ready(): ## 인자: 스테이지. 표를 찍고, 앞으로 갔다 뒤로 오면(그 반대도) 원래대로인지 모두 봄
	var st = OS.get_cmdline_user_args()[0]; await open("res://battle/battleClass/%s.tscn" % st); var tu = bt.interface.hud.tutorial; tu.queue.clear(); tu.begin(null); va = bt.interface.viewportAssembly; cam = va.camera
	var X = [60, 250, 330, 420, 576, 730, 820, 900, 1090]; var runs = 0; var moved = 0; var bad = []; var dead = []
	for l in pk.get_node("corridor").layers.values():
		for d in D:
			await from(l, d); if face(cam.originalBasis) != d: continue
			for first in [true, false]:
				var line = "%s %s %s |" % [l.name, d, "앞" if first else "뒤"]
				for x in X:
					await from(l, d); await point(Vector2(x, 230)); var a = at(); wheel(first); await get_tree().process_frame; var b = at(); runs += 1; line += " %s |" % (b if a != b else "  -  ")
					var straight = l.junctions.any(func(i): return (i.position - l.position).normalized().dot(D[d] * (1 if first else -1)) > 0.7)
					if a == b: if straight: dead.append(line.left(8) + str(x))
					if a == b: continue
					moved += 1
					wheel(not first); await get_tree().process_frame; if at() != a: bad.append("%s x%d %s -> %s -> %s" % ["앞뒤" if first else "뒤앞", x, a, b, at()])
				if l.name in ["L2", "M2", "R2", "cell2", "side1"]: print("BK ", line)
	print("BK %s runs %d moved %d not undone %d dead %d" % [st, runs, moved, bad.size(), dead.size()]); for i in bad.slice(0, 8): print("BK   ", i)
	for i in dead.slice(0, 6): print("BK   dead ", i)
	ok(bad.is_empty(), "wheel back undoes wheel forward everywhere"); ok(dead.is_empty(), "a straight neighbour is always reachable")
	if st == "stage2":
		var L2 = pk.get_node("corridor/L2"); var M2 = pk.get_node("corridor/M2")
		for d in ["북", "남"]: ## 들어갔다가 커서를 가운데로 옮기고 빠져나옴
			await from(L2, d); await point(Vector2(1000 if d == "북" else 150, 230)); wheel(true); await get_tree().process_frame; var inn = at(); await point(Vector2(576, 230)); wheel(false); await get_tree().process_frame; ok(inn == "M2 동" and at() == "L2 " + d, "peek from %s and back out with cursor centred: %s, %s" % [d, inn, at()])
		await from(L2, "남"); await point(Vector2(1000, 230)); wheel(true); await get_tree().process_frame; wheel(true); await get_tree().process_frame; await from(L2, "북"); await point(Vector2(100, 230)); wheel(true); await get_tree().process_frame; await point(Vector2(100, 260)); wheel(false); await get_tree().process_frame; ok(at() == "L2 북", "overshoot past a junction and one notch back: " + at())
		await from(L2, "북"); wheel(true); await get_tree().process_frame; await point(Vector2(300, 230)); wheel(false); await get_tree().process_frame; ok(at() == "M1 서", "cursor moved left, back goes right-behind looking left: " + at())
		await from(L2, "북"); await point(Vector2(576, 230)); wheel(true); await get_tree().process_frame; cam.flip(); wheel(false); await get_tree().process_frame; ok(at() == "L0 남", "after turning around, back is the other way: " + at())
		await from(M2, "동"); await point(Vector2(150, 230)); wheel(false); await get_tree().process_frame; var a1 = at(); await from(M2, "동"); await point(Vector2(1000, 230)); wheel(false); await get_tree().process_frame; ok(a1 == "L2 북" and at() == "L2 남", "backing out looks toward the cursor: left %s, right %s" % [a1, at()])
	done()
