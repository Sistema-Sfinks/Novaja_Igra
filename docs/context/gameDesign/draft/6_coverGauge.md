# 6. 엄폐도 미터와 체력 칸

## 원리
맞을 확률 = 1 − 엄폐도 ÷ 5, 가장 낮아도 10%. 도착하면 4칸, 처음 두 턴은 +1, 그 뒤로 −1, 쏘면 바로 −1.

| 턴 | 1 | 2 | 3 | 4 | 5 |
|---|---|---|---|---|---|
| 숨기만 | 20% | 10% | 10% | 20% | 40% |
| 계속 쏨 | 40% | 40% | 40% | 80% | 100% |

초안 코드에서 이 표와 같은 값이 나오는 것을 확인했다.

방향: 내 레이어에서 공격자 레이어 쪽과 내 정면의 내적이 0.5 이상(60도 안)이면 엄폐가 된다. 같은 레이어이거나 옆, 뒤면 100% 맞는다.

## 왜 이렇게
- **기억할 값은 둘**: 지금 칸(`coverGauge`)과 도착한 뒤 지난 턴(`stayed`).
- **확률 계산은 한 곳**: 4단계의 `getHitChance` 안만 바꾼다. 쏘는 쪽 코드는 그대로다.
- **미터는 읽기만**: `coverGaugeClass`는 병력의 값을 그려 줄 뿐 바꾸지 않는다. 떼어 내도 규칙은 돈다.
- **그림 파일이 필요 없음**: 흰 네모를 코드로 만들어 색만 입힌다.

## 쓰이는 곳
아군 옆에만 붙는다. 다음에 바뀔 칸이 깜빡이고, 두 칸 이하면 주황, 옆을 내주면 회색이다. 미터 바로 옆의 작은 **빨간 칸**은 남은 체력이고, 맞으면 위에서부터 어두워진다. 칸 수는 `maxHp`를 따른다.

## 정할 것 없음
미터 위치(`Vector3(1.7, 0.6, 0)`), 체력 칸 위치(`Vector3(2.25, 0.6, 0)`)와 색은 고도에서 보고 맞추면 된다.

## 코드
> 통째로 바꿀 때는 `code/6_coverGauge/`에 이 단계까지 끝난 파일이 있습니다. 60cdddc 뒤로 그 파일을 고치셨으면 아래처럼 함수별로 붙이세요. 새 함수는 옛 코드를 묶은 `"""`보다 **위에** 넣어야 켜집니다.

### [battleManager.gd](code/6_coverGauge/battle/battleScenes/battleManager/battleManager.gd)
**통째로 바꿀 함수:** `begin`
```gdscript
func begin(Rpack:battleClass)->void: ##battle.gd의 loadBattle이 부름
	pack = Rpack
	playerFaction = pack.factions[pack.playerFactionKey]
	phase = phases.PLAYER
	turnCount = 1
	for i in playerFaction.vojniks:
		var gauge:coverGaugeClass = coverGaugeClass.new()
		i.add_child(gauge)
		gauge.setup(i)
	for i in getEnemyFactions():
		i.planTurn(turnCount)
```

### [coverGaugeClass.gd](code/6_coverGauge/battle/battleScenes/vojnikClass/coverGaugeClass.gd)
**새 파일.** 위치는 `battle/battleScenes/vojnikClass/coverGaugeClass.gd`
```gdscript
extends Node3D
class_name coverGaugeClass ##병력 옆에 서는 엄폐도 다섯 칸(다음에 바뀔 칸이 깜빡임)과 그 옆의 체력 칸

const CELLSIZE:Vector2i = Vector2i(24, 36)
const CELLGAP:float = 0.85
const FULL:Color = Color(0.45, 0.85, 0.45)
const LOW:Color = Color(0.95, 0.45, 0.3) ##두 칸 이하
const EMPTY:Color = Color(0.1, 0.1, 0.1, 0.6)
const FLANKED:Color = Color(0.5, 0.5, 0.5, 0.6)
const HP:Color = Color(0.8, 0.05, 0.1)
const HPSCALE:float = 0.6 ##체력 칸은 엄폐도 칸보다 작게

var vojnik:vojnikClass
var cells:Array[Sprite3D]
var hpCells:Array[Sprite3D]
var time:float = 0

func setup(Rvojnik:vojnikClass)->void:
	vojnik = Rvojnik
	var image:Image = Image.create(CELLSIZE.x, CELLSIZE.y, false, Image.FORMAT_RGBA8)
	image.fill(Color.WHITE)
	var texture:ImageTexture = ImageTexture.create_from_image(image)
	for i in vojnikClass.GAUGEMAX:
		cells.append(addCell(texture, Vector3(1.7, 0.6 + CELLGAP * i, 0), 1.0))
	for i in vojnik.maxHp:
		hpCells.append(addCell(texture, Vector3(2.25, 0.6 + CELLGAP * HPSCALE * i, 0), HPSCALE))

func addCell(Rtexture:Texture2D, Rposition:Vector3, Rscale:float)->Sprite3D:
	var cell:Sprite3D = Sprite3D.new()
	cell.texture = Rtexture
	cell.pixel_size = 0.02 * Rscale
	cell.no_depth_test = true ##엄폐물에 가리지 않게
	cell.position = Rposition
	add_child(cell)
	return cell

func _process(delta:float)->void:
	time += delta
	for i in hpCells.size():
		hpCells[i].modulate = HP if i < vojnik.hp else EMPTY
	var gauge:int = vojnik.coverGauge
	var flanked:bool = vojnik.isFlanked()
	for i in cells.size():
		if flanked:
			cells[i].modulate = FLANKED
		elif i < gauge:
			cells[i].modulate = LOW if gauge <= 2 else FULL
		else:
			cells[i].modulate = EMPTY
	var next:int = gauge if vojnik.isGaugeGrowing() else gauge - 1
	if not flanked and next >= 0 and next < cells.size():
		cells[next].modulate = cells[next].modulate.lerp(Color.WHITE, 0.5 + 0.5 * sin(time * 6.0))
```

### [vojnikClass.gd](code/6_coverGauge/battle/battleScenes/vojnikClass/vojnikClass.gd)
**위쪽 변수 자리에 더할 것**
```gdscript
const GAUGEMAX:int = 5
const GAUGESTART:int = 4
const GROWTURNS:int = 2 ##새 엄폐물에서 이만큼은 차고, 그 뒤로 깎임
const MINCHANCE:float = 0.1
const COVERDOT:float = 0.5 ##정면에서 60도 안에서 온 공격만 막음
var coverGauge:int = GAUGESTART
var stayed:int = 0 ##도착한 뒤 지난 턴
```

**통째로 바꿀 함수:** `settle`, `shoot`, `getHitChance`, `startTurn`
```gdscript
func settle(Rcv:coverClass)->bool:
	if Rcv.slot != null:
		assert(false,"같은 초기 지점에 할당된 vojnik 존재")
		return false
	if cover == null: assert(false,"초기 지점 지정 안된 vojnik 존재")
	if cover.slot == self: ##내가 앉은 자리일 때만 비움
		cover.slot = null
	Rcv.slot = self
	cover = Rcv
	coverGauge = GAUGESTART
	stayed = 0
	adjustDirection()
	return true

func shoot(Rtgt:vojnikClass, Rhit:bool)->void:
	shotThisTurn = true
	coverGauge = maxi(coverGauge - 1, 0)
	showShot(true)
	if Rhit:
		Rtgt.takeHit(1)
	else:
		Rtgt.popText("빗나감")
	await wait(SHOTTIME)
	showShot(false)

func getHitChance(Rattacker:vojnikClass)->float: ##내가 맞을 확률
	if isCoveredFrom(Rattacker.getLayer()) == false:
		return 1.0
	return maxf(MINCHANCE, 1.0 - float(coverGauge) / GAUGEMAX)

func startTurn()->void:
	updateGauge()
	acted = false
	movedThisTurn = false
	shotThisTurn = false
```

**새 함수:** `isCoveredFrom`, `isFlanked`, `isGaugeGrowing`, `updateGauge`. 순서는 상관없습니다
```gdscript
func isCoveredFrom(Rlayer:layerClass)->bool:
	if Rlayer == getLayer():
		return false
	var toAttacker:Vector3 = getLayer().position.direction_to(Rlayer.position)
	return toAttacker.dot(-global_basis.z) >= COVERDOT

func isFlanked()->bool: ##지금 나를 쏠 수 있는 적 가운데 엄폐가 안 되는 적이 있나
	for i in getFoes():
		if i.canShoot(self) and isCoveredFrom(i.getLayer()) == false:
			return true
	return false

func isGaugeGrowing()->bool:
	return stayed < GROWTURNS

func updateGauge()->void: ##턴이 끝날 때 한 번
	coverGauge = clampi(coverGauge + (1 if isGaugeGrowing() else -1), 0, GAUGEMAX)
	stayed += 1
```
