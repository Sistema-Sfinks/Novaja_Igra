extends battleEventClass ##승패. 이기면 다음 임무를 열고 나감, 지면 다시 할지 물음

@export var won:bool = true
@export var stage:int = 1 ##이기면 열어 줄 임무 번호. 1이면 임무 1을 깬 것
@export var showWhenWon:bool = false ##이겼을 때도 창을 보여 주나
@export var title:String = "" ##비우면 "임무 완료" / "임무 실패"
@export var reason:String = "" ##진 까닭 한 줄. "용의자들이 달아났습니다."

func action()->void:
	var battle:Node = get_tree().current_scene
	if won:
		Global.clearStage(stage)
		if not showWhenWon:
			battle.exitBattle()
			return
	battle.showResult(won, title, reason)
