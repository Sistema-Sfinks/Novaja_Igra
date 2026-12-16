extends Control
@export var image:TextureRect
var orientation:bool = false
var twe:Tween

func setImage(Ri:Texture)->void:
	image.texture = Ri
	image.flip_h = orientation
	if orientation:
		##image.set_anchors_preset(Control.PRESET_RIGHT_WIDE, true)
		image.set_anchors_and_offsets_preset(Control.PRESET_RIGHT_WIDE, Control.PRESET_MODE_MINSIZE)
	else: image.set_anchors_and_offsets_preset(Control.PRESET_LEFT_WIDE, Control.PRESET_MODE_MINSIZE)
	
func setOrientation(Ro:bool)->void:
	##image.flip_h = Ro
	orientation = Ro
	##if (image != null):
	image.flip_h = Ro
	if Ro:
		image.set_anchors_and_offsets_preset(Control.PRESET_RIGHT_WIDE, Control.PRESET_MODE_MINSIZE)
	else: image.set_anchors_and_offsets_preset(Control.PRESET_LEFT_WIDE, Control.PRESET_MODE_MINSIZE)
	
func popUp()->void:
	twe = create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	var amt:float = image.size.x
	var st:float
	var des:float
	if (image.flip_h):
		des = image.position.x
		##st = GraphicManager.resolution.x
		##des = GraphicManager.resolution.x-amt
		st = des + amt
	else: 
		st = -amt
		des = 0
	twe.tween_property(image, "position:x", st, 0.0)
	twe.tween_property(image, "position:x", des, 0.3)
	
func retract():
	twe = create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	var amt:float = image.size.x
	if (image.flip_h):
		twe.tween_property(image, "position:x", image.position.x + amt, 0.3)
	else: 
		twe.tween_property(image, "position:x", image.position.x -amt, 0.3)
