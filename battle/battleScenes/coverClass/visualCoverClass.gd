extends Node3D
class_name visualCoverClass

@onready var spriteBack:Sprite3D = $"%spriteBack" ## 아군 기준 플레이어가 보통 바라보게 되는 방향
@onready var spriteFront:Sprite3D = $"%spriteFront" ## 그 반대
#@onready var actual: coverClass
@onready var area:Area3D = $"Area3D"

var backTexture:Texture2D = null
var sideTexture:Texture2D = null ##옆에서 본 그림. 앞 그림 이름 뒤에 _side가 붙은 파일. 없으면 비스듬히 세움

func _ready()->void:
	backTexture = spriteBack.texture
	var path:String = backTexture.resource_path.replace(".png", "_side.png") if backTexture != null else ""
	if path.ends_with("_side.png") and ResourceLoader.exists(path):
		sideTexture = load(path)

func _process(_delta:float)->void:
	if faceCameraClass.getLook() == Vector3.ZERO:
		return
	visible = not faceCameraClass.isTooNear(self)
	var turn:float = absf(faceCameraClass.getTurn(self))
	var side:bool = sideTexture != null and turn > faceCameraClass.SIDEFROM and turn < 180 - faceCameraClass.SIDEFROM
	if sideTexture != null:
		spriteBack.texture = sideTexture if side else backTexture
	if side:
		rotation.y = faceCameraClass.getYaw(self, faceCameraClass.getLook(), false)
	else:
		rotation.y = faceCameraClass.getTiltedYaw(self, turn < 90)

func setTint(Rcolor:Color)->void:
	spriteBack.modulate = Rcolor
	spriteFront.modulate = Rcolor


"""
const OutlineTextureUtils = preload("uid://c2ug8m2mf2l08")
const OUTLINE_RADIUS: int = 3



const OUTLINE_COLOR: Color = Color(0, 0.5, 1, 1)

func _ready() -> void:
	deactivateArea()
	if is_instance_valid(actual) and is_instance_valid(actual.get_parent()) and is_instance_valid(actual.get_parent().get_parent()):
		rotation_degrees = actual.layer.corridor.orient

func change_texture(back_texture: Texture2D, front_texture: Texture2D) -> void:
	spriteBack.texture = back_texture
	spriteFront.texture = front_texture
	OutlineTextureUtils.get_outline_sprite(spriteBack, false, OUTLINE_RADIUS)
	OutlineTextureUtils.get_outline_sprite(spriteFront, false, OUTLINE_RADIUS)

func activateArea() -> void:
	area.enable()

func deactivateArea() -> void:
	area.disable()

func blued() -> void:
	for sprite in [spriteBack, spriteFront]:
		var outline: Sprite3D = OutlineTextureUtils.get_outline_sprite(sprite, true, OUTLINE_RADIUS)
		if outline != null:
			outline.modulate = OUTLINE_COLOR
			outline.visible = true

func unblued() -> void:
	for sprite in [spriteBack, spriteFront]:
		var outline: Sprite3D = OutlineTextureUtils.get_outline_sprite(sprite, false, OUTLINE_RADIUS)
		if outline != null:
			outline.visible = false
"""
