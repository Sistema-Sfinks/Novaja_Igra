extends "res://zz_base.gd"
func _ready(): ## 이긴 뒤 화면과, 그 상태에서 Pause의 버튼들
	await open(); var m = bt.manager
	for v in m.getEnemyFactions()[0].vojniks.duplicate(): v.takeHit(99)
	await frames(40); print("이긴 뒤: 화면 남음 ", is_instance_valid(bt), " 전장 ", bt.battlePack)
	for b in bt.interface.battlePauseMenu.find_children("*", "Button", true, false):
		if b.text == "Exit battle": print("누름 ", b.text); b.pressed.emit()
	await frames(60); print("나감: ", not is_instance_valid(bt)); done()
