extends Node3D
class_name hitEffectClass ##총 한 발의 눈에 보이는 것. 화염, 총알 줄, 먼지. 다 나오면 스스로 사라짐

const MUZZLE:Vector3 = Vector3(0, 3.7, -0.4) ##병력 기준 총구. 바라보는 쪽이 -z
const CHEST:float = 3.2
const PIXEL:float = 0.011
const TRACERTIME:float = 0.06
const TRACERWIDTH:float = 0.045
const FLASHES:Array[Texture2D] = [preload("res://battle/battleScenes/effects/flash1.png"), preload("res://battle/battleScenes/effects/flash2.png"), preload("res://battle/battleScenes/effects/flash3.png")]
const DUSTS:Array[Texture2D] = [preload("res://battle/battleScenes/effects/dust1.png"), preload("res://battle/battleScenes/effects/dust2.png"), preload("res://battle/battleScenes/effects/dust3.png")]

##빗나가면 몸 옆으로 눈에 띄게 비켜 지나가 뒤에 먼지를 냄
static func fire(Rparent:Node, Rshooter:Node3D, Rtarget:Node3D, Rhit:bool, Rsound:String = "shot")->void:
	var effect:hitEffectClass = hitEffectClass.new()
	Rparent.add_child(effect)
	var from:Vector3 = Rshooter.global_position + Rshooter.global_basis * MUZZLE
	var to:Vector3 = Rtarget.global_position + Vector3(0, CHEST, 0)
	if not Rhit:
		var way:Vector3 = from.direction_to(to)
		var side:float = 1 if Global.Random.randf() < 0.5 else -1
		to += way.cross(Vector3.UP).normalized() * side * Global.Random.randf_range(1.0, 1.5) + way * 4
	soundClass.play(Rsound)
	soundClass.play("hit" if Rhit else "miss")
	effect.playFrames(FLASHES, from, 0.03)
	effect.drawTracer(from, to)
	if not Rhit:
		effect.playFrames(DUSTS, to, 0.06)
	await effect.get_tree().create_timer(0.3).timeout
	if is_instance_valid(effect):
		effect.queue_free()

##기관포탄 하나. 줄과 큰 먼지
static func shell(Rparent:Node, Rfrom:Vector3, Rto:Vector3)->void:
	var effect:hitEffectClass = hitEffectClass.new()
	Rparent.add_child(effect)
	soundClass.play("cannon")
	effect.drawTracer(Rfrom, Rto)
	effect.playFrames(DUSTS, Rto, 0.08)
	await effect.get_tree().create_timer(0.35).timeout
	if is_instance_valid(effect):
		effect.queue_free()

##맞은 병력 머리 위에 남은 체력을 잠깐 보여 줌. 적은 미터가 없어서 이때만 보임
static func showPips(Rparent:Node, Rposition:Vector3, Rleft:int, Rmax:int)->void:
	var effect:hitEffectClass = hitEffectClass.new()
	Rparent.add_child(effect)
	effect.global_position = Rposition + Vector3(0, 5.6, 0)
	effect.rotation.y = faceCameraClass.getYaw(effect, faceCameraClass.getLook(), false)
	var image:Image = Image.create(8, 8, false, Image.FORMAT_RGBA8)
	image.fill(Color.WHITE)
	var texture:ImageTexture = ImageTexture.create_from_image(image)
	for i in Rmax:
		var pip:Sprite3D = Sprite3D.new()
		pip.texture = texture
		pip.pixel_size = 0.05
		pip.position.x = (i - (Rmax - 1) / 2.0) * 0.55
		pip.no_depth_test = true
		pip.render_priority = 10
		pip.modulate = coverGaugeClass.HP if i < Rleft else coverGaugeClass.EMPTY
		effect.add_child(pip)
		var color:Color = pip.modulate
		pip.modulate.a = 0
		var tween:Tween = pip.create_tween()
		tween.tween_property(pip, "modulate:a", color.a, 0.15)
		tween.tween_interval(0.6)
		tween.tween_property(pip, "modulate:a", 0.0, 0.35)
	await effect.get_tree().create_timer(1.15).timeout
	if is_instance_valid(effect):
		effect.queue_free()

func playFrames(Rframes:Array[Texture2D], Rposition:Vector3, Rtime:float)->void:
	var sprite:Sprite3D = Sprite3D.new()
	sprite.pixel_size = PIXEL
	sprite.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	sprite.no_depth_test = true
	sprite.render_priority = 5
	add_child(sprite)
	sprite.global_position = Rposition
	var tween:Tween = create_tween()
	for i in Rframes:
		tween.tween_callback(sprite.set_texture.bind(i))
		tween.tween_interval(Rtime)
	tween.tween_callback(sprite.hide)

func drawTracer(Rfrom:Vector3, Rto:Vector3)->void:
	var line:MeshInstance3D = MeshInstance3D.new()
	line.mesh = BoxMesh.new()
	line.mesh.size = Vector3(TRACERWIDTH, TRACERWIDTH, Rfrom.distance_to(Rto))
	var look:StandardMaterial3D = StandardMaterial3D.new()
	look.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	look.albedo_color = Color(1.0, 0.93, 0.7)
	line.material_override = look
	add_child(line)
	line.look_at_from_position((Rfrom + Rto) / 2, Rto)
	var tween:Tween = create_tween()
	tween.tween_interval(TRACERTIME)
	tween.tween_callback(line.hide)
