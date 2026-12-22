# 1. BFS 거리표

## 원리
시작 레이어에 물을 부으면 가까운 곳부터 한 칸씩 번진다. 줄(큐)에 넣은 순서대로 꺼내므로 1칸짜리가 모두 나온 뒤에야 2칸짜리가 나온다. 그래서 **처음 적힌 값이 가장 짧은 거리**다. 이미 표에 있으면 건너뛰니 길이 고리 모양이어도 끝난다.

## 왜 이렇게
- **Dictionary 셋**: 이미 쓰는 `degrees`와 같은 모양이다. 레이어를 넣으면 값이 나온다.
- **셋을 한 번에**: 첫걸음과 곧은지는 앞 레이어의 값을 물려받으면 되므로, 길을 되짚는 코드가 필요 없다.
- **병력은 안 넣음**: 지도만 담아야 누가 움직여도 표가 틀려지지 않는다. 누가 있는지는 `cover.slot`이 안다.
- **레이어마다 자기 표**: 쓰는 쪽은 늘 "내 레이어에서 저 레이어까지"를 묻는다. 회랑을 찾아갈 필요가 없다.

## 쓰이는 곳
| 표 | 쓰는 곳 |
|---|---|
| `distances` | 이동(1칸), 사거리, 가장 가까운 적, 적이 누구를 노릴지 |
| `firstSteps` | 바라볼 방향, 적이 다가오거나 도망칠 다음 칸 |
| `straights` | 모퉁이 너머 사격 막기 (`layer2`에서 `layer5`는 false) |

## 정한 것 (12/23)
- **1-1. 어디에 두나:** 가) 레이어마다 (**결정**) / 나) `corridorClass`
- **1-2. 전투 중 길이 바뀌나:** 가) 없음 (**결정**) / 나) 있음. 나)면 길이 바뀔 때 모든 레이어의 `measureDistances()`를 다시 부르면 된다.

## 코드
> 통째로 바꿀 때는 `code/1_bfs/`에 이 단계까지 끝난 파일이 있습니다. 60cdddc 뒤로 그 파일을 고치셨으면 아래처럼 함수별로 붙이세요. 새 함수는 옛 코드를 묶은 `"""`보다 **위에** 넣어야 켜집니다.

### [layerClass.gd](code/1_bfs/battle/battleScenes/layerClass/layerClass.gd)
**위쪽 변수 자리에 더할 것**
```gdscript
const STRAIGHTDOT:float = 0.8 ##이보다 덜 꺾이면 곧은 길로 침
var distances:Dictionary[layerClass, int] ##몇 칸 떨어졌나
var firstSteps:Dictionary[layerClass, layerClass] ##그리로 가려면 처음 밟을 이웃
var straights:Dictionary[layerClass, bool] ##거기까지 길이 곧은가
```

**통째로 바꿀 함수:** `_ready`
```gdscript
func _ready()->void:
	add_to_group("G_Layer")
	measureDegrees()
	measureDistances()
	var childs:Array[Node] = get_children()
	for i in childs:
		if i is coverClass:
			covers.append(i)
```

**새 함수:** `measureDistances`. 순서는 상관없습니다
```gdscript
func measureDistances()->void:
	distances = {self: 0}
	firstSteps = {self: self}
	straights = {self: true}
	var prevs:Dictionary[layerClass, layerClass] = {}
	var queue:Array[layerClass] = [self]
	while not queue.is_empty():
		var now:layerClass = queue.pop_front()
		for next in now.junctions:
			if distances.has(next):
				continue
			distances[next] = distances[now] + 1
			prevs[next] = now
			queue.append(next)
			if now == self:
				firstSteps[next] = next
				straights[next] = true
			else:
				firstSteps[next] = firstSteps[now]
				var before:Vector3 = prevs[now].position.direction_to(now.position)
				var after:Vector3 = now.position.direction_to(next.position)
				straights[next] = straights[now] and before.dot(after) >= STRAIGHTDOT
```
