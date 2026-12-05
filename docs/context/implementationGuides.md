# 단계별 구현 안내 (사용자가 직접 하는 코드 작업)

> 작성 2026-12-06 (Claude). 코드 조각 없이 **어느 파일을 어떤 순서로, 어떻게 확인하나**만 적었다.
> 줄 번호는 2026-12-06 기준이다. 앞 작업에서 줄이 지워지면 밀리므로 함수 이름으로 찾는다.
> 공통 확인: 작업 하나가 끝날 때마다 F5로 실행 → 캠페인 1스테이지 진입 → 이동 1번 → 공격 1번 → 행동 종료. 출력창에 **새** 에러가 없으면 커밋.

---

## T0-07 · 설정을 `user://`에 저장 (설계: `ROADMAP/design/settingsStorage.md`)
**파일**: `Global.gd`, `settingWindow/settingWindow.gd`, `GraphicManager.gd`, `AudioManager.gd`, `settingOrganization.json`, `settingFile.json`

1. **로드·저장을 둘 곳**: Phase 1에서 `Settings` 오토로드로 나눌 예정이니, 지금은 `Global` 안에 "설정 읽기"와 "설정 쓰기" 함수 두 개만 만든다.
2. **읽기 순서**: 정의 JSON에서 키별 기본값 표를 만든다 → `ConfigFile`로 `user://settings.cfg`를 연다 → 성공하면 키마다 `get_value(섹션, 키, 기본값)`로 덮어쓴다 → 파일이 없으면 기본값으로 바로 한 번 저장한다.
3. **적용**: 읽은 값으로 `GraphicManager.setResolution`, `setFullscreen`, `AudioManager.setVolume`을 부른다.
4. **호출 시점**: `Global._ready`에서 **설정 창을 만들기 전에** 읽고 적용한다. 그래야 창이 처음 뜰 때 읽은 값을 보여 준다.
5. **설정 창 정리**: `loadSettingList`에서 기본값을 매니저에 적용하는 부분을 빼고, 현재 값을 **표시만** 하게 바꾼다. 해상도 목록을 채우는 `addResolution` 반복은 남긴다. `settingFile.json`을 여는 3줄(51~53)은 지운다.
6. **쓰기**: 사용자가 바를 조작하면 이미 `Mysignal` → 매니저 함수로 이어진다. 그 뒤에 "설정 쓰기"를 부른다(매니저 signal `on_setResolution` 등에 연결하면 한 곳에서 끝난다).
7. **마무리**: `Global.settingFilePath`와 `res://settingFile.json`을 지운다. `setingInitialized` 플래그가 아직 필요한지 본다.

**확인**: 해상도를 바꾸고 종료 → 다시 실행 → 유지되는지. 파일은 `%APPDATA%\Godot\app_userdata\Novaja_Igra\settings.cfg`(텍스트라 메모장으로 열 수 있다). 첫 실행을 시험하려면 이 파일을 지우고 실행한다.

**흔한 실수**
- 해상도를 **인덱스**로 저장 → 목록이 바뀌면 다른 해상도가 된다. `Vector2i` 그대로 저장한다.
- 표시만 하려고 체크박스의 `button_pressed`를 바꾸면 `toggled`가 나가서 적용·저장이 다시 일어난다(`checkSettingBar.setState`). 표시용은 signal 없이 바꾸는 `set_pressed_no_signal`을 쓴다. 드롭다운(`OptionButton.selected`)은 signal을 안 낸다.
- 읽는 도중에 매니저 setter가 저장을 불러, 반쯤 채운 값이 저장된다 → 읽는 동안은 저장하지 않게 막는다.
- `res://`에 쓰는 것은 에디터에서는 되지만 export 빌드에서는 실패한다. 쓰기는 `user://`에서만.

---

## TC-07 · TC-08 · 주석 처리된 코드 삭제
**목록**: `docs/context/analysis/commentedCode.md`
1. 목록의 파일을 위에서부터 열어 해당 줄을 지운다. **"남길 것" 4곳은 건너뛴다.**
2. `battleClass/`·`battleScenes/`(TC-07)를 먼저 하고 실행 확인 후 커밋, 나머지 폴더(TC-08)를 하고 커밋.
3. `battleScenes/field/`는 Q4에 따라 옮길 것이므로 건너뛴다.

**흔한 실수**: 설명 주석(`## 이유: …`)까지 지우기 — 코드처럼 생긴 줄만 지운다. 주석 처리된 `func` 블록은 블록 전체를 지운다.

## TC-09 · 빈 함수 삭제
**목록**: `analysis/functionInventory.md` §2 (`battleClass._process`, `battleManager._ready`, `battleManager._process`, `vojnikClass._process`, `battleInterface._ready`의 print).
**흔한 실수**: 사용자 클래스를 상속한 스크립트에서 빈 `_ready`를 지우면 부모 `_ready`가 대신 실행되기 시작한다(이번 목록은 전부 엔진 클래스를 상속해서 해당 없음).

## TC-10 · 안 쓰는 함수 삭제
**목록**: `functionInventory.md` §1. 단 아래는 지우지 않는다.
- `layerClass.initialize` → 지우지 말고 TM-08에서 고친다
- `eventManager.append/erase…` → Q5 결정 후
- `Utils.stringToVector2i` → Q6 보류

1. 지우기 전에 에디터 **Find in Files(Ctrl+Shift+F)** 로 함수 이름을 한 번 더 검색한다. `.tscn`까지 포함해서 찾아야 하므로 VS Code 검색이 더 확실하다.
2. 한 파일씩 지우고 실행한다.

**흔한 실수**: 에디터에서 연결한 signal(`.tscn`의 `[connection … method="…"]`)이 그 함수를 부르고 있으면, 실행할 때 "method not found" 에러가 난다.

## TC-11 · TEMP 표시와 `field/` 이동
1. `vojnikBrainClass.gd`, `skillTreeClass.gd`, `tempThrowGranata`, `tempDefeatBattle`, `event_tmpStg*`, `Global.stg1~3` 위에 `# TEMP(2026-12-xx): 용도` 한 줄씩 단다.
2. `field/` 이동(Q4 임시 결정): **Godot 에디터 FileSystem 독에서** `res://tests/` 폴더를 만들고 `battleScenes/field`를 끌어다 놓는다. 에디터가 `.uid`·`.import`와 참조를 같이 옮긴다.
3. 에디터를 한 번 닫았다 열고 실행 → 커밋(git이 이름 변경으로 기록하는지 `git status`로 확인).

**흔한 실수**: 탐색기나 `git mv`로 옮기면서 에디터가 열려 있음 → uid가 꼬인다(메모리 기록이 있는 문제). 옮기는 건 에디터에서만 한다.
**하지 말 것**: `testBattle`·`222testBattle`·`testBattle2`는 캠페인 스테이지다(진단 E1). 옮기지 않는다.

---

## TC-14 ~ TC-17 · 초기화 3단계 (Q2 결정 필요. 아래는 추천 ① 기준)
**흐름 문서**: `analysis/initFlow.md`

### TC-14 · `battleManager.initialize`를 생성/연결/시작으로 나누기
1. 지금 `initialize`의 줄을 순서 그대로 셋으로 나눈다.
   - 생성: inputManager 만들기
   - 연결: battle·interface·faction·vojnik에 참조 넣기, `battle.init()`, vojnik별 `iniialize`·`addVojnikInterface`
   - 시작: `setTurn(factions[0])`
2. `battle.gd.loadBattle`이 이 셋을 차례로 부르게 한다. 순서가 한 함수 안에서 한눈에 보여야 한다.
3. `add_child(vojniks[i])`를 지운다. 이미 부모가 있어서 실패하는 줄이다(TC-12에서 에러가 확인되면 확정).

**하지 말 것**: 첫 턴 `gainTurn` 누락(B7)을 여기서 같이 고치지 않는다. TC는 동작을 바꾸지 않는 트랙이라, 따로 `fix:` 커밋으로 한다.
**확인**: 전투 시작 화면이 전과 같고, 출력창에서 add_child 에러만 사라졌는지.

### TC-15 · `vojnik._ready`의 `get_parent().manager` 제거
1. 그 줄을 지운다. 값은 연결 단계에서 이미 들어온다(initFlow §2: 지금도 이 줄은 늘 null을 넣음).
2. `_ready`의 `setDirection`은 형제 트리(layer)를 읽으므로 연결 단계에서 부르는 vojnik 준비 함수로 옮긴다. 텍스처 설정(자기 자식)은 `_ready`에 남겨도 된다.

**확인**: 시작할 때 유닛이 향하는 방향과 앞뒤 그리기 순서가 전과 같은지(스크린샷 비교).

### TC-16 · `battleClass._ready`와 `init()` 정리
1. `init()`의 내용(interface에 manager 넣기, 카메라 setManager·initialize)을 manager의 연결 단계로 옮기고 `init()`을 없앤다.
2. `_ready`의 "컷신 보이기"를 시작 단계의 **턴 시작 전**으로 옮긴다.
3. 3스테이지(`testBattle2`)는 컷신이 비어 있어서 null 에러가 난다(진단 E2). 이 수정은 별도 `fix:` 커밋으로 한다.

### TC-17 · 카메라 `_ready` → `bind()`
1. `subViewportAssembly._ready`에서 자기 일(GraphicManager 연결, 뷰포트 크기)만 남긴다.
2. `currentLayer`를 읽는 3줄(`targetPosition`, `adjustDirection`, `adjustFront`)을 `bind(시작 레이어)`로 옮긴다. 연결 단계에서 부른다.

**확인**: 카메라의 처음 위치·방향이 같은지.

**네 작업 공통 실수**
- `setup`/`bind`를 `add_child` **전에** 부름 → `global_position`이 틀리고 `get_tree()`가 null이다. 항상 add_child 다음에 연결한다.
- 연결 단계 안에 `await`를 넣어 순서가 바뀜. 연결은 기다리지 않는 일만 한다.

---

## TC-18 ~ TC-21 · 단일 진실 원천 (Q2 추천 ① 기준: 목록 주인 = manager, 나중에 BattleState)
### TC-18 · 유닛 목록 하나로
- 지금 목록 3곳: `battleClass.vojniks`(씬 export, manager에 넘기는 용도), `manager.vojniks`, `faction.vojniks`(씬 export, `checkEmpty`·`regenAp`·`gainTurn`이 씀)
1. 주인은 `manager.vojniks`로 정한다.
2. 진영별 목록은 manager에 "이 진영의 유닛" 조회 함수를 두고 바꾼다. `faction.checkEmpty`를 부르는 트리거 2개(`trigger_enemyEliminated`, `trigger_friendlyEliminated`)도 그 조회를 쓰게 한다.
3. 스테이지 씬에서 목록을 손으로 채우지 않도록, 유닛을 **그룹**(예: `units`)에 넣고 manager가 그룹으로 모으는 방식을 추천한다. 그러면 유닛을 추가하고 배열에 넣는 걸 잊는 실수가 없어진다.

**흔한 실수**: 스크립트에서 export 변수를 지워도 `.tscn`에는 옛 값이 남는다 → 스테이지 씬 3개를 에디터로 열어 **다시 저장**한다.

### TC-19 · 유닛 위치를 `cover` 하나로
- `vojnik.layer`·`vojnik.corridor`를 쓰는 곳: `vojnikClass`(seekTarget, move, setDirection), `visualVojnikClass:23-24, 73-74`, `actionMenu:46-56`, `coverClass:63`, `factionClass:39`
1. vojnik에 "현재 레이어", "현재 회랑"을 **계산해서 돌려주는** 함수를 둔다(cover → layer → corridor).
2. 위 사용처를 하나씩 그 함수로 바꾼다. 마지막에 export 변수 두 개를 지우고 스테이지 씬을 다시 저장한다.

**참고**: 지금 `move()`는 `layer`만 바꾸고 `corridor`는 안 바꾼다. 다른 회랑으로 가면 틀린 값이 남는 구조라서, 계산 방식으로 바꾸면 정션 작업 전에 이 문제가 미리 사라진다.

### TC-20 · `layer.vojniks`를 슬롯 조회로
- 사용처: `layerClass`(재귀 2개, `Layer_someoneMoves`), `vojnikClass.seekTarget`, `battleInterface:62`. 유지하는 곳: `coverClass:38-39, 64, 79, 82`
1. layer에 "엄폐물 슬롯에 있는 유닛 목록"을 계산하는 함수를 둔다.
2. 사용처를 바꾼 뒤, coverClass에서 목록을 유지하던 줄을 지운다.
3. export를 지우고 씬을 다시 저장한다(layer 노드에 `vojniks` 참조가 남아 있음).

### TC-21 · `die()` 정리 + `died` signal
1. 18~20을 마치면 `die()`가 지워야 할 곳은 엄폐물 슬롯과 manager 목록 둘뿐이다.
2. `die()`는 "살아 있음 = 거짓"으로 바꾸고 `died`를 낸다. manager·UI는 그 signal을 받아 스스로 정리한다(UI 쪽은 TC-25와 겹친다).

**흔한 실수**: 목록을 돌면서 그 목록에서 지우기(B8과 같은 문제). 지울 것을 모아 두었다가 반복이 끝난 뒤 지운다.

---

## TC-23 ~ TC-27 · 위·옆 참조 제거 (Q3 결정 필요. 추천 ② 기준)
| 작업 | 바꿀 곳 | 바꾸는 방법 | 확인 |
|---|---|---|---|
| TC-23 | `vojnik.indicateDamage`(카메라 포커스), `vojnik.updatePosition`(UI bake) | `damaged`·`moved`를 내고, 카메라·UI는 연결 단계에서 구독 | 적이 맞으면 카메라가 잡아 주는지, 이동 후 클릭 영역이 맞는지 |
| TC-24 | `vojnikHPClass.damagePart:61-62`의 `get_parent()` 호출 | hp가 signal을 내고 vojnik이 `damaged`로 넘긴다. 흔들림·숫자는 visual이 구독 | 피격 시 흔들림·숫자 |
| TC-25 | `vojnik.MyInterface`, `updateMyInterFaceAP`, `freeMyInterface` | UI가 "유닛 → 버튼" 사전을 갖고 `apChanged`·`died`를 구독 | 카드의 AP 숫자, 죽으면 카드 사라짐 |
| TC-26 | manager 참조 5곳(vojnik, faction, interface, 카메라, actionMenu) · 사용 36곳 | **클래스 하나 = 커밋 하나**. 쓰임마다 "값이 필요" → 그 값만 주입, "행동을 시킴" → signal(나중에 Command) | 매 커밋 공통 확인 |
| TC-27 | 점 4개 이상 체인 34곳 | 에디터 검색에서 정규식 `\w+\.\w+\.\w+\.\w+`로 찾는다. 대표: `actual.manager.battle.viewportAssembly.camera` → 카메라를 직접 주입 | — |

**흔한 실수**: 같은 signal을 두 번 연결함 → 효과가 두 번 난다(피해 숫자 2개 등). 연결은 연결 단계 한 곳에서만 한다.

## TC-29 · 책임 한 줄
각 `.gd` 맨 위에 `## 책임: …` 한 줄. 한 줄로 안 써지면 진단 문서 C에 메모한다(쪼갤 후보).
