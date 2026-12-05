# 초기화 흐름 (TC-05 · TC-13)

> 작성 2026-12-05 (Claude). 코드 읽기만으로 정리했다. 실제 출력창 에러는 TC-12(사용자 실행)로 확인한다.

## 1. 캠페인 버튼 클릭 → 첫 턴 (TC-05)
```
campaignButton._on_texture_button_pressed
→ campaign.startField(battlePath)
   ├ ResourceLoader.load(battlePath).instantiate()      battleClass 인스턴스 생성(아직 트리 밖)
   ├ await Global.loadScene(battle.tscn)                ※ loadScene은 코루틴이 아니라 await가 아무 일도 안 함
   │   ├ startFadeOut()
   │   ├ battle.tscn instantiate → root.add_child       battle/interface의 _ready
   │   └ pushSceneStack(campaign)                        campaign을 트리에서 뗌(나중에 pop으로 복귀 → _enter_tree → chkProgress)
   └ Global.currentScene.loadBattle(battleInstance)
       ├ add_child(battleClass)  ── 자식부터 _ready 실행 ──────────────
       │   ① floor/corridor/layer/cover: visualCover._ready → actual.layer.corridor.orient 읽음
       │   ② vojnik: visualVojnik._ready → actual.layer, actual.cover 읽음, manager는 null이라 정렬 일부 건너뜀
       │             vojnik._ready → manager = get_parent().manager  ※ 이 시점 battleClass.manager = null(씬에 미지정)
       │                            setDirection → visual이 layer.corridor.orient 읽음
       │   ③ eventManager: _process가 바로 돌기 시작(트리거 검사)
       │   ④ subViewportAssembly._ready → currentLayer.corridor.orient 읽음, GraphicManager signal 연결
       │   ⑤ battleInterface._ready → _manager(null) print
       │   ⑥ 컷신 _ready → 첫 장면 표시
       │   ⑦ battleClass._ready → myCutScene.visible = true   ※ testBattle2(3스테이지)는 myCutScene 미지정 → null 에러 예상
       ├ battleManager instantiate → add_child (_ready: pass)
       └ battleManager.initialize(battle, floor, factions, vojniks)
           1 inputManager 생성·add_child
           2 battle.manager = self → battle.init() → interface._manager, viewportAssembly.setManager/initialize(입력 구독)
           3 faction.manager = self, playerFaction.setPlayer(true)
           4 vojnik마다: add_child(vojnik) ※ 이미 battleClass의 자식 → 실패 예상(TC-12 확인)
                         manager = self (여기서야 manager가 채워짐)
                         visual.update_cover_sorting → iniialize → updatePosition → interface.bakeVojniksControlAreas
                         플레이어 진영이면 interface.addVojnikInterface
           5 setTurn(factions[0]) → interface.turnRolledTo     ※ gainTurn 없음(B7)
```
- 컷신과 전투가 **동시에** 초기화된다. 컷신이 클릭은 막지만(`accept_event`) 휠/키 입력(카메라 이동)은 전투로 들어갈 수 있다(확인 필요).

## 2. `_ready`에서 다른 객체를 읽는 곳 (TC-13 → ② 연결 단계로 옮길 대상)
| 위치 | 읽는 것 | 문제 |
|---|---|---|
| `vojnikClass._ready` | `get_parent().manager` | 항상 null. 실제 값은 initialize 4에서 들어옴 → 이 줄은 지금도 의미 없음 |
| `vojnikClass._ready` → `setDirection` | `layer.corridor.orient` (visual 경유) | 형제 트리의 값. 지금은 export 참조라 동작하지만 순서 의존 |
| `visualVojnikClass._ready` | `actual.layer`, `actual.cover`, `actual.manager…viewportAssembly` | manager가 null이라 카메라 반전 반영을 건너뜀 → initialize 4에서 다시 호출해 땜질 중 |
| `visualCoverClass._ready` | `actual.layer.corridor.orient` | 위와 같음 |
| `subViewportAssembly._ready` | `currentLayer.corridor.orient` | TC-17(`bind()`로 이동) |
| `battleInterface._ready` | `_manager` | 디버그 print뿐 |
| `settingWindow._ready` | `Global.settingWindow = self` | Global._ready도 같은 값을 대입(중복, 해는 없음) |
| `Global._ready` | `root.get_child(-1)` | 진단 D 항목 |

## 3. 3단계 초기화로 옮길 때의 순서 초안
`Map(bake: layerNum, s, links) → BattleState(진영 → 유닛 → 배치) → Camera.bind(map, state) → UI.bind(state) → 컷신 → TurnStateMachine.start()`
- 컷신을 `start()` 앞의 한 단계로 두면 "컷신 중 입력" 문제도 같이 정리된다.
