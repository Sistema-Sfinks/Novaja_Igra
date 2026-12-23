extends "res://zz_stage.gd"
var heard = {}
func _ready():
	battleHudClass.showSpeech = true
	Global.child_entered_tree.connect(func(n): if n is AudioStreamPlayer: var k = n.stream.resource_path.get_file().get_basename().split("_")[0]; heard[k] = heard.get(k, 0) + 1)
	await open("res://battle/battleClass/testBattle.tscn", mission1); var m = bt.manager; var c = m.playerFaction.vojniks[0]; c.hp = 50; var e = m.getEnemyFactions()[0].vojniks
	soundClass.play("nothingHere"); ok(heard.is_empty(), "missing file is silent, no error")
	await m.orderShoot(c, e[0]); ok(heard.get("shot") == 1 and heard.get("hit") == 1, "shot + hit"); c.acted = false; await e[1].shoot(c, false); ok(heard.get("miss") == 1, "miss")
	c.acted = false; await m.orderShoot(c, e[0]); ok(heard.get("fall") == 1, "fall"); bt.interface.hud.say("x", 1); ok(heard.get("radio") == 1, "radio")
	await clickAt(battleHudClass.ENDKEY.get_center()); ok(heard.get("key") == 1, "key")
	for i in 1200:
		if m.turnCount == 2 and not m.isLocked(): break
		await get_tree().process_frame
	ok(heard.get("turn") == 1, "turn"); var l = c.getLayer().junctions[0].getEmptyCover(); if l: await m.orderMove(c, l)
	ok(heard.get("step", 0) >= 1, "step"); var n = heard.get("shot"); for i in 5: soundClass.play("shot")
	ok(heard.get("shot") - n <= 1, "same sound does not stack"); m.support.available = true; m.support.toggleAim(); m.support.choose(pk.get_node("corridor/cell0")); await m.support.fire(); ok(heard.get("cannon", 0) >= 5, "cannon x%d" % heard.get("cannon", 0))
	await get_tree().create_timer(1.5).timeout; ok(Global.get_children().filter(func(x): return x is AudioStreamPlayer).is_empty(), "players freed"); done()
