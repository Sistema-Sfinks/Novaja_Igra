extends Node3D
class_name visualCoverClass
@export var spriteBack:Sprite3D ##아군 기준 플레이어가 보통 바라보게되는 방향
@export var spriteFront:Sprite3D ##그 반대
@export var actual:coverClass
@export var area:Area3D
const OUTLINE_COLOR:Color = Color(0, 0.5, 1, 1)

func _ready()->void:
	deactivateArea()
	for sprite in [spriteBack, spriteFront]:
		var mat = sprite.material_override
		mat.set_shader_parameter("texture_albedo", sprite.texture)
		
##땜빵
func change_texture(new_texture: Texture2D, asdf:Texture2D) -> void:
	spriteBack.texture = new_texture  # 또는 spriteFront 등
	spriteBack.material_override.set_shader_parameter("texture_albedo", new_texture)
	spriteFront.texture = asdf # 또는 spriteFront 등
	spriteFront.material_override.set_shader_parameter("texture_albedo", asdf)

func activateArea()->void:
	area.enable()
func deactivateArea()->void:
	area.disable()

func blued()->void: ##원래 파래져야하는데 임시로
	spriteFront.material_override.set_shader_parameter("show_outline", true)
	spriteFront.material_override.set_shader_parameter("outline_color", OUTLINE_COLOR)
	spriteBack.material_override.set_shader_parameter("show_outline", true)
	spriteBack.material_override.set_shader_parameter("outline_color", OUTLINE_COLOR)
	
func unblued()->void:
	spriteFront.material_override.set_shader_parameter("show_outline", false)
	spriteBack.material_override.set_shader_parameter("show_outline", false)
