extends battleEventClass ##전투 화면을 덮고 추격을 시작. 놓치면 whenLost를 실행

@export var distance:float = 18 ##20이면 겨눔을 읽어야 이김
@export var covers:int = 2 ##엄호 사격 횟수
@export var planePicture:Texture2D
@export var jeepPicture:Texture2D
@export var roadPicture:Texture2D
@export var jumpPicture:Texture2D ##뛰어오르는 조장
@export var whenCaught:battleEventClass ##닿았을 때. 무전, 튜토리얼 등. 비워도 됨
@export var whenLost:battleEventClass ##놓쳤을 때. event_endBattle(won 끔)

func action()->void:
	var battle:Node = get_tree().current_scene
	var chase:chaseClass = chaseClass.new()
	chase.planePicture = planePicture
	chase.jeepPicture = jeepPicture
	chase.roadPicture = roadPicture
	chase.jumpPicture = jumpPicture
	battle.interface.hud.cover(chase)
	chase.setup(battle.interface.hud, distance, covers)
	battle.manager.busy = true ##밑의 전투는 멈춰 둠
	chase.S_finished.connect(finish.bind(battle))
	for i in [whenCaught, whenLost, self]: ##트리거가 발동하면 밑의 이벤트까지 지워지므로 추격 화면 밑으로 옮겨 둠
		if i != null:
			i.reparent(chase)

func delete()->void: ##추격이 끝나 화면이 사라질 때 같이 지워짐
	pass

func finish(Rcaught:bool, Rbattle:Node)->void:
	if Rcaught:
		Rbattle.manager.busy = false
		if whenCaught != null:
			whenCaught.action()
	elif whenLost != null:
		whenLost.action()
