extends "res://zz_stage.gd"
func _ready():
	await open("res://battle/battleClass/testBattle.tscn", mission1); var t = load("res://events/battleTriggerClass/trigger_coverLow.gd").new(); add_child(t); var c = bt.manager.playerFaction.vojniks[0]
	ok(c.coverGauge > 2 and not t.check(), "gauge %d: no" % c.coverGauge); c.coverGauge = 2; ok(t.check(), "gauge 2: yes"); done()
