extends "res://zz_stage.gd"
const END = preload("res://events/battleEventClass/event_endBattle.gd")
var W = DisplayServer.get_name() != "headless"
func ends(p):
	mission1(p)
	for t in p.get_children(): if t is battleTriggerClass: p.remove_child(t); t.free()
	for a in [["trigger_friendlyEliminated", false, "조장이 쓰러졌다."], ["trigger_enemyEliminated", true, ""]]: var t = load("res://events/battleTriggerClass/%s.gd" % a[0]).new(); var e = END.new(); e.won = a[1]; e.reason = a[2]; e.stage = 1; t.event = e; t.add_child(e); p.add_child(t)
func keys(): return get_tree().root.find_children("*", "resultClass", true, false)
func _ready():
	await open("res://battle/battleClass/testBattle.tscn", ends); pk.scene_file_path = "res://battle/battleClass/testBattle.tscn"; if W: dressAll()
	await frames(30); Global.stg1 = false; bt.manager.playerFaction.vojniks[0].takeHit(9); await frames(10)
	ok(keys().size() == 1 and is_instance_valid(bt) and bt.manager.isLocked(), "loss: window, locked"); if W: await get_tree().create_timer(0.5).timeout; await shot("lose")
	var old = bt; var b = keys()[0].find_children("*", "Button", true, false); ok(b.size() == 2 and b[0].text == "다시 하기", "retry and exit"); b[0].pressed.emit(); await frames(30)
	bt = get_tree().current_scene; ok(not is_instance_valid(old) and bt.battlePack != null and bt.manager.turnCount == 1 and Global.pageStack.size() == 1, "retry: fresh battle, stack ok"); hideCuts()
	bt.exitBattle(); await frames(20); ok(Global.pageStack.is_empty(), "left"); ok(not Global.stg1, "not cleared by loss")
	await open("res://battle/battleClass/testBattle.tscn", ends); await frames(20)
	for v in bt.manager.getEnemyFactions()[0].vojniks.duplicate(): v.takeHit(9)
	await frames(20); ok(not is_instance_valid(bt) and Global.stg1, "win: stage opened and left"); done()
