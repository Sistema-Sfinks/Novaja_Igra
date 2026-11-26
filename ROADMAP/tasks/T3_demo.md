# T3. 데모 완성 (Phase 3)

## 캠페인
- [ ] **T3-01** ⏱20 · `StageData` 필드 확정 + `.tres` 3개(지금의 stage 1~3)
- [ ] **T3-02** ⏱15 · `CampaignData`에 스테이지 등록(순서, 해금 조건)
- [ ] **T3-03** ⏱30 · 캠페인 버튼을 데이터 기반으로 동적 생성(`tmpbtn1~3` 제거)
- [ ] **T3-04** ⏱15 · 해금 판정 `∀r ∈ requires : r ∈ cleared`

## 세이브
- [ ] **T3-05** 🧭⏱20 · 세이브 스키마 문서화(`version`, `clearedStages`, 마지막 스테이지)
- [ ] **T3-06** ⏱30 · `SaveManager` save/load (`user://`)
- [ ] **T3-07** ⏱20 · `stageCleared` → 저장. `Global.stg1~3`과 `event_tmpStg*`, `event_tempDefeatBattle` 제거
- [ ] **T3-08** ⏱15 · 진행도 초기화 메뉴(`tempresetbutton` 대체)

## 컷신
- [ ] **T3-09** ⏱20 · `CharacterData` Resource(이름, 초상화, 스탠딩)
- [ ] **T3-10** ⏱30 · `CutsceneData` + 장면/커맨드를 Resource로 변환
- [ ] **T3-11** ⏱30 · 기존 테스트 컷신 2개를 데이터로 이전
- [ ] **T3-12** ⏱15 · 입력을 한 경로로 통합(C12)
- [ ] **T3-13** ⏱15 · 컷신 종료 시 `finished` signal

## 스테이지 흐름
- [ ] **T3-14** ⏱30 · `StageFlow`: 전 컷신 → 전투 → 결과 → 후 컷신 + 저장 → 복귀
- [ ] **T3-15** ⏱20 · 패배 시 재시도/복귀 선택
- [ ] **T3-16** ⏱20 · 시범 전환: `trigger_enemyEliminated`를 폴링 대신 signal 구독으로

## 마감
- [ ] **T3-17** ⏱30 · 결과창 정식 UI(`testEndWindow` 대체)
- [ ] **T3-18** ⏱20 · 일시정지 메뉴(재개 / 설정 / 나가기)
- [ ] **T3-19** ⏱20 · logger 함수를 만들고 `print`를 교체
- [ ] **T3-20** ⏱15 · `tmp`, `temp`, `임시`로 검색되는 코드 0건 (남길 것은 `# TEMP(날짜)` 표기)
- [ ] **T3-21** 🧪⏱30 · export 빌드로 처음부터 끝까지 플레이(`04_phase3_demo.md` DoD)
- [ ] **T3-22** ⏱10 · 태그 `v0.1-demo`
