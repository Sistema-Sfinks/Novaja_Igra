@tool
extends EditorPlugin

var connectButton:Button
var disconnectButton:Button

func _enable_plugin():
	# Add autoloads here.
	pass


func _disable_plugin():
	# Remove autoloads here.
	pass
	
func _create_shortcut(key: Key, use_alt: bool = false, use_ctrl: bool = false, use_shift: bool = false) -> Shortcut:
	var shortcut:Shortcut = Shortcut.new()
	var event:InputEventKey = InputEventKey.new()
	event.keycode = key
	event.alt_pressed = use_alt
	event.ctrl_pressed = use_ctrl
	event.shift_pressed = use_shift
	shortcut.events = [event]
	return shortcut

func _enter_tree():
	connectButton = Button.new()
	connectButton.text = "선택된 레이어 모두 연결"
	connectButton.shortcut = _create_shortcut(KEY_C, true)
	connectButton.pressed.connect(connectLayer)
	add_control_to_container(EditorPlugin.CONTAINER_SPATIAL_EDITOR_MENU, connectButton)
	
	disconnectButton = Button.new()
	disconnectButton.text = "선택된 레이어 모두 분리"
	disconnectButton.shortcut = _create_shortcut(KEY_X, true)
	disconnectButton.pressed.connect(disconnectLayer)
	add_control_to_container(EditorPlugin.CONTAINER_SPATIAL_EDITOR_MENU, disconnectButton)


func _exit_tree():
	remove_control_from_container(EditorPlugin.CONTAINER_SPATIAL_EDITOR_MENU, connectButton)
	remove_control_from_container(EditorPlugin.CONTAINER_SPATIAL_EDITOR_MENU, disconnectButton)
	connectButton.queue_free()
	disconnectButton.queue_free()


func connectLayer()->void:
	var selected = EditorInterface.get_selection().get_selected_nodes()
	var undo_redo = get_undo_redo()
	undo_redo.create_action("레이어들 연결")
	
	var lys:Array[layerClass]
	for i in selected:
		if i is layerClass: lys.append(i)
	for i in lys:
		var ILP:ILayerProperty = i.get_node("ILayerProperty")
		ILP.junctions.append_array(lys)
		ILP.junctions.erase(i)
	
	undo_redo.commit_action()
	print("연결된 레이어들:", lys)
	
func disconnectLayer()->void:
	var selected = EditorInterface.get_selection().get_selected_nodes()
	var undo_redo = get_undo_redo()
	undo_redo.create_action("레이어들 분리")
	
	var lys:Array[layerClass]
	for i in selected:
		if i is layerClass: lys.append(i)
	for i in lys:
		var ILP:ILayerProperty = i.get_node("ILayerProperty")
		for j in lys:
			ILP.junctions.erase(j)
	
	undo_redo.commit_action()
	print("분리된 레이어들:", lys)
