extends Node3D
class_name visualVojnikClass
@export var spriteBack:Sprite3D ##아군 기준 플레이어가 보통 바라보게되는 방향
@export var spriteFront:Sprite3D ##그 반대
@export var actual:vojnikClass #원래 이름이 vojnik이었는데 raycast시 모든 객체에 대한 일관성 위해 actual됨. vojnik이름으로 오류나면 확인
@export var area:Area3D
@export var damageIndicatorScene:PackedScene
var front:Vector3
##const SORTINGOFFSET = 1.0 #sprite를 두개로 분리하며 필요없어짐
enum OutlineColor { NONE, RED, WHITE }
const OUTLINE_COLORS = {
	OutlineColor.RED:   Color(1, 0, 0, 1),
	OutlineColor.WHITE: Color(1, 1, 1, 1),
}

func _ready()->void:
	print("vojnik(visual ready): ", actual)
	deactivateArea()
	adjustFront(actual.layer)
	for sprite in [spriteBack, spriteFront]:
		var mat = sprite.material_override
		mat.set_shader_parameter("texture_albedo", sprite.texture)
func init()->void:
	#actual = get_parent()
	print("vojnik(visual init): ", actual)
	
func indicateDamage(Rstring:String)->void:
	var newI:damageIndicator = damageIndicatorScene.instantiate()
	get_parent().get_parent().add_child(newI)
	newI.setText(Rstring)
	
	newI.set_position(global_position + Vector3(0, 8, 0))
	newI.set_rotation(actual.manager.battle.viewportAssembly.camera.rotation)
	await newI.startTimer(1)
	
func adjustFront(Rlayer:layerClass)->void:
	var newbasis:Basis = Basis.from_euler(Rlayer.corridor.orient * PI / 180.0)
	#var front:Vector3 if로 갈리니까 아예 전역으로뺌
	if (actual.isDirectionFlipped): front = newbasis.z
	else: front = -newbasis.z
	
func shakeSelf():
	var twe:Tween = create_tween().set_trans(Tween.TRANS_EXPO)
	twe.tween_property(self, "position", position + (1.5*front), 0.3)
	twe = create_tween().set_trans(Tween.TRANS_EXPO)
	twe.tween_property(self, "position", position, 0.3)
	
func activateArea()->void:
	area.enable()
func deactivateArea()->void:
	area.disable()
	
func set_outline(color: OutlineColor) -> void:
	var show = color != OutlineColor.NONE
	for sprite in [spriteBack, spriteFront]:
		sprite.material_override.set_shader_parameter("show_outline", show)
		if show:
			sprite.material_override.set_shader_parameter("outline_color", OUTLINE_COLORS[color])

func change_texture(back_texture: Texture2D, front_texture: Texture2D) -> void:
	if actual.isDirectionFlipped:
		spriteBack.texture = front_texture
		spriteBack.material_override.set_shader_parameter("texture_albedo", front_texture)
		spriteFront.texture = back_texture
		spriteFront.material_override.set_shader_parameter("texture_albedo", back_texture)
	else:
		spriteBack.texture = back_texture
		spriteBack.material_override.set_shader_parameter("texture_albedo", back_texture)
		spriteFront.texture = front_texture
		spriteFront.material_override.set_shader_parameter("texture_albedo", front_texture)
						
func set_direction(flipped: bool) -> void:
	spriteBack.flip_h = flipped
	spriteFront.flip_h = flipped

func redded() -> void:
	set_outline(OutlineColor.RED)

func unredded() -> void:
	set_outline(OutlineColor.NONE)

func selected() -> void:
	set_outline(OutlineColor.WHITE)
