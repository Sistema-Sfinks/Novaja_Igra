extends "res://zz_ta.gd"
func _ready(): ## 지금 씬 그대로, 아무것도 안 하고 질 때까지
	await open()
	for t in 25:
		if not is_instance_valid(bt) or bt.battlePack == null: break
		await turn()
	await frames(60)
	print("전투 화면 남음: ", is_instance_valid(bt)); done()
