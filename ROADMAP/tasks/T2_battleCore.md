# T2. 전투 코어 (Phase 2)

> 2-1 ~ 2-3을 진행한 뒤 → `TM_mapSystem.md` → 다시 이 문서의 2-5 ~ 2-7

## 2-1. enum화 + 즉시 수정
- [ ] **T2-01** ⏱15 · `core/`에 enum 정의: `AttackResult`, `ActionResult`, `Direction`, `CoverSlot`
- [ ] **T2-02** ⏱20 · `weapon.attack` 반환값을 enum으로 → B2 해결
- [ ] **T2-03** ⏱20 · `vojnik.attack`, `takeDamage`, `move` 반환값을 enum으로
- [ ] **T2-04** ⏱20 · `battleManager.order_*` 반환값을 enum으로 + 호출처(actionMenu 등) 수정 → 완료: `"positive"`로 검색했을 때 0건
- [ ] **T2-05** ⏱15 · B3 `counterAttack`의 `shotTemp` 중복 제거
- [ ] **T2-06** ⏱15 · B6 `rounds`를 정수로(`floor`)
- [ ] **T2-07** ⏱15 · B7 첫 턴 진영에도 `gainTurn` 적용
- [ ] **T2-08** ⏱20 · B8 eventManager: 순회가 끝난 뒤 한 번에 제거, `_process` 안의 `await` 제거
- [ ] **T2-09** ⏱30 · B9 `distribution`을 Node에서 Resource로 바꾸고 기존 씬의 값 다시 지정

## 2-2. 데이터 Resource
- [ ] **T2-10** ⏱20 · `BodyPartTable`: 부위 목록, 가중치 α, 치명 부위, 부위 높이 `h_i`(LOS용)
- [ ] **T2-11** ⏱20 · `WeaponData` 정의 + 테스트 무기 `.tres` 2개
- [ ] **T2-12** ⏱20 · `CoverData` 정의(부위별 방호, 충돌체 크기) + `.tres`
- [ ] **T2-13** ⏱30 · `UnitData` 정의(스탯, 스프라이트 세트 idle/shot × front/back)
- [ ] **T2-14** ⏱30 · vojnik가 `UnitData`를 읽어 런타임 상태(현재 HP/AP)를 초기화. 정의 데이터는 수정하지 않는다
- [ ] **T2-15** ⏱20 · 테스트 맵 3개의 유닛을 `UnitData` 참조로 교체 → 부스용 `idleback` 등의 export 제거

## 2-3. 로직과 화면 분리
> T2-16, 19, 20, 21, 23은 `TC_structure.md` E로 옮겼다. TC에서 끝냈다면 체크만 한다.
- [ ] **T2-16** 🧭⏱15 · vojnik signal 목록 확정: `moved`, `attacked`, `damaged`, `apChanged`, `died`
- [ ] **T2-17** ⏱20 · `shotTemp`과 텍스처 변경 → view가 `attacked` signal을 구독해서 처리
- [ ] **T2-18** ⏱20 · 데미지 숫자 표시 → view가 `damaged`를 구독
- [ ] **T2-19** ⏱20 · 카메라 포커스 → 카메라가 `damaged`를 구독(vojnik → viewportAssembly 직접 호출 제거)
- [ ] **T2-20** ⏱20 · `hp.damagePart`의 `get_parent()` 호출 제거 → signal로 교체
- [ ] **T2-21** ⏱20 · `bakeVojniksControlAreas` 호출을 `moved` signal 구독으로 이동
- [ ] **T2-22** ⏱30 · `on_*` Callable 배열을 signal로 교체(vojnik, cover, hp)
- [ ] **T2-23** ⏱15 · `get_parent().manager` 제거 → 생성하는 쪽에서 `setup()`으로 주입
- [ ] **T2-24** 🧪⏱15 · model 폴더에서 `visual.`, `interface.`, `viewport` 검색 결과 0건 + 스모크 테스트

> ⬇ 여기서 `TM_mapSystem.md`로 이동 (2-4 공간 모델은 맵 트랙에 포함)

## 2-5. 턴 상태머신 + Command
- [ ] **T2-25** 🧭⏱20 · 상태 목록과 전이표 작성(`03_phase2_battleCore.md` §2-5) — 어떤 상태에서 어떤 입력을 받는지
- [ ] **T2-26** ⏱30 · `TurnStateMachine` 골격: BattleStart → TurnStart → PlayerInput/AiThinking → ActionResolve → TurnEnd
- [ ] **T2-27** ⏱20 · Command 공통 인터페이스: `apCost`, `canExecute`, `execute`
- [ ] **T2-28** ⏱30 · `MoveCommand` (그래프 경로와 이동 AP 사용, TM-12)
- [ ] **T2-29** ⏱30 · `AttackCommand` (LOS 사격 판정 사용, TM-20)
- [ ] **T2-30** ⏱20 · `ThrowCommand`, `EndTurnCommand`
- [ ] **T2-31** ⏱30 · actionMenu/UI가 Command를 만들어 상태머신에 넘기도록 교체
- [ ] **T2-32** ⏱20 · ActionResolve 중 입력 잠금 + 연출 완료 대기
- [ ] **T2-33** ⏱30 · 사망 처리 재설계: `alive=false` → 목록에서 제거 → 연출 → view가 스스로 해제
- [ ] **T2-34** ⏱20 · 승패 판정(사망 직후 + TurnEnd) → `battleEnded(result)` signal

## 2-6. AI
- [ ] **T2-35** ⏱20 · `factionClass.gainTurn`의 AI 코드를 `ai/AiBrain`으로 이동(`vojnikBrainClass` 재활용)
- [ ] **T2-36** ⏱20 · AI 출력을 Command 목록으로 → 완료: B5(`-1` 전달) 사라짐, 지금과 같은 행동

## 2-7. 공식
- [ ] **T2-37** 🧭⏱15 · 엄폐 감쇄 방식 결정(임계형 vs 비율형)
- [ ] **T2-38** ⏱20 · `BalanceData` Resource에 공식 상수 모음(`k_e`, `λ`, `p_min/max`, `secondsPerAp` …)
- [ ] **T2-39** ⏱30 · 명중 공식 적용 + B1 임시 구현 해제(`alwaysHit` 디버그 옵션으로 보존)
- [ ] **T2-40** ⏱30 · 피해 전이를 초과분만 전이하는 1단계 방식으로
- [ ] **T2-41** ⏱20 · 반격 확률 `p_c = p_hit · (1 − e^(−λΔt))` (노출 시간은 TM-22)
- [ ] **T2-42** ⏱20 · 폭발 감쇠 `A · max(0, 1 − d/r)`
- [ ] **T2-43** 🧪⏱15 · 스모크 테스트 + Phase 2 DoD 점검
