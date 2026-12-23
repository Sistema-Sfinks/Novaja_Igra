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
	

const BACKMUZZLE:Vector3 = Vector3(1.08, 4.45, -0.3) ##사격 그림에서 잰 총구. 등이 보일 때
const FRONTMUZZLE:Vector3 = Vector3(-0.5, 4.1, 0.4) ##앞이 보일 때

const SIDEMUZZLE:Vector3 = Vector3(-2.1, 4.4, 0.05) ##옆모습. 왼쪽을 볼 때

func getMuzzle()->Vector3: ##지금 보이는 그림의 총구(월드)
	if sideTexture != null and back.texture == sideTexture:
		return back.to_global(SIDEMUZZLE * Vector3(-1 if back.flip_h else 1, 1, 1))
	if back.global_basis.z.dot(faceCameraClass.getLook()) > 0:
		return back.to_global(BACKMUZZLE)
	return front.to_global(FRONTMUZZLE)

func setTint(Rcolor:Color)->void:
	front.modulate = Rcolor
	back.modulate = Rcolor

var aimWay:Vector3 = Vector3.ZERO ##쏘는 동안 보는 쪽(월드). ZERO면 몸이 향한 쪽
var backTexture:Texture2D = null
var sideTexture:Texture2D = null ##화면 왼쪽을 보는 옆모습. 없으면 앞뒤 그림을 비스듬히 세움

func _process(_delta:float)->void:
	if faceCameraClass.getLook() == Vector3.ZERO:
		return
	visible = not faceCameraClass.isTooNear(self) and not (get_parent() is vojnikClass and not get_parent().isTarget()) ##차와 운전병은 차 그림에 이미 있음
	var turn:float = faceCameraClass.getTurn(self)
	var side:bool = sideTexture != null and absf(turn) > faceCameraClass.SIDEFROM and absf(turn) < 180 - faceCameraClass.SIDEFROM
	if side:
		rotation.y = faceCameraClass.getYaw(self, faceCameraClass.getLook(), false)
	else:
		rotation.y = faceCameraClass.getTiltedYaw(self, isFrontSeen(turn))
	if backTexture != null: ##옆모습은 뒷면에 끼워 넣음. 오른쪽을 보면 뒤집음
		back.texture = sideTexture if side else backTexture
		back.flip_h = side and turn > 0

func isFrontSeen(Rturn:float)->bool: ##거의 옆이면, 지금 보는 자리 쪽을 향하는지로 정함. 우리를 겨누는 적이 등을 보이지 않게
	if absf(absf(Rturn) - 90) > 10 or faceCameraClass.watching == null:
		return absf(Rturn) < 90
	var toWatcher:Vector3 = faceCameraClass.watching.global_position - global_position
	toWatcher.y = 0
	return toWatcher.normalized().dot(faceCameraClass.getForward(self)) > 0.5

const FLASHSHADER:Shader = preload("res://battle/battleScenes/effects/whiteFlash.gdshader")
const FLASHTIME:float = 0.08
const SHAKETIME:float = 0.15
const SHAKESIZE:float = 0.15

func playHit()->void: ##맞음. 하얗게 번쩍이고 좌우로 흔들림
	for i in [front, back]:
		var cover:ShaderMaterial = ShaderMaterial.new()
		cover.shader = FLASHSHADER
		cover.render_priority = 1 ##그림보다 나중에 그려야 덮임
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

func setTextures(Rback:Texture2D, Rfront:Texture2D, Rside:Texture2D = null)->void:
	back.texture = Rback
	backTexture = Rback
	sideTexture = Rside
	front.texture = Rfront
	_process(0) ##옆모습인지 바로 정함. 자세를 바꾸자마자 쏘기 때문
