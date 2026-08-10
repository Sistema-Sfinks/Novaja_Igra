extends Node
class_name inputManager
enum DETECTTYPE {
	JUST_PRESSED,
	PRESSED,
	JUST_RELEASED
}
	
class callableArray:
	var just_pressed:Array[Callable]
	var pressed:Array[Callable]
	var just_released:Array[Callable]

var on_action:Dictionary[String, callableArray]
var on_action_physics:Dictionary[String, callableArray]

func subscribeInput(inputName:String, Raction:Callable, detectType:DETECTTYPE)->void:##키, 호출할 함수, 감지유형
	if (on_action.has(inputName) == false):
		on_action[inputName] = callableArray.new()
	match detectType:
		DETECTTYPE.JUST_PRESSED:
			on_action[inputName].just_pressed.append(Raction)
		DETECTTYPE.PRESSED:
			on_action[inputName].pressed.append(Raction)
		DETECTTYPE.JUST_RELEASED:
			on_action[inputName].just_released.append(Raction)

func subscribeInputPhysics(inputName:String, Raction:Callable, detectType:DETECTTYPE = DETECTTYPE.PRESSED)->void:
	if (on_action_physics.has(inputName) == false):
		on_action_physics[inputName] = callableArray.new()
	match detectType:
		DETECTTYPE.JUST_PRESSED: ##쓸일이 사실상 없긴한데 일단은
			on_action_physics[inputName].just_pressed.append(Raction)
		DETECTTYPE.PRESSED:
			on_action_physics[inputName].pressed.append(Raction)
		DETECTTYPE.JUST_RELEASED: ##마찬가지로 쓸일이 사실상 없음
			on_action_physics[inputName].just_released.append(Raction)

func unsubscribeInput(inputName:String, Raction:Callable, detectType:DETECTTYPE)->void:##키, 호출할 함수, 감지유형
	if (on_action.has(inputName) == false):
		return
	match detectType:
		DETECTTYPE.JUST_PRESSED:
			on_action[inputName].just_pressed.erase(Raction)
		DETECTTYPE.PRESSED:
			on_action[inputName].pressed.erase(Raction)
		DETECTTYPE.JUST_RELEASED:
			on_action[inputName].just_released.erase(Raction)

func unsubscribeInputPhysics(inputName:String, Raction:Callable, detectType:DETECTTYPE = DETECTTYPE.PRESSED)->void:
	if (on_action_physics.has(inputName) == false):
		return
	match detectType:
		DETECTTYPE.JUST_PRESSED: ##쓸일이 사실상 없긴한데 일단은
			on_action_physics[inputName].just_pressed.erase(Raction)
		DETECTTYPE.PRESSED:
			on_action_physics[inputName].pressed.erase(Raction)
		DETECTTYPE.JUST_RELEASED: ##마찬가지로 쓸일이 사실상 없음
			on_action_physics[inputName].just_released.erase(Raction)

func callArray(Rarray:Array[Callable])->void:
	for i in Rarray:
		i.call()

func _input(event:InputEvent)->void:
	for i in on_action:
		if (event.is_action_pressed(i)):
			callArray(on_action[i].pressed)
			
func _process(delta)->void:
	for i in on_action:
		if (Input.is_action_just_pressed(i)):
			callArray(on_action[i].just_pressed)
		if (Input.is_action_just_released(i)):
			callArray(on_action[i].just_released)

func _physics_process(delta)->void:
	for i in on_action_physics:
		if (Input.is_action_just_pressed(i)):
			callArray(on_action_physics[i].just_pressed)
		if (Input.is_action_pressed(i)):
			callArray(on_action_physics[i].pressed)
		if (Input.is_action_just_released(i)):
			callArray(on_action_physics[i].just_released)
