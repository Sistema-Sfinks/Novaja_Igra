# 구조 정리 원칙 (함수 · 객체 · 참조 · 초기화 순서)

> 측정값(2026-11-23, `resources/scenes`): 함수 305개 · 클래스 타입 `@export` 참조 64개 · 점이 4개 이상 이어지는 체인 34곳 · 주석 처리된 코드 76줄 · 빈 `_process`/`_ready` 3개 · `.tscn` signal 연결 9개
> 정리 후에 같은 측정을 다시 해서 줄었는지 확인한다(TC-28).

## 1. 안 쓰는 코드 판정
Godot에는 "사용되지 않는 함수" 경고가 없다. 그래서 **함수 이름을 검색**해서 판정한다. 아래 경로로 호출될 수 있으니 **모두** 확인해야 한다.

| 호출 경로 | 어디서 찾나 |
|---|---|
| 직접 호출 `x()` / `.x()` | `.gd` |
| 문자열 호출 `Callable(self,"x")`, `call_deferred("x")`, `connect("…", …"x")` | `.gd`에서 `"x"` 검색 |
| 에디터에서 연결한 signal | `.tscn`의 `[connection … method="x"]` |
| 엔진 콜백 `_ready`, `_process`, `_input`, `_gui_input`, `_enter_tree` … | 이름이 `_`로 시작하면 엔진이 부르므로 제외 |
| 이벤트/트리거의 `action()`, `check()`, `do()` | 부모 클래스를 통해 다형적으로 호출되므로 부모 쪽 호출을 확인 |

판정 결과는 4가지로 나눈다.
- **삭제**: 아무 데서도 호출하지 않는 함수, 주석 처리된 코드(어차피 git 기록에 남아 있음), 빈 `_process`/`_ready`(`pass`만 있는 것)
- **보류(TEMP)**: 계획된 기능의 빈 껍데기(`skillTreeClass`, `vojnikBrainClass`). `# TEMP(날짜): 무엇용` 주석을 붙인다.
- **통합**: 같은 일을 하는 함수 여러 개(`layerClass` 재귀 4개, `vojnikEnteredBack/Front` 같은 래퍼)
- **유지**

## 2. 소유 트리 (누가 누구를 만들고, 누가 책임지나)
모든 객체에는 **소유자가 정확히 하나** 있어야 한다. 참조 방향은 소유 트리를 따라 **아래로만** 향한다.

```
BattleRoot (씬 전환 단위)
└─ BattleController            ← 전투에 관련된 것은 전부 여기서 시작한다
   ├─ Map (floor/corridor/layer/cover)   공간. 유닛을 모른다
   ├─ BattleState              유닛·진영 목록의 유일한 저장소
   │  ├─ Faction[]
   │  └─ Unit[] (vojnik + hp + weapon)
   ├─ TurnStateMachine
   ├─ BattleCamera (subViewportAssembly)
   └─ BattleUI (interface)
```

## 3. 참조 3종 분류와 처리 방법
코드에 있는 참조 변수를 하나씩 아래 셋 중 하나로 분류한다.

| 종류 | 예 | 처리 |
|---|---|---|
| ⬇ 아래(소유한 자식) | `vojnik.hp`, `vojnik.visual`, `cover.visual` | 그대로 둔다. `@onready` 또는 `%UniqueName`으로 바꿔서 `@export` 지정을 줄인다 |
| ⬆ 위(부모/매니저) | `vojnik.manager`, `faction.manager`, `interface._manager`, `get_parent().…` | **signal로 대체**한다. 꼭 필요하면 소유자가 `setup()`으로 주입한다 |
| ↔ 옆(형제/먼 곳) | `vojnik.MyInterface`, `manager.battle.viewportAssembly`, `vojnik → camera` | **없앤다.** 공통 소유자(BattleController)가 signal을 받아서 중재한다 |

### 체인 규칙
- `a.b.c()`까지만 허용한다. `a.b.c.d()`처럼 점이 이어지면 "남의 내부를 알고 있다"는 신호다. 중간 객체에 함수를 하나 만들거나 signal로 바꾼다.

## 4. 단일 진실 원천 (중복 참조 제거)
같은 사실을 여러 곳에 저장하면 동기화 버그가 생긴다. 지금 `die()`가 목록 4개에서 직접 지우는 것이 그 결과다.

| 사실 | 지금 저장된 곳 | 정리 후 |
|---|---|---|
| 유닛이 어디에 있나 | `vojnik.cover`, `vojnik.layer`, `vojnik.corridor`, `cover.vojnikFront/Back`, `layer.vojniks` | **`vojnik.cover` + 슬롯 하나**만 저장한다. layer는 `cover.layer`, corridor는 `cover.layer.corridor`로 **계산**한다. `layer.vojniks`는 조회 함수로 바꾼다 |
| 전투에 있는 유닛 | `battleClass.vojniks`, `battleManager.vojniks`, `faction.vojniks` | **`BattleState` 하나**에만 저장한다. 진영별 목록은 조회(`unitsOf(faction)`)로 얻는다 |
| 유닛의 UI 버튼 | `vojnik.MyInterface` | UI가 `unit → 버튼` 사전을 가진다. 유닛은 UI를 모른다 |
| 매니저 | `battle.manager`, `vojnik.manager`, `faction.manager`, `interface._manager`, `viewport.manager` | BattleController가 필요한 객체에만 주입하거나 signal로 대체한다 |

규칙: **계산할 수 있는 값은 저장하지 않는다.** 저장한다면 캐시라고 이름에 표시하고 갱신하는 곳을 하나로 정한다.

## 5. 초기화 순서
### Godot의 실제 순서
- 노드를 트리에 추가하면 **자식의 `_ready`가 먼저**, 부모의 `_ready`가 나중에 실행된다. 형제끼리는 트리 순서대로 실행된다.
- `add_child()`를 하는 순간 그 노드 아래의 `_ready`가 즉시 실행된다.
- 따라서 `_ready`에서 부모나 형제의 값을 읽으면, 그 값이 **아직 설정되지 않았을 수 있다**(지금 `vojnik._ready`의 `get_parent().manager`가 이 경우).

### 확인 필요
- `battleManager.initialize`가 이미 `battle`의 자식인 vojnik을 `add_child`한다. 부모가 있는 노드는 `add_child`에 실패하므로 출력창에 에러가 떠 있을 가능성이 있다(TC-12에서 확인).

### 규칙: 3단계 초기화
| 단계 | 어디서 | 하는 일 |
|---|---|---|
| ① 생성 | `_init` / `_ready` | **자기 자신과 자기 자식만** 준비한다. 다른 객체를 읽지 않는다 |
| ② 연결 | 소유자의 `setup()`을 **명시적인 순서로** 호출 | 참조 주입, signal 연결 |
| ③ 시작 | `start()` | 첫 턴, 카메라 위치 등 동작 시작 |

BattleController의 `setup` 순서(예):
`Map.bake → BattleState 등록(진영 → 유닛 → 배치) → Camera.bind(map, state) → UI.bind(state) → TurnStateMachine.start()`
- 이 순서를 한 함수에서 한 줄씩 볼 수 있어야 한다. 순서가 바뀌면 동작이 달라지는 코드가 그 함수 밖에 있으면 안 된다.

## 6. 해체 순서
- 초기화의 역순으로 한다: 상태머신 정지 → UI/카메라 연결 해제 → 유닛 → 맵 → 컨트롤러
- `await`를 줄줄이 연결해서 해체하지 않는다. 소유자 하나만 `queue_free`하면 자식은 자동으로 해제된다. **소유 트리가 정리되면 `unload()` 함수 대부분이 필요 없어진다.**
- 오토로드(GraphicManager 등)의 signal에 연결했다면 해제할 때 끊는다. 또는 `CONNECT_*` 옵션과 노드 수명이 같이 끝나게 한다.

## 7. 클래스별 책임 한 줄 요약
정리할 때 각 클래스 파일의 맨 위에 `## 책임: …` 한 줄을 쓴다. 한 줄로 쓸 수 없으면 클래스를 나눠야 한다는 신호다.
