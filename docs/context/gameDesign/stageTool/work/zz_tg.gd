extends "res://zz_base.gd"
func at(r:Rect2)->Vector2: return r.get_center() * battleHudClass.UNIT
func _ready():
	await open(); var m = bt.manager; var h = bt.interface.hud
	V("vojnikRegular2").hp = 1
	var e = InputEventMouseMotion.new(); e.position = at(h.ENDKEY); e.global_position = e.position; get_viewport().push_input(e, true); await frames(2)
	print("위에 있는 것 ", get_viewport().gui_get_hovered_control(), " 잠김 ", m.isLocked())
	for k in 5:
		if not is_instance_valid(bt) or m.pack == null: print("전투 끝"); break
		var t = m.turnCount; await clickAt(at(h.ENDKEY)); print("누른 직후 phase ", m.phase); var n = 0
		while is_instance_valid(bt) and m.pack != null and m.turnCount == t and n < 900: await get_tree().process_frame; n += 1
		print("차례 ", t, " -> ", m.turnCount if is_instance_valid(m) else -1, " 프레임 ", n, " 아군 ", m.playerFaction.vojniks.size() if is_instance_valid(m) else -1)
	done()
