# 프로젝트 규칙

## 1. 이름 규칙
| 대상 | 규칙 | 예 |
|---|---|---|
| 변수, 함수 | camelCase | `maxAp`, `useAp()` |
| `class_name` | 하나로 통일한다. 추천: PascalCase(Godot 내장 타입과 같은 형태라 변수와 구분됨). camelCase를 유지해도 되지만 섞어 쓰지 않는다. | `Unit`, `WeaponData` |
| signal | 과거형 동사 | `moved`, `died`, `turnStarted` |
| enum | 타입은 class_name 규칙, 값은 UPPER_SNAKE | `AttackResult.KILL` |
| 상수 | UPPER_SNAKE | `MAX_LAYERS` |
| 파일·폴더 | 스크립트·씬은 class_name과 같은 이름, 에셋은 영문 소문자_언더스코어 | `bg_stage1.webp` |
| Resource 데이터 | `~Data` 접미사 | `UnitData`, `StageData` |
| 인자 접두사 `R` | 쓰지 않는다. 이름이 겹치면 `new~` 또는 의미 있는 이름을 쓴다. | `Rvojnik` → `unit` |
| 결과 반환 | 문자열 금지, enum 사용 | |

> 용어 통일: 코드에서는 `vojnik`/`unit` 중 하나만 쓴다. 이름을 바꾸려면 Phase 2 시작 전에 정한다.

## 2. 구조 규칙
- 의존 방향: `data → model → flow → view/ui`. 역방향 호출은 금지하고 signal을 쓴다.
- `get_parent()`로 기능을 호출하지 않는다. 참조는 생성자/`setup()`으로 주입한다.
- 오토로드는 전역 서비스(SceneRouter, Settings, SaveManager, EventBus)에만 쓴다. 게임 상태를 넣는 곳이 아니다.
- 수치는 데이터(`.tres`)나 밸런스 Resource에 둔다. 코드에 하드코딩하지 않는다.
- `print`는 logger 함수 하나를 거친다.
- 임시 코드에는 `# TEMP(날짜): 이유`를 붙여서 검색할 수 있게 한다.

## 3. git 규칙
- 브랜치: `main`(항상 실행 가능) + `refactor/<phase>-<주제>` 또는 `feat/<주제>`
- 커밋 접두사: `fix:` `refactor:` `chore:`(이동/이름) `feat:` `docs:`
- 한 커밋 = 한 목적. 파일 이동 커밋과 로직 수정 커밋을 분리한다.
- 마일스톤 태그: `v0-before-refactor`, `v0.1-demo`, `v0.2-roster` …

## 4. 스모크 테스트 (각 단계가 끝날 때마다)
- [ ] 시작 → 메인 → 캠페인
- [ ] 컷신 재생/넘기기
- [ ] 전투: 이동 → 공격 → 턴 종료 → 적 턴
- [ ] 승패 → 캠페인 복귀 → 해금 반영
- [ ] 설정 변경 → 재실행 후 유지
- [ ] 출력창 새 에러 0

## 5. 설정 저장 (T0-06, 임시 결정 2026-12-05 · 사용자 확인 전)
- 설정 창 정의와 기본값: `res://resources/scenes/settingWindow/settingOrganization.json` (그대로)
- 사용자 값: `ConfigFile` → `user://settings.cfg`
- 상세와 T0-07 가이드: `design/settingsStorage.md`

| 섹션 | 키 | 타입 | 기본값 |
|---|---|---|---|
| display | resolution | Vector2i | (1152, 648) |
| display | fullscreen | bool | false |
| audio | volume | float | 미정(0~1 선형으로 바꾸는 것을 추천) |
