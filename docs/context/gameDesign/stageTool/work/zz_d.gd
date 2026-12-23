extends "res://zz_base.gd"
func walk(n, p, d=0):
	if n is Control and n.is_visible_in_tree() and n.mouse_filter != 2 and n.get_global_rect().has_point(p): print("  ctl ", n.get_path(), " filter ", n.mouse_filter)
	for c in n.get_children(): walk(c, p, d+1)
func _ready():
	await open()
	var a = bt.interface.viewportAssembly
	print("root ", get_tree().root.size, " vis ", get_viewport().get_visible_rect(), " asm ", a.size, " sub ", a.subViewport.size, " inside ", a.is_visible_in_tree())
	var p = screen(V("vojnikRegular1")); print("p ", p)
	walk(get_tree().root, p)
	a.gui_input.connect(func(e): print("gui_input ", e))
	await clickAt(p)
	print(a.pick(p, 1<<9), " ", a.camera.position)
	done()
