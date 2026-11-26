# T1. 프로젝트 골격 (Phase 1)

## 규칙
- [ ] **T1-01** 🧭⏱15 · `class_name` 대소문자 규칙, `vojnik`/`unit` 용어 결정 → `rules.md` §1에 기입
- [ ] **T1-02** ⏱15 · 오타 수정: `iniialize`, `setingInitialized` (호출처를 검색한 뒤 일괄 변경) → 완료: 실행 OK

## 폴더 이동 (전부 에디터 FileSystem 독에서, 작업 하나 = 커밋 하나)
- [ ] **T1-03** ⏱15 · 목표 폴더 골격 생성(`02_phase1_skeleton.md` §1-2)
- [ ] **T1-04** ⏱20 · 테스트 씬(`222testBattle`, `testCutScene*`, `old_fadeIn`, `field/testObject*`) → `tests/`, export 제외 필터 설정
- [ ] **T1-05** ⏱30 · 오디오 → `assets/audio/` + 영문 파일명으로 변경
- [ ] **T1-06** ⏱30 · 이미지(webp/png) → `assets/art/` + 영문 파일명으로 변경
- [ ] **T1-07** ⏱20 · `effects/`, `startScreen`, `mainMenu` → `effects/`, `menus/`
- [ ] **T1-08** ⏱20 · `settingWindow` → `menus/setting/`
- [ ] **T1-09** ⏱20 · `cutScene` → `cutscene/` (`cutSceneCharracterClass` 폴더 이름 오타 수정 포함)
- [ ] **T1-10** ⏱20 · `eventClass`, `triggerClass`, `eventManager` → `events/`
- [ ] **T1-11** ⏱15 · `campaign`, `deckOrganizationScreen`, `stastics`(→`statistics`), `playerInfoBar` 이동
- [ ] **T1-12** ⏱30 · `battle/`, `battleClass/`, `battleScenes/` → `battle/` 아래 model/view/ui/maps/flow로 **이동만** 한다(로직은 건드리지 않음)
- [ ] **T1-13** 🧪⏱15 · `resources/scenes/`가 비었는지 확인. 에디터를 재시작하고 모든 씬을 한 번씩 열어서 깨진 참조가 없는지 확인

## 오토로드 분해
- [ ] **T1-14** 🧭⏱20 · SceneRouter 설계 메모: 함수 목록(goTo/push/pop), 전환 순서, 입력 잠금 → `02_phase1_skeleton.md`에 추가
- [ ] **T1-15** ⏱30 · `SceneRouter` 생성, Global의 sceneStack과 fade 기능 이전
- [ ] **T1-16** ⏱20 · 현재 씬 판별을 `get_tree().current_scene`으로 교체, 전환 중 입력 잠금
- [ ] **T1-17** ⏱20 · 복귀 알림 훅(`onResumed`) 도입, `campaign.chkProgress`를 `_enter_tree`에서 이 훅으로 이전
- [ ] **T1-18** ⏱30 · `Settings` 생성: `GraphicManager` + `AudioManager` + 설정 파일 입출력 통합
- [ ] **T1-19** ⏱15 · settingWindow가 `Settings`를 호출하도록 연결 교체
- [ ] **T1-20** ⏱15 · `SaveManager`, `EventBus` 빈 오토로드 생성(EventBus에는 signal 목록만)
- [ ] **T1-21** ⏱15 · Global에 남은 것 정리: `stg1~3`에 `# TEMP` 표시, GCR/GFCR 접근 방식 결정
- [ ] **T1-22** 🧭⏱20 · `inputManager` 사용처 목록 작성 → 유지(전투 단축키 전용)할지 InputMap으로 대체할지 결정
- [ ] **T1-23** 🧪⏱20 · 스모크 테스트 + export
