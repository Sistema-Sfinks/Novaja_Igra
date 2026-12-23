extends "res://zz_base.gd"
func turn():
	bt.manager.rollTurn()
	for i in 900:
		await get_tree().process_frame
		if not is_instance_valid(bt) or bt.battlePack == null or bt.manager.phase == bt.manager.phases.PLAYER: return
func _ready(): ## 지금 씬 그대로, 이길 때까지 쏨
	await open()
	var m = bt.manager
	for v in m.playerFaction.vojniks: v.hp = 999
	for t in 12:
		if not is_instance_valid(bt) or bt.battlePack == null: break
		for v in m.playerFaction.vojniks.duplicate():
			if bt.battlePack == null: break
			var foes = v.getTargets()
			if not foes.is_empty():
				m.orderShoot(v, foes[0])
				for i in 200:
					await get_tree().process_frame
					if bt.battlePack == null or not m.busy: break
		if bt.battlePack != null: await turn()
	await frames(60)
	print("전투 화면 남음: ", is_instance_valid(bt), " / battlePack 비었음: ", is_instance_valid(bt) and bt.battlePack == null, " / 클리어 표시: ", Global.stg1, Global.stg2, Global.stg3)
	bt.manager.rollTurn(); await clickAt(Vector2(640, 300)); await frames(10)
	done()
