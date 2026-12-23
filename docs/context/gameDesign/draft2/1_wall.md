# 1. 벽과 배경
## 원리
레이어 하나는 무대 세트 한 칸이다. 왼쪽 벽, 오른쪽 벽, 바닥, 앞쪽 틀의 네 장을 그 칸에만 세우면, 칸이 이어져 복도가 된다. 휠로 앞으로 가면 벽이 실제로 다가온다.

## 왜 이렇게
- **칸마다 따로**: 배경 한 장이면 앞으로 가도 그림이 그대로라 이상하다. 칸이면 갈래 입구의 벽만 비워 진짜로 뚫을 수 있다.
- **그림은 인스펙터에서 바꿈**: `left`, `right`, `ground`, `frame`에 다른 그림을 넣으면 임무 2, 3의 벽이 된다. 비우면 뚫린다.
- **`closed`**: 회랑이 끝나는 칸에 켜면 먼 쪽을 막는다. 안 켜면 끝이 검게 보인다.
- **멀수록 어둡게**: 끝에서 갑자기 끊겨 보이지 않는다.
- **카메라 `near`를 11로**: 카메라 바로 앞의 틀이 화면을 가리는 것을 막는다.

## 쓰이는 곳
`wallClass.tscn`을 `layer`의 자식으로 하나씩 놓는다. 있으면 개발용 초록 판(`visualLayer`)은 저절로 숨는다. 카메라 뒤와 회랑 끝이 비어 보이면 레이어 없이 벽만 한 칸 더 놓는다.

## 정할 것
- **1-1. 배경을 무엇으로:** 가) 칸마다 `wallClass` (추천) / 나) 지금처럼 스테이지마다 배경 그림 한 장
- 들어 있는 공장 그림 네 장은 에셋 세션의 완성본이다. **그 장면을 아직 확인하지 않으셨으니** 마음에 안 들면 그림만 바꾸면 된다.

## 코드
> `patches/1_wall.patch`에 이 단계에서 바뀌는 것이 그림까지 모두 들어 있다. `code/1_wall/`에는 이 단계까지 끝난 스크립트가 있다. 새 함수는 옛 코드를 묶은 `"""`보다 **위에** 넣어야 켜진다.

**같이 들어가는 파일:** `dust1.png`, `dust2.png`, `dust3.png`, `flash1.png`, `flash2.png`, `flash3.png`, `floor.png`, `frame.png`, `wall.png`, `window.png` (`battle/battleScenes/effects/`, `battle/battleScenes/layerClass/factory/`)

### [camera.gd](code/1_wall/battle/battleClass/camera.gd)
**위쪽 변수 자리에 더할 것**
```gdscript
const NEAR:float = 11 ##15면 화면 가장자리의 벽이 잘려 빈 띠가 생김
```

**통째로 바꿀 함수:** `_ready`
```gdscript
func _ready()->void:
	near = NEAR
	noise.seed = Global.Random.randf()
	noise.noise_type = FastNoiseLite.TYPE_PERLIN # 부드러운 곡선
	noise.frequency = 0.02 # 완만한 파형 유지
```

### [wallClass.gd](code/1_wall/battle/battleScenes/layerClass/wallClass.gd)
**새 파일** (55줄). 위치는 `battle/battleScenes/layerClass/wallClass.gd`
```gdscript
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
```

### [wallClass.tscn](code/1_wall/battle/battleScenes/layerClass/wallClass.tscn)
**새 파일** (6줄). 위치는 `battle/battleScenes/layerClass/wallClass.tscn`
```gdscript
[gd_scene load_steps=2 format=3]

[ext_resource type="Script" path="res://battle/battleScenes/layerClass/wallClass.gd" id="1_wall"]

[node name="wallClass" type="Node3D"]
script = ExtResource("1_wall")
```
