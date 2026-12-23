# 2. 명중, 빗나감 표시
## 원리
맞음은 **몸에서**, 빗나감은 **몸 밖에서** 일어나게 한다. 글자를 읽기 전에 위치만으로 구별된다.

| | 순서 |
|---|---|
| 명중 | 총구 화염 → 몸까지 가는 총알 줄 0.06초 → 하얗게 0.08초, 좌우 흔들림 0.15초 → 머리 위에 남은 체력 칸 1초 |
| 빗나감 | 총구 화염 → **몸 옆으로 지나가는** 총알 줄 → 뒤에 먼지 → 작은 회색 "빗나감" |
| 쓰러짐 | 0.3초 동안 넘어지고 사라짐 |

## 왜 이렇게
- **숫자 "-1"을 없앰**: 피해가 거의 늘 1이라 숫자에 정보가 없다. 대신 남은 체력을 칸으로 보여 준다. 적은 평소에 체력이 안 보여서 이때가 유일하다.
- **하얀 번쩍임은 셰이더로**: `Sprite3D`의 `modulate`는 1을 넘지 못해 더 밝아지지 않는다.
- **쓰러지는 그림만 남김**: 병력은 규칙에서 바로 빠진다. 넘어지는 동안에도 적 수, 승패, 엄폐물이 맞다.

## 쓰이는 곳
`shoot`과 `takeHit`이 부른다. 자동소총(5단계), BTR(6단계), 추격(7단계)도 같은 `hitEffectClass`를 쓴다.

## 정할 것
- **2-1. 표시 방식:** 가) 명중은 글자 없이, 빗나감만 작은 글자 (추천) / 나) 지금처럼 "-1"도 띄움. 근거는 [hitIndicator.md](../hitIndicator.md)

## 코드
> `patches/2_hitMark.patch`에 이 단계에서 바뀌는 것이 그림까지 모두 들어 있다. `code/2_hitMark/`에는 이 단계까지 끝난 스크립트가 있다. 새 함수는 옛 코드를 묶은 `"""`보다 **위에** 넣어야 켜진다.

### [hitEffectClass.gd](code/2_hitMark/battle/battleScenes/effects/hitEffectClass.gd)
**새 파일** (77줄). 위치는 `battle/battleScenes/effects/hitEffectClass.gd`
```gdscript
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
static func fire(Rparent:Node, Rshooter:Node3D, Rtarget:Node3D, Rhit:bool)->void:
	var effect:hitEffectClass = hitEffectClass.new()
	Rparent.add_child(effect)
	var from:Vector3 = Rshooter.global_position + Rshooter.global_basis * MUZZLE
	var to:Vector3 = Rtarget.global_position + Vector3(0, CHEST, 0)
	if not Rhit:
		var way:Vector3 = from.direction_to(to)
		var side:float = 1 if Global.Random.randf() < 0.5 else -1
		to += way.cross(Vector3.UP).normalized() * side * Global.Random.randf_range(1.0, 1.5) + way * 4
	effect.playFrames(FLASHES, from, 0.03)
	effect.drawTracer(from, to)
	if not Rhit:
		effect.playFrames(DUSTS, to, 0.06)
	await effect.get_tree().create_timer(0.3).timeout
	if is_instance_valid(effect):
		effect.queue_free()

##맞은 병력 머리 위에 남은 체력을 잠깐 보여 줌. 적은 미터가 없어서 이때만 보임
static func showPips(Rparent:Node, Rposition:Vector3, Rleft:int, Rmax:int)->void:
	var effect:hitEffectClass = hitEffectClass.new()
	Rparent.add_child(effect)
	effect.global_position = Rposition + Vector3(0, 5.6, 0)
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
	await effect.get_tree().create_timer(1.0).timeout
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
```

### [whiteFlash.gdshader](code/2_hitMark/battle/battleScenes/effects/whiteFlash.gdshader)
**새 파일** (9줄). 위치는 `battle/battleScenes/effects/whiteFlash.gdshader`
```gdscript
shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never;
// 그림의 모양대로 하얗게 덮음. Sprite3D의 modulate는 1을 넘지 못해 밝아지지 않기 때문
uniform sampler2D shape : source_color, filter_linear_mipmap;
uniform float amount : hint_range(0.0, 1.0) = 0.0;
void fragment() {
	ALBEDO = vec3(1.0);
	ALPHA = texture(shape, UV).a * amount;
}
```

### [vojnikClass.gd](code/2_hitMark/battle/battleScenes/vojnikClass/vojnikClass.gd)
**위쪽 변수 자리에 더할 것**
```gdscript
const FALLTIME:float = 0.3
```

**통째로 바꿀 함수:** `shoot`, `takeHit`, `popText`
```gdscript
func shoot(Rtgt:vojnikClass, Rhit:bool)->void:
	shotThisTurn = true
	coverGauge = maxi(coverGauge - 1, 0)
	showShot(true)
	hitEffectClass.fire(getLayer(), self, Rtgt, Rhit)
	if Rhit:
		Rtgt.takeHit(1)
	else:
		Rtgt.popText("빗나감")
	await wait(SHOTTIME)
	showShot(false)

func takeHit(Ramt:int)->void:
	hp -= Ramt
	visual.playHit()
	hitEffectClass.showPips(getLayer(), global_position, maxi(hp, 0), maxHp)
	if hp <= 0:
		fall()
	elif plan != plans.HOLD: ##맞은 적은 이번 행동을 잃음
		setPlan(plans.HOLD)

func popText(Rs:String)->void:
	var label:damageIndicator = TEXTSCENE.instantiate()
	getLayer().add_child(label) ##내가 사라져도 글은 남게 레이어에 붙임
	label.global_position = global_position + Vector3(0, 5, 0)
	label.pixel_size = 0.02 ##씬의 0.05는 연달아 뜰 때 글자끼리 겹침
	label.setText(Rs)
	label.set_process(false) ##움직임은 여기서. 빠르게 나타나 멈췄다가 흐려짐
	label.modulate = Color(0.8, 0.82, 0.8, 0)
	label.outline_modulate = Color(0, 0, 0, 0)
	var tween:Tween = label.create_tween()
	tween.set_parallel()
	tween.tween_property(label, "modulate:a", 1.0, 0.15)
	tween.tween_property(label, "outline_modulate:a", 0.8, 0.15)
	tween.tween_property(label, "position:y", label.position.y + 0.5, 0.15).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_QUAD)
	tween.chain().tween_interval(0.4)
	tween.chain().tween_property(label, "modulate:a", 0.0, 0.2)
	tween.tween_property(label, "outline_modulate:a", 0.0, 0.2)
	tween.chain().tween_callback(label.queue_free)
```

**새 함수:** `fall`. 순서는 상관없습니다
```gdscript
func fall()->void: ##쓰러짐. 규칙에서는 바로 빠지고, 그림만 잠깐 남아 넘어짐
	remove_child(visual)
	getLayer().add_child(visual)
	visual.global_transform = global_transform
	visual.area.collision_layer = 0 ##쓰러지는 그림은 안 눌리게
	var tween:Tween = visual.create_tween()
	tween.tween_property(visual, "rotation_degrees:z", 80.0, FALLTIME).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUAD)
	tween.tween_callback(visual.queue_free)
	leave()
```

### [visualizer.gd](code/2_hitMark/battle/visualizer.gd)
**위쪽 변수 자리에 더할 것**
```gdscript
const FLASHSHADER:Shader = preload("res://battle/battleScenes/effects/whiteFlash.gdshader")
const FLASHTIME:float = 0.08
const SHAKETIME:float = 0.15
const SHAKESIZE:float = 0.15
```

**새 함수:** `playHit`. 순서는 상관없습니다
```gdscript
func playHit()->void: ##맞음. 하얗게 번쩍이고 좌우로 흔들림
	for i in [front, back]:
		var cover:ShaderMaterial = ShaderMaterial.new()
		cover.shader = FLASHSHADER
		cover.set_shader_parameter("shape", i.texture)
		cover.set_shader_parameter("amount", 0.85)
		i.material_overlay = cover
	var tween:Tween = create_tween()
	tween.tween_property(self, "position:x", SHAKESIZE, SHAKETIME / 4)
	tween.tween_property(self, "position:x", -SHAKESIZE, SHAKETIME / 2)
	tween.tween_property(self, "position:x", 0.0, SHAKETIME / 4)
	await get_tree().create_timer(FLASHTIME).timeout
	if is_instance_valid(self):
		front.material_overlay = null
		back.material_overlay = null
```
