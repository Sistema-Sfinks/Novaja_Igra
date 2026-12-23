extends Node3D
class_name wallClass ##회랑 한 칸의 벽. 왼 벽, 오른 벽, 바닥, 틀 네 장. 레이어 밑에 두거나, 회랑 끝에 따로 둠(장식 칸)

@export var left:Texture2D = preload("res://battle/battleScenes/layerClass/factory/wall.png") ##비우면 그쪽이 뚫림(갈래)
@export var right:Texture2D = preload("res://battle/battleScenes/layerClass/factory/window.png")
@export var ground:Texture2D = preload("res://battle/battleScenes/layerClass/factory/floor.png")
@export var frame:Texture2D = preload("res://battle/battleScenes/layerClass/factory/frame.png")
@export var closed:bool = false ##회랑이 여기서 막히나. 켜면 먼 쪽에 벽을 세움
@export var outdoors:bool = false ##바깥. 멀어도 안 어두워짐
@export var rolling:float = 0 ##0보다 크면 바닥이 이 빠르기로 뒤로 흘러감. 달리는 차에서 본 것처럼
@export var door:bool = false ##막힌 벽의 오른쪽 반을 열린 문으로 비움. 적이 달아나는 뒷문

const PIXEL:float = 0.011 ##병력과 같은 값이라야 알갱이 크기가 같음
const HALF:float = 9.6 ##회랑 폭의 절반
const FLOORY:float = -5.4
const WALLY:float = 0.85
const FRAMEPOSITION:Vector3 = Vector3(0, 1.0, 5) ##칸과 칸의 이음매를 덮음
const NEARLIGHT:float = 22 ##여기까지는 밝고
const FARLIGHT:float = 70 ##여기서 가장 어두움
const DARKEST:float = 0.62

var pieces:Array[Sprite3D]
var floorPiece:Sprite3D
var solids:Array[Sprite3D] ##그 가운데 시야를 막는 벽. 바닥과 틀은 빼고

func _ready()->void:
	add_to_group("G_Wall")
	if get_parent() is layerClass and get_parent().has_node("visualLayer"): ##개발용 초록 판은 벽이 있으면 안 보이게
		get_parent().get_node("visualLayer").visible = false
	addSolid(left, Vector3(-HALF, WALLY, 0), Vector3(0, 90, 0))
	addSolid(right, Vector3(HALF, WALLY, 0), Vector3(0, -90, 0))
	floorPiece = addPiece(ground, Vector3(0, FLOORY, 0), Vector3(-90, 0, 0))
	var front:Sprite3D = addPiece(frame, FRAMEPOSITION, Vector3.ZERO)
	if closed:
		for i in ([-1] if door else [-1, 1]):
			addSolid(left, Vector3(i * 5.0, WALLY, -5), Vector3.ZERO)
	if front != null: ##틀은 가운데가 뚫려 있음
		front.alpha_cut = SpriteBase3D.ALPHA_CUT_DISCARD

func addSolid(Rtexture:Texture2D, Rposition:Vector3, Rdegrees:Vector3)->void:
	var piece:Sprite3D = addPiece(Rtexture, Rposition, Rdegrees)
	if piece != null:
		solids.append(piece)

func hasWindow()->bool: ##창문 그림이 있나. 장갑차는 창가만 쏠 수 있음
	return [left, right].any(func(i): return i != null and i.resource_path.get_file().begins_with("window"))

func hides(Rfrom:Vector3, Rto:Vector3)->bool: ##둘 사이를 이 칸의 벽이 가리나
	for i in solids:
		var from:Vector3 = i.to_local(Rfrom)
		var to:Vector3 = i.to_local(Rto)
		if from.z * to.z >= 0: ##벽의 같은 쪽
			continue
		var cross:Vector3 = from.lerp(to, from.z / (from.z - to.z))
		var half:Vector2 = i.texture.get_size() * PIXEL / 2
		if absf(cross.x) <= half.x and absf(cross.y) <= half.y:
			return true
	return false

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
	if rolling > 0 and floorPiece != null:
		floorPiece.position.z = fmod(Time.get_ticks_msec() / 1000.0 * rolling, 10.0) ##바닥 그림이 10마다 되풀이됨
	var camera:Camera3D = faceCameraClass.camera
	if not is_instance_valid(camera) or outdoors:
		return
	var far:float = camera.global_position.distance_to(global_position)
	var light:float = lerpf(1, 1 - DARKEST, clampf(inverse_lerp(NEARLIGHT, FARLIGHT, far), 0, 1))
	for i in pieces:
		i.modulate = Color(light, light, light)
