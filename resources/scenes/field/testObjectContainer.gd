extends AspectRatioContainer
var layer:MarginContainer = null

func _ready():
	size.x = $testObject/Sprite2D.texture.get_width() * 2
	size.y = $testObject/Sprite2D.texture.get_height() * 2
func _process(delta):
	size.x = $testObject/Sprite2D.texture.get_width() * 2
	size.y = $testObject/Sprite2D.texture.get_height() * 2

func setLayer(Rlayer:MarginContainer):
	layer = Rlayer
	$testObject.setLayer(Rlayer)
func update():
	scale.x = 1 - layer.ratio
	scale.y = 1 - layer.ratio
	##$testObject.update()
