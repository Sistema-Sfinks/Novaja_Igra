extends Node3D
class_name fallEffectClass ##쓰러지는 모습. 규칙에서는 이미 빠졌고 그림만 남아 무너짐. 다 끝나면 스스로 사라짐

enum styles {SLUMP, SINK, CRUMBLE} ##상체가 꺾이며 주저앉음, 엄폐물 뒤로 꺼짐, 선 채로 부스러짐
static var style:styles = styles.SLUMP

const DISSOLVE:Shader = preload("res://battle/battleScenes/effects/dissolve.gdshader")
const HIP:float = 2.9 ##발에서 허리까지. 여기서 꺾임
const OVERLAP:int = 16 ##꺾일 때 벌어지지 않게 하체를 위로 겹치는 픽셀

var upper:Node3D ##허리를 축으로 도는 상체
var lower:Node3D ##발을 축으로 도는 하체
var materials:Array[ShaderMaterial]

##Rback은 등이 보이나. Rpicture는 맞고 넘어가는 그림. 없으면 서 있는 그림을 접음
static func play(Rlayer:Node3D, Rsprite:Sprite3D, Rposition:Vector3, Rback:bool, Rpicture:Texture2D = null)->void:
	var effect:fallEffectClass = fallEffectClass.new()
	Rlayer.add_child(effect)
	effect.global_position = Rposition
	effect.rotation.y = faceCameraClass.getYaw(effect, Rsprite.global_basis.z, false) ##보이던 각도 그대로
	effect.runPicture(Rsprite, Rpicture if Rpicture != null else Rsprite.texture, Rpicture == null) ##접히는 그림은 어색해서 안 씀

func build(Rsprite:Sprite3D)->void:
	var picture:Texture2D = Rsprite.texture
	var wide:float = picture.get_width()
	var tall:float = picture.get_height()
	var unit:float = Rsprite.pixel_size
	var hipRow:float = clampf(tall / 2 + Rsprite.offset.y - HIP / unit, 1, tall - 1) ##그림 위에서 허리까지의 픽셀
	upper = Node3D.new()
	lower = Node3D.new()
	add_child(lower)
	add_child(upper)
	upper.position = Vector3(0, HIP, 0.02)
	addPart(upper, Rsprite, Rect2(0, 0, wide, hipRow), hipRow / 2 * unit)
	addPart(lower, Rsprite, Rect2(0, hipRow - OVERLAP, wide, tall - hipRow + OVERLAP), HIP - (tall - hipRow - OVERLAP) / 2 * unit)

func addPart(Rparent:Node3D, Rsprite:Sprite3D, Rregion:Rect2, Rheight:float)->void:
	var part:Sprite3D = Sprite3D.new()
	part.texture = Rsprite.texture
	part.pixel_size = Rsprite.pixel_size
	part.region_enabled = true
	part.region_rect = Rregion
	part.position.y = Rheight
	var look:ShaderMaterial = ShaderMaterial.new()
	look.shader = DISSOLVE
	look.set_shader_parameter("picture", Rsprite.texture)
	look.set_shader_parameter("pictureSize", Rsprite.texture.get_size())
	part.material_override = look
	materials.append(look)
	Rparent.add_child(part)

func runPicture(Rsprite:Sprite3D, Rpicture:Texture2D, Rstanding:bool)->void: ##번쩍인 직후 넘어가는 그림으로 바꾸고, 엄폐물 뒤로 떨어뜨림
	lower = Node3D.new()
	add_child(lower)
	addPart(lower, Rsprite, Rect2(Vector2.ZERO, Rpicture.get_size()), Rsprite.offset.y * Rsprite.pixel_size)
	var part:Sprite3D = lower.get_child(0)
	part.texture = Rpicture
	materials[0].set_shader_parameter("picture", Rpicture)
	materials[0].set_shader_parameter("pictureSize", Rpicture.get_size())
	part.flip_h = Rsprite.flip_h
	var ground:float = position.y
	setLook(0.85, "flash")
	var tween:Tween = create_tween()
	tween.tween_property(self, "position:y", ground + 0.35, 0.06).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT) ##맞고 살짝 밀려 올라감
	tween.tween_callback(setLook.bind(0.0, "flash"))
	var side:float = 1.0 if randf() < 0.5 else -1.0
	if Rstanding: ##넘어가는 그림이 없는 쪽. 발을 축으로 통째로 넘어감
		tween.set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
		tween.tween_property(lower, "rotation_degrees:z", side * 62.0, 0.42)
		tween.parallel().tween_property(self, "position:y", ground - 3.4, 0.42)
	else:
		tween.tween_interval(0.22) ##넘어가는 모습이 눈에 들어오게
		tween.set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
		tween.tween_property(self, "position:y", ground - 5.6, 0.5)
		tween.parallel().tween_property(lower, "rotation_degrees:z", side * 14.0, 0.5)
	tween.parallel().tween_method(setLook.bind("dark"), 0.0, 0.4, 0.4)
	tween.tween_method(setLook.bind("gone"), 0.0, 1.0, 0.25)
	tween.tween_callback(queue_free)

func setLook(Rvalue:float, Rname:String)->void:
	for i in materials:
		i.set_shader_parameter(Rname, Rvalue)

func run(Rside:float, Rback:bool)->void:
	var ground:float = position.y
	var tween:Tween = create_tween()
	setLook(0.85, "flash")
	tween.tween_property(upper, "rotation_degrees:z", -Rside * 9.0, 0.07) ##맞은 순간 젖혀짐
	tween.parallel().tween_property(self, "position:y", ground + 0.12, 0.07)
	tween.tween_callback(setLook.bind(0.0, "flash"))
	match style:
		styles.SLUMP:
			var bend:float = 38.0 if Rback else 72.0 ##등이 보이면 앞으로 고꾸라지는 것이라 덜 돌고 짧아짐
			tween.set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
			tween.tween_property(upper, "rotation_degrees:z", Rside * bend, 0.36)
			tween.parallel().tween_property(upper, "scale:y", 0.55 if Rback else 0.92, 0.36)
			tween.parallel().tween_property(lower, "rotation_degrees:z", Rside * 14.0, 0.36)
			tween.parallel().tween_property(self, "position:y", ground - 1.1, 0.4)
			tween.parallel().tween_method(setLook.bind("dark"), 0.0, 0.3, 0.4)
			tween.set_ease(Tween.EASE_OUT)
			tween.tween_property(upper, "rotation_degrees:z", Rside * (bend - 6.0), 0.09) ##바닥에 닿아 살짝 튐
			tween.tween_property(upper, "rotation_degrees:z", Rside * bend, 0.08)
			tween.tween_interval(0.35)
			tween.tween_method(setLook.bind("gone"), 0.0, 1.0, 0.5)
		styles.SINK:
			tween.set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
			tween.tween_property(self, "position:y", ground - 5.6, 0.42)
			tween.parallel().tween_property(upper, "rotation_degrees:z", Rside * 24.0, 0.3)
			tween.parallel().tween_method(setLook.bind("dark"), 0.0, 0.45, 0.4)
		styles.CRUMBLE:
			tween.tween_method(setLook.bind("dark"), 0.0, 0.6, 0.12)
			tween.tween_method(setLook.bind("gone"), 0.0, 1.0, 0.55)
	tween.tween_callback(queue_free)
