extends "res://zz_base.gd"
func _ready():
	await open()
	var mm = bt.interface.minimap; var a = bt.interface.viewportAssembly
	print("rect ", mm.get_global_rect())
	for i in 5: print(L(i+1).name, " dot ", mm.dotOf(L(i+1)).round())
	var inside = true
	for l in mm.layers: inside = inside and Rect2(Vector2.ZERO, mm.size).has_point(mm.dotOf(l))
	ok(inside and mm.size.x > 100, "all dots inside")
	ok(mm.dotOf(L(4)).y < mm.dotOf(L(1)).y and mm.dotOf(L(5)).x > mm.dotOf(L(1)).x, "front is up, right is right")
	for n in [4,2,5,3,1]:
		await clickAt(mm.get_global_rect().position + mm.dotOf(L(n)))
		ok(a.layerCursor == L(n), "click dot %d" % n)
	await clickAt(mm.get_global_rect().position + Vector2(3,3)); ok(a.layerCursor == L(1), "empty area does nothing")
	ok(bt.manager.selected == null, "map click does not reach battlefield")
	bt.unloadBattle(); await frames(5); ok(bt.interface.minimap == null, "cleared on unload")
	done()
