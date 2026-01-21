extends CharacterBody2D
var unitscale  ##인원수. 계속 이거에 맞춰 콜리전 라디우스 갱신할것

func _ready():
	$CollisionShape2D.shape.radius = unitscale
func _physics_process(delta):
	$CollisionShape2D.shape.radius = unitscale
func add_scale(amt):
	unitscale += amt
