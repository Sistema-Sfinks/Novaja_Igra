extends "res://zz_base.gd"
func _ready():
	await open(); var va = bt.interface.viewportAssembly; var good = 0; var n = 0; var skipped = 0
	for r in 5:
		for pair in [[1,2],[1,5],[2,3],[3,4]]:
			if va.layerCursor != L(pair[0]): va.setCursor(L(pair[0])); await get_tree().create_timer(0.5).timeout
			var p = screen(L(pair[1]), 0); if pair[1] == 5: p = screen(L(5), 2)
			va.set_meta("m", p); await get_tree().process_frame
			var hit = va.raycast(false)
			n += 1; good += int(hit == L(pair[1]))
			if hit != L(pair[1]): print("틀림 ", pair, " ", hit)
	print("휠 광선 맞음 ", good, "/", n, " 실제 마우스가 끼어들어 뺀 것 ", skipped); done()
