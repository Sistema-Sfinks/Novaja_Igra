extends Node3D
class_name visualVojnikClass
"""

const OutlineTextureUtils = preload("res://resources/scenes/battleScenes/spriteOutlineUtils.gd")
const OUTLINE_RADIUS: int = 3

@export var spriteBack: Sprite3D ## 아군 기준 플레이어가 보통 바라보게 되는 방향
@export var spriteFront: Sprite3D ## 그 반대
@export var actual: vojnikClass
@export var area: Area3D
@export var damageIndicatorScene: PackedScene

var front: Vector3

enum OutlineColor { NONE, RED, WHITE }
const OUTLINE_COLORS = {
	OutlineColor.RED: Color(1, 0, 0, 1),
	OutlineColor.WHITE: Color(1, 1, 1, 1),
}

func _ready() -> void:
	deactivateArea()
	if is_instance_valid(actual) and is_instance_valid(actual.layer):
		adjustFront(actual.layer)
	update_cover_sorting()

func indicateDamage(Rstring: String) -> void:
	var newI: damageIndicator = damageIndicatorScene.instantiate()
	get_parent().get_parent().add_child(newI)
	newI.setText(Rstring)
	newI.set_position(global_position + Vector3(0, 8, 0))
	newI.set_rotation(actual.manager.battle.viewportAssembly.camera.rotation)
	await newI.startTimer(1)

func adjustFront(Rlayer: layerClass) -> void:
	var newbasis: Basis = Basis.from_euler(Rlayer.corridor.orient * PI / 180.0)
	if actual.isDirectionFlipped:
		front = newbasis.z
	else:
		front = -newbasis.z

func shakeSelf() -> void:
	var twe: Tween = create_tween().set_trans(Tween.TRANS_EXPO)
	twe.tween_property(self, "position", position + (1.5 * front), 0.3)
	twe = create_tween().set_trans(Tween.TRANS_EXPO)
	twe.tween_property(self, "position", position, 0.3)

func activateArea() -> void:
	area.enable()

func deactivateArea() -> void:
	area.disable()

func set_outline(color: OutlineColor) -> void:
	var should_show: bool = color != OutlineColor.NONE
	for sprite in [spriteBack, spriteFront]:
		var outline: Sprite3D = OutlineTextureUtils.get_outline_sprite(sprite, should_show, OUTLINE_RADIUS)
		if outline == null:
			continue
		outline.visible = should_show
		if should_show:
			outline.modulate = OUTLINE_COLORS[color]

func change_texture(back_texture: Texture2D, front_texture: Texture2D) -> void:
	# Keep the back/front texture mapping fixed; facing is handled by the visual root rotation.
	spriteBack.texture = back_texture
	spriteFront.texture = front_texture
	OutlineTextureUtils.get_outline_sprite(spriteBack, false, OUTLINE_RADIUS)
	OutlineTextureUtils.get_outline_sprite(spriteFront, false, OUTLINE_RADIUS)

func set_direction(flipped: bool) -> void:
	var base_rotation: Vector3 = Vector3.ZERO
	if is_instance_valid(actual) and is_instance_valid(actual.corridor):
		base_rotation = actual.corridor.orient
	rotation_degrees = base_rotation + (Vector3(0, 180, 0) if flipped else Vector3.ZERO)
	update_cover_sorting()

## Keep depth ordering tied to the occupied cover slot, not to which face texture is visible.
## Negative sorting_offset is behind the cover; positive is in front.
func update_cover_sorting() -> void:
	#if not is_instance_valid(actual) or not is_instance_valid(actual.cover):
	#	return

	var offset: float
	if actual.cover.vojnikBack == actual:
		offset = -1.0
	elif actual.cover.vojnikFront == actual:
		offset = 1.0
	else:
		return

	var camera_flipped := false ##이 아래가 맨처음에 조건문 안으로 안들어가짐
	if is_instance_valid(actual.manager) and is_instance_valid(actual.manager.battle):
		var viewport_assembly = actual.manager.battle.viewportAssembly
		if is_instance_valid(viewport_assembly):
			camera_flipped = viewport_assembly.isCameraDirectionFlipped

	if camera_flipped:
		offset *= -1.0

	_apply_sorting_offset(spriteBack, offset)
	_apply_sorting_offset(spriteFront, offset)

func _apply_sorting_offset(sprite: Sprite3D, value: float) -> void:
	if not is_instance_valid(sprite):
		return
	sprite.sorting_offset = value
	var outline := sprite.get_node_or_null("OutlineSprite") as Sprite3D
	if is_instance_valid(outline):
		outline.sorting_offset = value - 0.01

func redded() -> void:
	set_outline(OutlineColor.RED)

func unredded() -> void:
	set_outline(OutlineColor.NONE)

func selected() -> void:
	set_outline(OutlineColor.WHITE)
"""
