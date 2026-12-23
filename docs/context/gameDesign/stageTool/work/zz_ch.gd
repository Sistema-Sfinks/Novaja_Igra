extends "res://zz_base.gd"
# 2장의 세 전투가 이어지나, 저장은 마지막에만 되나, 지면 그 전투부터인가, 장갑차는 창가만인가
func sec(t): await get_tree().create_timer(t).timeout
func win(cut):
	var f = bt.manager.getEnemyFactions()[0]; bt.interface.hud.tutorial.queue.clear(); bt.interface.hud.tutorial.begin(null)
	for v in f.waiting.duplicate(): f.waiting.erase(v); v.queue_free()
	for v in f.vojniks.duplicate(): v.leave()
	var dest = bt.manager.destination; if not dest.is_empty(): bt.manager.rollTurn(); await sec(1.5); ok(bt.interface.hud.getUrgent().contains("목표 지점"), "told to advance"); ok(cut not in bt.interface.cutScenes or not bt.interface.cutScenes[cut].visible, "not over before reaching"); bt.manager.playerFaction.vojniks[0].settle(dest[0].getEmptyCover())
	bt.manager.rollTurn(); await sec(2.5); var c = bt.interface.cutScenes[cut]; ok(is_instance_valid(c) and c.visible, "%s after the win" % cut); ok(not Global.stg2, "not recorded yet")
	for i in 20: if is_instance_valid(c) and not c.is_queued_for_deletion(): c.rollCutScene(); await get_tree().process_frame
	await sec(1.0); bt = get_tree().current_scene
func _ready():
	Global.stg2 = false; await open("res://battle/battleClass/stage2.tscn"); await sec(0.5); await win(&"middle1"); ok(bt.get("battlePack") != null and bt.battlePack.scene_file_path.ends_with("stage2b.tscn"), "then stage2b"); if bt.get("battlePack") == null: done(); return
	var m = bt.manager; var c = bt.battlePack.corridor.layers; ok(m.support.available, "BTR from the start"); m.support.toggleAim(); m.support.choose(bt.battlePack.get_node("corridor/A2")); ok(m.support.target == null and m.support.aiming, "no window: refused"); m.support.choose(bt.battlePack.get_node("corridor/A3")); ok(m.support.target != null, "window: accepted"); m.support.toggleAim(); m.support.toggleAim()
	var cap = m.playerFaction.vojniks.filter(func(v): return v.name == "capture1")[0]; var foe = m.getEnemyFactions()[0].vojniks[0]; foe.hp = 5; foe.maxHp = 5; ok(cap.getDamageTo(foe) == 2, "rifle damage 2"); await m.orderShoot(cap, foe); ok(foe.hp == 3 and cap.acted, "ally rifle always hits")
	bt.retry(); await sec(1.0); bt = get_tree().current_scene; ok(bt.battlePack.scene_file_path.ends_with("stage2b.tscn"), "retry stays in stage2b")
	await win(&"middle2"); ok(bt.battlePack.scene_file_path.ends_with("stage2c.tscn"), "then stage2c"); m = bt.manager; ok(m.playerFaction.vojniks.size() == 4, "four at first")
	for v in m.playerFaction.vojniks: v.hp = 60
	for t in 3: m.rollTurn(); await sec(0.2); while m.isLocked(): await get_tree().process_frame
	ok(m.playerFaction.vojniks.size() == 6, "troops arrive on turn 4: %d" % m.playerFaction.vojniks.size()); var old = bt; await win(&"ending2"); ok(Global.stg2 and not is_instance_valid(old), "recorded, back to the campaign"); done()
