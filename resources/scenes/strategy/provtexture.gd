extends Sprite2D


# Called when the node enters the scene tree for the first time.
func _ready():
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta):
	pass

func _input(event):
	if event is InputEventMouseButton:
		if (event.button_index == MOUSE_BUTTON_LEFT):
			if (is_pixel_opaque(get_local_mouse_position())):
				var num = get_parent().provnumber
				print(num)
				get_parent().get_parent().setselected(int(num))
