extends Node3D
class_name visualizer
@onready var frontP:AnimationPlayer = $front/AnimationPlayer
@onready var backP:AnimationPlayer = $back/AnimationPlayer
@onready var front:Sprite3D = $front
@onready var back:Sprite3D = $back
@onready var area:Area3D = $"%Area3D"

func setup(Falib:AnimationLibrary, Balib:AnimationLibrary)->void:
	frontP.add_animation_library("",Falib)
	backP.add_animation_library("",Balib)
	
func play(animName:String)->void:
	frontP.play(animName)
	backP.play(animName)
func playOnce(animName:String)->void:
	var prevAnimName:StringName = frontP.current_animation
	frontP.play(animName)
	frontP.queue(prevAnimName)
	backP.play(animName)
	backP.queue(prevAnimName)
	

func setTint(Rcolor:Color)->void:
	front.modulate = Rcolor
	back.modulate = Rcolor

const FRONTDOT:float = 0.5 ##엄폐 각도와 같은 값. 이보다 비껴 보면 등이 보임 = 엄폐가 안 되는 쪽

func _process(_delta:float)->void:
	var look:Vector3 = faceCameraClass.getLook()
	if look != Vector3.ZERO:
		var seenFront:bool = look.dot(-get_parent().global_basis.z) >= FRONTDOT
		rotation.y = faceCameraClass.getYaw(self, look, seenFront)

const FLASHSHADER:Shader = preload("res://battle/battleScenes/effects/whiteFlash.gdshader")
const FLASHTIME:float = 0.08
const SHAKETIME:float = 0.15
const SHAKESIZE:float = 0.15

func playHit()->void: ##맞음. 하얗게 번쩍이고 좌우로 흔들림
	for i in [front, back]:
		var cover:ShaderMaterial = ShaderMaterial.new()
		cover.shader = FLASHSHADER
		cover.set_shader_parameter("shape", i.texture)
		cover.set_shader_parameter("amount", 0.85)
		i.material_overlay = cover
	var tween:Tween = create_tween()
	tween.tween_method(shiftSprites, 0.0, SHAKESIZE, SHAKETIME / 4)
	tween.tween_method(shiftSprites, SHAKESIZE, -SHAKESIZE, SHAKETIME / 2)
	tween.tween_method(shiftSprites, -SHAKESIZE, 0.0, SHAKETIME / 4)
	await get_tree().create_timer(FLASHTIME).timeout
	if is_instance_valid(self):
		front.material_overlay = null
		back.material_overlay = null

func shiftSprites(Rx:float)->void: ##화면에서 좌우로
	front.position.x = Rx
	back.position.x = Rx

func setTextures(Rback:Texture2D, Rfront:Texture2D)->void:
	back.texture = Rback
	front.texture = Rfront
