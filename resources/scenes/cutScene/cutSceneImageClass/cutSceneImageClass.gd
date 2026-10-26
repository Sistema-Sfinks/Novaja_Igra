extends Control
@export var image:TextureRect
var orientation:bool = false
func setImage(Ri:Texture)->void:
	image.texture = Ri
	image.flip_h = orientation
	if orientation:
		image.set_anchors_preset(Control.PRESET_RIGHT_WIDE)
	else: image.set_anchors_preset(Control.PRESET_LEFT_WIDE)
	
func setOrientation(Ro:bool)->void:
	##image.flip_h = Ro
	orientation = Ro
	if (image != null):
		image.flip_h = Ro
		if Ro:
			image.set_anchors_preset(Control.PRESET_RIGHT_WIDE)
		else: image.set_anchors_preset(Control.PRESET_LEFT_WIDE)

func popUp()->void:
	var amt:float = image.size.x
	var twe:Tween = create_tween().set_parallel(true).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	var st:float
	if (image.flip_h):
		st = image.position.x + amt
	else: st = -amt
	twe.tween_property(image, "position:x", st, 0.0)
	twe.tween_property(image, "position:x", 0, 0.3)
