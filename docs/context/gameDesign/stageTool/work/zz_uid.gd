extends SceneTree
func _init():
	for i in 12: print("UID ", ResourceUID.id_to_text(ResourceUID.create_id()))
	quit()
