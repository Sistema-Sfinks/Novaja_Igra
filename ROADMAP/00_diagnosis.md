# 00. 현황 진단

GDScript 약 2,800줄, `.gd` 약 80개. 모든 것이 `resources/scenes/` 아래에 섞여 있다.
심각도: 🔴 버그/빌드 차단 · 🟠 구조 문제(확장을 막음) · 🟡 정리 대상 · ⏸ 의도된 임시 구현

> 사용자 확인(2026-11-23): B1은 의도한 임시 구현이다. 나머지 항목은 임시 구현이거나 실제 문제이며, 어느 쪽이든 정리 대상이다.

## A. 빌드·실행을 막는 문제 🔴

| # | 내용 | 위치 |
|---|---|---|
| A1 | 디스크에는 `Global.gd`, git에는 `global.gd`로 기록되어 대소문자가 다르다. Windows에서는 동작하지만 다른 환경에서 clone하거나 export하면 오토로드를 찾지 못할 수 있다. | `project.godot` [autoload], `resources/scenes/Global.gd` |
| A2 | 설정 파일 경로가 `res://settingFile.json`이다. export 빌드에서 `res://`는 **읽기 전용**이라 설정이 저장되지 않는다. → 2026-12-05 확인: 실제로는 **저장 코드 자체가 없다**(파일을 열기만 함). `design/settingsStorage.md` | `Global.gd:16` |

## B. 전투 로직 버그 🔴

| # | 내용 | 위치 |
|---|---|---|
| B1 | ⏸ **의도된 임시 구현**: `rand_weighted(...) <= 2`로 명중을 항상 참으로 둠. 2-7 명중 공식을 확정할 때 해제한다. | `vojnikClass.gd:153` |
| B2 | 무기는 `"miss"`를 반환하는데 `vojnik.attack`은 이 값을 `else`로 받아 `"blocked"`로 처리한다. 문자열 결과값끼리 서로 맞지 않는다. | `weaponClass.gd:25`, `vojnikClass.gd` attack |
| B3 | `counterAttack`이 `attack()`을 부른 뒤 `shotTemp()`를 한 번 더 호출한다(`attack` 안에서도 이미 호출함). | `vojnikClass.gd:181` |
| B4 | `layerNum - 1`을 범위 검사 없이 쓴다. `layerNum == 0`이면 인덱스가 -1이 되어 **마지막 레이어**를 가리킨다. | `vojnikClass.gd:61`, `factionClass.gd:39`, `subViewportAssembly.gd:85` |
| B5 | AI가 `bool` 타입인 `dir` 자리에 `-1`을 넘긴다(-1은 truthy라서 true로 처리됨). | `factionClass.gd:39` |
| B6 | `weaponClass.attack`이 실수(float)인 `rounds`로 반복문을 돌리고, `apUsagePerRound`는 쓰지 않는다. | `weaponClass.gd` |
| B7 | 첫 턴 진영은 `setTurn`만 호출되고 `gainTurn`이 호출되지 않아 AP 회복이나 AI 실행이 빠진다. | `battleManager.gd` initialize |
| B8 | `eventManager`가 `for` 순회 중에 배열에서 `erase`를 하고, `_process` 안에서 `await`도 한다. 요소를 건너뛰거나 같은 트리거가 겹쳐 실행될 수 있다. | `eventManager.gd:20,25` |
| B10 | `layerClass.initialize()`를 호출하는 곳이 없어서 `layerPos`가 항상 0이다 → 이동 거리와 이동 시간이 항상 0. 또 앞 방향 축이 레이어는 `-basis.x`, 카메라는 `-basis.z`로 서로 다르다. | `layerClass.gd:20`, `subViewportAssembly.gd:57`, `vojnikClass.gd:127` |
| B11 | `junction`이 선언만 되어 있고 쓰이지 않는다. 회랑 간 연결이 아직 구현되지 않음 → 맵 트랙(TM)에서 구현 | `layerClass.gd` |
| B9 | `distribution`(Node)을 `@export` 기본값에서 `.new()`로 만든다. 이 노드들은 트리에 붙지도, 해제되지도 않는 orphan Node로 남는다. | `coverClass.gd`, `vojnikHPClass.gd` |

## C. 구조 문제 🟠

| # | 내용 | 영향 |
|---|---|---|
| C1 | **로직이 화면을 직접 부른다**: `vojnik.updatePosition` → `interface.bakeVojniksControlAreas`, `indicateDamage` → `viewportAssembly.setFocusVojnik`, `hp.damagePart` → `get_parent().visual.shakeSelf()` | 로직을 테스트하거나 교체할 수 없고, AI가 시뮬레이션을 돌릴 수 없다. |
| C2 | **순환 참조**: vojnik ↔ manager ↔ battle ↔ interface ↔ viewportAssembly. `vojnik._ready`가 `get_parent().manager`를 가져다 쓴다. | 초기화 순서에 의존해서 쉽게 깨진다. |
| C3 | **결과를 문자열로 반환**: `"positive"/"negative"/"hit"/"he's dead"/"blocked"/"miss"/"missed"/"dead"` | 오타가 나도 런타임에 그대로 통과한다(B2의 원인). |
| C4 | **`Callable` 배열로 signal을 직접 구현**: `on_move`, `on_attack`, `on_die` 등 | Godot `signal`과 기능이 겹친다. |
| C5 | **`Global`이 모든 일을 맡는다**: 씬 스택, 페이드, 설정 창, 상수, 난수, 부스용 `stg1~3` | 진행도 저장과 확장이 불가능하다. |
| C6 | **진행도가 bool 변수 3개**이고 이벤트 클래스도 `event_tmpStg1Clr/2/3` 3개로 하드코딩되어 있다. | 스테이지 추가와 세이브가 불가능하다. |
| C7 | **유닛·무기 데이터가 씬(`.tscn`)의 `@export`에 박혀 있다.** 부스용 텍스처(`idleback` 등)도 vojnik 안에 있다. | 편성, 캠페인, 세이브를 만들려면 데이터가 Resource로 분리되어야 한다. |
| C8 | **턴 흐름이 암묵적이다**: `rollTurn`, `gainTurn`, `endTurn`이 여러 클래스에 흩어져 있고 상태가 없다. | 입력 잠금, 애니메이션 대기, 승패 판정을 넣을 자리가 없다. |
| C9 | **AI가 `factionClass` 안에 있다**: `vojnikBrainClass`는 빈 껍데기다. | AI를 확장할 수 없다. |
| C10 | `layerClass`에 거의 같은 재귀 함수가 4개 있다(activate/deactivate × vojnik/cover). | 수정할 때마다 4군데를 고쳐야 한다. |
| C11 | `die()`, `unloadAll()`의 `await` 체인과 `call_deferred("queue_free")` 순서에 따라 결과가 달라진다. | 해제 도중 null 참조가 생길 수 있다. |
| C13 | 같은 사실을 여러 곳에 저장한다: 유닛 목록 3곳, 유닛 위치 5곳, manager 참조 5곳 → `design/structureCleanup.md` §4 | 동기화 버그. `die()`의 다중 제거가 그 예 |
| C14 | `_ready`에서 다른 객체를 읽어서 초기화 순서에 의존한다. 이미 부모가 있는 vojnik을 `add_child`할 가능성도 있다(확인 필요) | 실행 순서가 바뀌면 null 참조 |
| C12 | 컷신 입력을 `_gui_input`(클릭)과 `_process`(`ui_accept`) 두 곳에서 처리한다. | 입력이 두 번 처리될 수 있다. |

## D. 정리 대상 🟡

- 이름이 헷갈린다: `battle/` · `battleClass/` · `battleScenes/`가 따로 있다.
- 오타: `stastics`, `cutSceneCharracterClass`, `iniialize()`, `setingInitialized`, `ap - 1`(AP 검사 위치).
- 테스트 씬이 본 코드와 섞여 있다: `222testBattle`, `testBattle`, `testBattle2`, `testCutScene1/2`, `old_fadeIn`, `field/testObject*`.
- 에셋 파일명이 길고 한글이며 코드 폴더 안에 있다(AI 생성 이미지와 mp3).
- `class_name` 대소문자 규칙이 섞여 있다(`battleClass` vs `GlobalConstantsResource`).
- `Global.gd:35` `root.get_child(-1)`로 현재 씬을 찾는다. Godot 4에서는 `get_tree().current_scene`을 쓰면 된다(주석에 적힌 "없다"는 말은 `root.current_scene` 이야기였음).
- `inputManager`가 InputMap과 `_unhandled_input`으로 충분한 기능을 다시 구현하고 있다.
- 브랜치가 `main`, `total-refine260828`, `re-refine261031` 세 개다. 정리를 여러 번 시도한 흔적이다.

## E. 인벤토리 중 발견 (2026-12-05, 수정 안 함 · 메모만)
| # | 내용 | 위치 |
|---|---|---|
| E1 | `testBattle`, `222testBattle`, `testBattle2`는 캠페인 1·2·3 스테이지가 **실제로 쓰는 씬**이다. D의 "테스트 씬이 섞여 있다"에서 이 셋은 제외(삭제·이동 금지, 이름만 정리) | `campaign.tscn` battlePath |
| E2 | `testBattle2`(3스테이지)는 `myCutScene`이 비어 있어 `battleClass._ready`에서 null 접근 에러가 날 것으로 보인다. 또 eventManager(승패 트리거)가 없어 전투가 끝나지 않는다 | `battleClass.gd:18`, `testBattle2.tscn` |
| E3 | `vojnik._ready`의 `get_parent().manager`는 항상 null(battleClass.manager가 씬에 지정되지 않음). 실제 값은 `battleManager.initialize`에서 들어온다 | `vojnikClass.gd:42` |
| E4 | 오토로드 `EventManager`와 전투 씬 안 `eventManager` 노드가 같은 스크립트. 오토로드 쪽은 트리거가 비어 있는 채로 매 프레임 돈다 | `project.godot` [autoload] |
| E5 | `campaign.startField`의 `await Global.loadScene(...)`은 코루틴이 아니라 기다리지 않는다(페이드와 전투 로드가 같은 프레임) | `campaign.gd:31` |
| E6 | `battleScenes/field/` 폴더 전체가 밖에서 참조되지 않는다(초기 2D 프로토타입) | `battleScenes/field/` |
| E7 | 공격 1회에 탄 수만큼(`rpm 300` → 5발) 피해 숫자가 같은 위치에 겹쳐 뜬다 | `vojnikHPClass.gd:61`, `weaponClass.gd` |

상세: `docs/context/analysis/` (functionInventory, referenceInventory, initFlow)

## 살릴 만한 것 ✅

- 복도 → 레이어 → 엄폐물(앞/뒤 슬롯) 공간 모델: 게임의 정체성이므로 개념은 그대로 둔다.
- 부위별 HP와 피해 전이 개념, 무기 rpm·사거리 개념.
- event/trigger 조합 구조(AND/OR): 구현은 손보되 설계는 유지한다.
- 설정 창이 JSON 정의를 읽어 만들어지는 방식(`settingOrganization.json`).
- 컷신 = 장면 배열 + 커맨드 구조.
