extends Node
var bt
var pk
func L(n): return pk.get_node("corridor/layer%d" % n)
func V(n): return pk.find_child(n, true, false)
func frames(n:int):
	for i in n: await get_tree().process_frame
	if n >= 20 and is_instance_valid(bt) and bt.get("interface") != null and is_instance_valid(bt.interface):
		while is_instance_valid(bt) and bt.interface.viewportAssembly.camera.isMoving(): await get_tree().process_frame
func open(stage:String="res://battle/battleClass/testBattle.tscn", prep:Callable=Callable()):
	pk = load(stage).instantiate()
	if prep.is_valid(): prep.call(pk)
	get_tree().root.add_child.call_deferred(Node.new())
	await get_tree().process_frame
	var dummy = Node.new(); get_tree().root.add_child(dummy); get_tree().current_scene = dummy
	Global.startBattle(pk)
	bt = get_tree().current_scene
	await frames(60)
	hideCuts()
	await frames(60)
	await get_tree().physics_frame
func hideCuts():
	for k in bt.interface.cutScenes:
		if is_instance_valid(bt.interface.cutScenes[k]) and bt.interface.cutScenes[k].visible: bt.interface.cutScenes[k].endCutScene()
func _enter_tree(): get_tree().create_timer(75.0, true, false, true).timeout.connect(func(): print("TIMEOUT"); get_tree().quit())
func screen(n:Node3D, h:float=2.5)->Vector2: return bt.interface.viewportAssembly.position + bt.interface.viewportAssembly.camera.unproject_position(n.global_position + Vector3(0,h,0))
func clickAt(p:Vector2):
	var e = InputEventMouseButton.new(); e.button_index = MOUSE_BUTTON_LEFT; e.pressed = true; e.position = p; e.global_position = p
	get_viewport().push_input(e, true)
	var u = e.duplicate(); u.pressed = false; get_viewport().push_input(u, true)
	await get_tree().process_frame
var fails = 0
func ok(c:bool, t:String):
	if not c: fails += 1
	print(("ok   " if c else "FAIL ") + t)
func done(): print("fails ", fails); get_tree().quit()
