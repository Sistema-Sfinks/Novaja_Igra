extends "res://zz_base.gd"
func _ready():
	await open(); var mm = bt.interface.minimap
	print("미니맵 ", mm.get_global_rect(), " 자리 ", bt.interface.hud.minimapSpot.get_global_rect(), " filter ", mm.mouse_filter)
	for n in [1,2,3,4,5]:
		var p = mm.get_global_rect().position + mm.dotOf(L(n)); var e = InputEventMouseMotion.new(); e.position = p; e.global_position = p; get_viewport().push_input(e, true); await frames(2)
		print(n, " ", p, " 위에 있는 것 ", get_viewport().gui_get_hovered_control(), " has ", mm._has_point(mm.dotOf(L(n))))
		await clickAt(p); print("   커서 ", bt.interface.viewportAssembly.layerCursor.name)
	done()
