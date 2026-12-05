# 참조 인벤토리 (TC-03 · TC-04)

> 작성 2026-12-05 (Claude). 분류 기준은 `ROADMAP/design/structureCleanup.md` §3.
> ⬇ = 소유한 자식(유지) · ⬆ = 부모/매니저(signal 또는 `setup()` 주입) · ↔ = 형제/먼 곳(없애고 공통 소유자가 중재)
> `view → model` 참조(visual.actual 등)는 의존 방향(data → model → flow → view)에 맞으므로 ⬆이어도 **유지**한다.

## 1. 현재 실제 트리 (캠페인 → 전투)
```
root
├─ (오토로드) Global, GraphicManager, Utils, AudioManager, EventManager
└─ battle (battle.gd)                         ← Global.loadScene으로 추가
   ├─ interface
   ├─ battleClass 인스턴스(testBattle 등)      ← loadBattle에서 add_child
   │  ├─ floor → corridor → layer → cover(+visual)
   │  ├─ factionRegular, factionRebel
   │  ├─ vojnik… (+visual, hp, weapon)        ← 레이어가 아니라 battleClass 바로 아래
   │  ├─ eventManager → trigger → event
   │  ├─ subViewportAssembly → subViewport → camera3D
   │  ├─ battleInterface (CanvasLayer)
   │  ├─ TextureRect (배경 그림)
   │  └─ CanvasLayer (컷신)
   └─ battleManager                           ← loadBattle에서 생성
      └─ inputManager
```
→ battleManager가 battleClass의 **형제**라서 manager 참조가 전부 ↔가 된다. 목표 트리(structureCleanup §2)에서는 BattleController가 나머지를 소유한다.

## 2. 클래스별 참조
| 클래스 | ⬇ 유지 | ⬆ | ↔ 제거 대상 |
|---|---|---|---|
| battle.gd | battleManager | — | — |
| battleClass | floor, factions, playerFaction, vojniks, interface, viewportAssembly, myCutScene | — | manager |
| battleManager | inputManager | rootBattle | battle, floor, interface, factions, playerFaction, turn, vojniks |
| subViewportAssembly | subViewport, camera | — | manager, currentLayer, focusVojnik |
| battleInterface | 컨테이너·버튼들 | battle | _manager, bakedVojniksControlAreas(유닛→UI 사전: 목표 구조에서 유지) |
| actionMenu | attack, move | battle, interface | manager, subjectVojnik, viewportAssembly, raycaster |
| healthInspector | 부위 바 7개 | battle, interface | Myvojnik |
| vojnikControlArea | — | interface | Myvojnik, MyhealthInspector |
| vojnikInterfaceButton | 라벨 | interface | MyVojnik |
| floor / corridor | corridors / layers | — | — |
| layer | covers | corridor(부모) | vojniks, junction |
| cover | visual | layer(부모) | vojnikBack, vojnikFront |
| faction | — | — | manager, hostile, friendly, vojniks |
| vojnik | weapon, hp, visual(model→view ⚠) | — | manager, faction, cover, layer, corridor, MyInterface(model→UI ⚠) |
| visualVojnik / visualCover | sprite, area | actual(view→model, 유지) | `actual.manager.battle.viewportAssembly…` 체인 |
| area_3d | collisionShape | visual(부모) | — |
| trigger_*Eliminated | event | battle | playerFaction |
| campaignButton | — | campaign | — |

⚠ = ⬇이지만 model이 view/UI를 아는 방향 → Phase 2-3(TC-23, TC-25)에서 signal로 바꾼다.

## 3. 중복 저장된 사실 (TC-04: structureCleanup §4 표에 없던 것)
| 사실 | 저장된 곳 | 정리 방향 |
|---|---|---|
| 현재 턴 | `battleManager.turn` + `turnIndex` | 인덱스 하나. turn은 조회 |
| 플레이어 진영 | `battleClass.playerFaction`, `battleManager.playerFaction`, `faction.isPlayer`, `trigger_*.playerFaction` | BattleState 한 곳 |
| floor | `battleClass.floor`, `battleManager.floor` | 하나 |
| interface / 카메라 | `battleClass.interface`·`battleManager.interface`, `battleClass.viewportAssembly`·`actionMenu.viewportAssembly` | 주입 1회 |
| 레이어 순서 | `layer.layerNum` + `corridor.layers` 배열 인덱스 (+ TM 이후 축 좌표 s) | bake로 한 번에 계산, validate로 검사 |
| 부모 참조 | `layer.corridor`, `cover.layer` (트리 부모와 같음) | bake에서 트리로 채움(TM-30) |
| 유닛 방향 | `vojnik.isDirectionFlipped` ↔ 슬롯(front/back) | `move()`가 `setDirection(!dir)`로 슬롯에서 계산함 → 슬롯 하나만 저장 |
| 카메라 방향 | `subViewportAssembly.front` + `isCameraDirectionFlipped`, `visualVojnik.front` | 카메라 상태 `(corridor, dir, layer)`에서 계산(corridorDirection §2.5) |
| 유닛 ↔ UI | `vojnik.MyInterface`, `vojnikInterfaceButton.MyVojnik`, `battleInterface.bakedVojniksControlAreas` | UI 쪽 사전 하나(TC-25) |
| 적대 관계 | `faction.hostile`, `faction.friendly` (양쪽 진영에 따로) | 비대칭 허용 여부 결정 필요(질문 Q7). 대칭이면 관계표 하나 |
| 이벤트 매니저 | 오토로드 `EventManager` + 전투 씬 안 `eventManager` 노드 | 같은 스크립트가 두 역할. 오토로드 쪽은 트리거가 비어 있음(질문 Q5) |
