# Phase 1. 프로젝트 골격 (규모 M)

목표: **어디에 무엇이 있는지 바로 보이게** 만든다. 게임 로직은 최소한만 건드린다.

## 1-1. 이름 규칙 확정 → `rules.md` §1
- [ ] 규칙을 정한 뒤 **새로 만들거나 수정하는 파일부터** 적용한다. 전체 일괄 변경은 1-3 폴더 이동 때 같이 한다.
- [ ] 오타 수정: `stastics` → `statistics`, `cutSceneCharracterClass` → `cutSceneCharacterClass`, `iniialize` → `initialize`, `setingInitialized` → `settingInitialized`

## 1-2. 목표 폴더 구조
```
res://
├─ autoload/          전역 서비스만 둔다 (1-4 참고)
├─ core/              공용 enum, 상수 Resource, 유틸
├─ data/              .tres 데이터 (Phase 2·3에서 채움)
│  ├─ units/  weapons/  covers/  stages/  cutscenes/
├─ battle/
│  ├─ model/          순수 로직: unit, hp, weapon, corridor, layer, cover, faction
│  ├─ flow/           턴 상태머신, 커맨드
│  ├─ ai/
│  ├─ view/           3D 표현: visualVojnik, visualCover, damageIndicator, 카메라
│  ├─ ui/             battleInterface, actionMenu, healthInspector
│  └─ maps/           전투 맵 .tscn (지금의 testBattle 계열)
├─ cutscene/
├─ campaign/
├─ events/            event + trigger (+ eventManager)
├─ menus/             start, main, setting
├─ effects/           fade 등
├─ assets/            art/ audio/ fonts/  (파일명 영문 소문자_언더스코어)
└─ tests/             실험용 씬. 데모 빌드에서는 제외
```
- 지금 `battle/`, `battleClass/`, `battleScenes/`로 나뉜 것은 `battle/` 하나로 합친다.
  - `battle.gd`(전투 컨테이너 씬) → `battle/battleRoot`
  - `battleClass`(맵 하나의 데이터+노드) → `battle/maps/`의 맵 씬 루트
  - `battleManager` → `battle/flow/battleController`

## 1-3. 이동 작업 (에디터 FileSystem 독에서)
- [ ] 한 번에 폴더 하나씩 옮긴다 → 실행 확인 → 커밋 (`chore: move cutscene/`)
- [ ] 에셋 파일명 정리: 한글이나 긴 이름은 `bg_stage1_corridor.webp`처럼 바꾼다.
- [ ] 테스트 씬과 `old_*`는 `tests/`로 옮기거나 삭제한다. 삭제는 태그를 붙인 뒤에 한다.
- [ ] export 프리셋에서 `tests/*`를 제외 필터에 넣는다.

## 1-4. `Global` 분해
지금의 `Global`, `GraphicManager`, `AudioManager`, `Utils`, `EventManager`를 **역할별 오토로드**로 다시 나눈다.

| 새 오토로드 | 책임 | 지금 어디서 가져오나 |
|---|---|---|
| `SceneRouter` | 씬 전환(go/push/pop), 페이드, 전환 중 입력 잠금 | `Global`의 sceneStack, fade |
| `Settings` | 설정 로드/저장/적용(해상도, 전체화면, 볼륨) | `Global` 설정 경로 + `GraphicManager` + `AudioManager` |
| `SaveManager` | 진행도 저장/로드 (Phase 3에서 채움) | `Global.stg1~3` |
| `EventBus` | 전역 signal 모음 (예: stageCleared, battleEnded) | 새로 만듦 |
| `Rng` (선택) | 시드 관리용 RandomNumberGenerator. 재현 가능한 전투를 위해 시드를 기록 | `Global.Random` |

- 상수 Resource(`GCR`, `GFCR`)는 오토로드 대신 `core/`의 `const` preload나 `class_name` 정적 접근으로 바꾸는 것도 검토한다.
- 설정 창 인스턴스는 `SceneRouter`(또는 UI 레이어)가 가진다.
- `Utils.stringToVector2i`는 `"1152x648".split("x")`로 대체할 수 있다(설정 JSON에 배열로 저장하면 아예 필요 없음).

### SceneRouter 설계 메모
- 현재 씬: `get_tree().current_scene`
- `goTo(scene)`: 스택을 비우고 교체한다.
- `push(scene)`: 현재 씬을 트리에서 떼어 스택에 보관하고 새 씬을 연다(캠페인 → 전투).
- `pop()`: 보관한 씬을 복귀시킨다(전투 → 캠페인).
- 전환 순서: 입력 잠금 → fadeOut 완료 대기 → 교체 → fadeIn → 잠금 해제
- 복귀한 씬에 알리는 방법: `_enter_tree` 대신 `onResumed()` 같은 명시적 함수나 signal을 쓴다(`campaign.chkProgress`가 `_enter_tree`에 의존하는 문제 해결).

## 1-5. 입력 정리
- [ ] `inputManager`의 기능을 InputMap 액션 + 각 노드의 `_unhandled_input`으로 대체할 수 있는지 검토한다.
- [ ] 남긴다면 "전투 중 단축키 라우팅"으로만 범위를 좁힌다.

## 완료 조건 (DoD)
- [ ] 위 폴더 구조로 이동 완료, `resources/scenes/` 비움
- [ ] 오토로드가 역할별로 분리됨, `Global` 제거 또는 빈 껍데기만 남음
- [ ] 스모크 테스트 통과, export 실행 확인
