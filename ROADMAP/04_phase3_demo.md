# Phase 3. 데모 완성 (규모 M) — 첫 마일스톤

목표: **시작부터 끝까지 한 바퀴 도는 빌드**를 만든다. 부스용 임시 코드를 정식 구조로 바꾼다.

## 3-1. 캠페인 데이터화
- [ ] `StageData` Resource: `id`, 표시 이름, `BattleMapData`, 전투 전 컷신, 전투 후 컷신, 해금 조건(선행 스테이지 id 목록)
- [ ] `CampaignData` Resource: `StageData` 배열(순서, 화면 배치)
- [ ] 캠페인 화면은 `CampaignData`를 읽어서 버튼을 **동적으로 생성**한다(`tmpbtn1~3` 제거).
- [ ] 해금 판정: `unlocked(s) = ∀ r ∈ s.requires : r ∈ clearedStages`

## 3-2. 진행도 저장 (`SaveManager`)
- [ ] 저장 위치: `user://save.json` (또는 `ConfigFile`)
- [ ] 저장 항목(데모 기준): `version`, `clearedStages`(id 배열), 마지막 플레이 스테이지
- [ ] `version` 필드를 반드시 둔다. 나중에 편성이나 스킬 데이터를 추가할 때 마이그레이션에 쓴다.
- [ ] 저장 시점: 스테이지 클리어 직후(EventBus `stageCleared` 구독)
- [ ] `Global.stg1~3`, `event_tmpStg1Clr/2/3`, `event_tempDefeatBattle`을 → `event_clearStage(stageId)` 하나와 `battleEnded(result)` signal로 대체한다.
- [ ] 메뉴에 "진행도 초기화"를 정식 기능으로 넣는다(`tempresetbutton` 대체).

## 3-3. 컷신 정리
- [ ] `cutSceneScene`, `cutSceneCommand`를 Node에서 **Resource**로 바꾼다. `CutsceneData`가 장면 배열을 갖는다.
- [ ] 화자는 `cutSceneCharacterClass`를 Resource(`CharacterData`: 이름, 초상화, 스탠딩 이미지)로 바꾼다.
- [ ] 입력 처리를 한 곳으로 모은다(C12): 진행 입력 → "타이핑 중이면 전체 표시, 아니면 다음 장면"
- [ ] 종료할 때 signal `finished`를 발생시킨다. 호출하는 쪽(StageFlow)이 다음 단계로 넘어간다.
- [ ] (선택) 대사가 많아지면 대사 텍스트를 CSV 또는 Godot 번역 파일로 분리한다. 이렇게 하면 나중에 다국어 지원도 된다.

## 3-4. 스테이지 흐름
```
캠페인 버튼 → [전투 전 컷신] → 전투 → 결과창 → [승리 시 전투 후 컷신 + 저장] → 캠페인 복귀(onResumed → 버튼 갱신)
```
- [ ] 이 흐름을 한 곳(`StageFlow`)에서 순서대로 관리한다. 지금은 `battleClass._ready`의 `myCutScene.visible = true`, `campaign.startField` 등에 흩어져 있다.
- [ ] 패배 시에는 재시도와 캠페인 복귀 중에서 고르게 한다.

## 3-5. event/trigger 정리
- [ ] B8 수정은 Phase 2에서 끝낸다. 여기서는 **폴링을 signal 구독으로 바꿀 수 있는지** 검토한다(예: `trigger_enemyEliminated`가 매 프레임 검사하는 대신 `died` signal을 구독).
- [ ] 클래스 이름 규칙 통일: `event_xxx` / `trigger_xxx` (`rules.md` 참고)

## 3-6. 마감 작업
- [ ] 결과창(`testEndWindow`)을 정식 UI로 바꾼다.
- [ ] 일시정지 메뉴: 재개, 설정, 캠페인으로 나가기
- [ ] 출력창 `print` 정리: 디버그 출력은 `isDebug` 플래그나 별도 logger 함수 하나를 거치게 한다.
- [ ] export 빌드 → 다른 PC(또는 다른 폴더)에서 실행 테스트

## 완료 조건 (DoD) = 데모 체크리스트
- [ ] 새 세이브로 시작 → 스테이지 1~3 순서대로 해금하며 클리어 가능
- [ ] 게임 종료 후 재실행하면 진행도와 설정 유지
- [ ] 각 스테이지 전후 컷신 재생, 건너뛰기 가능
- [ ] 패배 → 재시도 가능
- [ ] export 빌드에서 에러 없이 처음부터 끝까지 플레이
- [ ] `tmp`, `temp`, `부스용 임시`로 검색되는 코드 0건
- [ ] git 태그 `v0.1-demo`
