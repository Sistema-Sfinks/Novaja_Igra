extends Node3D
class_name wallClass ##회랑 한 칸의 벽. 왼 벽, 오른 벽, 바닥, 틀 네 장. 레이어 밑에 두거나, 회랑 끝에 따로 둠(장식 칸)

@export var left:Texture2D = preload("res://battle/battleScenes/layerClass/factory/wall.png") ##비우면 그쪽이 뚫림(갈래)
@export var right:Texture2D = preload("res://battle/battleScenes/layerClass/factory/window.png")
@export var ground:Texture2D = preload("res://battle/battleScenes/layerClass/factory/floor.png")
@export var frame:Texture2D = preload("res://battle/battleScenes/layerClass/factory/frame.png")
@export var closed:bool = false ##회랑이 여기서 막히나. 켜면 먼 쪽에 벽을 세움

const PIXEL:float = 0.011 ##병력과 같은 값이라야 알갱이 크기가 같음
const HALF:float = 9.6 ##회랑 폭의 절반
const FLOORY:float = -5.4
const WALLY:float = 0.85
const FRAMEPOSITION:Vector3 = Vector3(0, 1.0, 5) ##칸과 칸의 이음매를 덮음
const NEARLIGHT:float = 22 ##여기까지는 밝고
const FARLIGHT:float = 70 ##여기서 가장 어두움
const DARKEST:float = 0.62

var pieces:Array[Sprite3D]

func _ready()->void:
	if get_parent() is layerClass and get_parent().has_node("visualLayer"): ##개발용 초록 판은 벽이 있으면 안 보이게
		get_parent().get_node("visualLayer").visible = false
	addPiece(left, Vector3(-HALF, WALLY, 0), Vector3(0, 90, 0))
	addPiece(right, Vector3(HALF, WALLY, 0), Vector3(0, -90, 0))
	addPiece(ground, Vector3(0, FLOORY, 0), Vector3(-90, 0, 0))
	var front:Sprite3D = addPiece(frame, FRAMEPOSITION, Vector3.ZERO)
	if closed:
		for i in [-1, 1]:
			addPiece(left, Vector3(i * 5.0, WALLY, -5), Vector3.ZERO)
	if front != null: ##틀은 가운데가 뚫려 있음
		front.alpha_cut = SpriteBase3D.ALPHA_CUT_DISCARD

func addPiece(Rtexture:Texture2D, Rposition:Vector3, Rdegrees:Vector3)->Sprite3D:
	if Rtexture == null:
		return null
	var piece:Sprite3D = Sprite3D.new()
	piece.texture = Rtexture
	piece.pixel_size = PIXEL
	piece.position = Rposition
	piece.rotation_degrees = Rdegrees
	piece.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	piece.alpha_cut = SpriteBase3D.ALPHA_CUT_OPAQUE_PREPASS
	add_child(piece)
	pieces.append(piece)
	return piece

func _process(_delta:float)->void: ##멀수록 어둡게
	var camera:Camera3D = get_viewport().get_camera_3d()
	if camera == null:
		return
	var far:float = camera.global_position.distance_to(global_position)
	var light:float = lerpf(1, 1 - DARKEST, clampf(inverse_lerp(NEARLIGHT, FARLIGHT, far), 0, 1))
	for i in pieces:
		i.modulate = Color(light, light, light)
