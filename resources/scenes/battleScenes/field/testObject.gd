extends Node2D
var layer:MarginContainer = null

#func setScale(Rscale:Vector2):
	#scale = Rscale
func setLayer(Rlayer:MarginContainer):
	layer = Rlayer
#func update():
	#scale.x = 1 - layer.ratio
	#scale.y = 1 - layer.ratio
	
