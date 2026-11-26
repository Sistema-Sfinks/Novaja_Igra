# Phase 2. 전투 코어 재구성 (규모 L, 가장 중요)

목표: 전투를 **데이터 / 로직(model) / 흐름(flow) / 화면(view·ui)** 으로 나눈다. 이후 편성, 스킬, 통계, AI가 이 구조 위에 올라간다.

## 목표 구조

```
 data (.tres)            model (로직)                 view / ui
 ─────────────           ───────────────              ─────────────
 UnitData       ──►      Unit (vojnik)    ──signal──► VojnikView, HealthInspector
 WeaponData     ──►      Weapon                       DamageIndicator
 CoverData      ──►      Cover / Layer / Corridor ──► CoverView
 BattleMapData  ──►      BattleState                  BattleCamera
                              ▲
                 flow        │ 실행
                 ─────────   │
                 TurnStateMachine ◄── Command ◄── PlayerInput(UI) / AiBrain
```
- **규칙 1**: model은 view와 ui를 모른다. 바뀐 내용은 signal로만 알린다.
- **규칙 2**: 플레이어 입력과 AI 모두 **같은 Command**를 만들어 같은 경로로 실행한다(진단 B5 같은 문제를 구조로 막음).
- **규칙 3**: 자식은 `get_parent()`로 부모를 찾지 않는다. 생성하는 쪽이 `setup(...)`으로 필요한 참조를 넣어 준다.

## 단계 (순서대로 진행, 각 단계가 끝날 때마다 스모크 테스트)

### 2-1. 결과값 enum화 + 즉시 버그 수정 (S)
- [ ] `core/`에 enum을 모은다. 예:
  - `AttackResult { MISS, BLOCKED, HIT, KILL }`
  - `ActionResult { OK, NO_AP, OCCUPIED, OUT_OF_RANGE, INVALID }`
- [ ] 문자열 반환을 전부 enum으로 바꾼다(B2 자동 해결).
- [ ] B3(shotTemp 중복), B4(인덱스 범위), B6(rounds 정수화), B7(첫 턴), B8(순회 중 삭제: 지울 목록을 따로 모은 뒤 순회가 끝나고 지운다), B9(`distribution` → Resource)

### 2-2. 데이터를 Resource로 분리 (M)
| Resource | 필드 (예시) |
|---|---|
| `UnitData` | 이름, 초상화/스프라이트 세트(idle/shot × front/back), maxAp, apRegen, 기본 experience/morale, 부위별 maxHp, 피해 전이표, 기본 무기 |
| `WeaponData` | 이름, maxRange, rpm, damage, apPerRound, 정확도 계수 |
| `CoverData` | 이름, 부위별 방호값, 외형 |
| `BodyPartTable` | 부위 목록, 부위별 기본 피격 가중치, 치명 부위 |
| `BattleMapData` | 맵 씬, 진영 목록, 적대 관계, 배치(유닛 → 엄폐물/슬롯) |

- [ ] 씬의 `@export`에 들어 있던 수치를 `.tres`로 옮긴다. 씬은 "어느 데이터를 쓸지"만 가진다.
- [ ] 런타임 상태(현재 HP, 현재 AP)와 정의 데이터(maxHp)를 분리한다. Resource를 직접 수정해야 한다면 반드시 `duplicate()`한 사본을 수정한다.

### 2-3. 로직과 화면 분리 (M)
- [ ] `vojnik`에서 표현 관련 코드(`visual.*`, `indicateDamage`의 카메라 호출, `shotTemp`)를 빼낸다. 그 자리에서 signal을 발생시킨다.
  - 예: `moved(from, to)`, `attacked(target, result)`, `damaged(part, amount)`, `apChanged(value)`, `died()`
- [ ] `VojnikView`가 자기 유닛의 signal을 구독해서 텍스처, 흔들림, 데미지 숫자를 처리한다.
- [ ] `BattleCamera`(지금의 subViewportAssembly)는 "적이 피격됨" signal을 구독해서 포커스를 잡는다.
- [ ] UI의 `bakeVojniksControlAreas`는 `moved` signal을 받았을 때 실행한다.
- [ ] `Callable` 배열(`on_move` 등)을 signal로 바꾼다(C4). 단, **값을 수정해야 하는 훅**(스킬로 데미지 증가 등)은 Phase 4의 modifier로 따로 설계한다.

### 2-4. 공간 모델 정리 → 맵 트랙으로 확장 (`design/mapModel.md`, `tasks/TM_mapSystem.md`)
> 회랑 조합, junction, 층, 3D LOS가 포함되어 규모가 L로 커졌다. 아래 항목은 TM-07~10에 해당한다.
- [ ] `layerClass`의 재귀 함수 4개를 **"범위 안 레이어 목록을 반환하는 함수" 하나**로 합친다. 호출하는 쪽이 목록을 받아 activate/deactivate를 적용한다(C10).
  - 범위 판정: 시작 레이어 `s`부터 방향 `d`로 이동하며 누적 거리 `D_k = Σ_{i=s}^{k-1} |pos_{i+1} − pos_i|`를 구하고, `D_k ≤ range`인 레이어 `k`를 모두 포함한다.
- [ ] 인접 레이어 접근은 범위를 검사하는 헬퍼(`getLayer(index) → null 허용`)로만 한다(B4).
- [ ] `direction`은 bool 대신 enum(`TOWARD_PLAYER`, `TOWARD_ENEMY`) 또는 `±1` int 하나로 통일한다.
- [ ] 엄폐물 슬롯(front/back)도 enum으로 표현한다.

### 2-5. 턴 상태머신 + Command (M)
상태:
```
BattleStart → TurnStart(faction) → [PlayerInput | AiThinking] → ActionResolve → (반복 or) TurnEnd → 승패 체크 → TurnStart(next) … → BattleEnd(result)
```
- [ ] `TurnStart`: AP 회복, 상태이상 틱, signal `turnStarted(faction)`
- [ ] `PlayerInput`: UI 활성화. `ActionResolve` 중에는 입력을 잠근다.
- [ ] `ActionResolve`: Command 실행 → 결과 signal 발생 → 연출이 끝날 때까지 대기(애니메이션 대기는 여기에서만)
- [ ] 승패 판정: 진영 전멸 체크를 `TurnEnd`와 사망 직후 두 곳에서 한다. 판정 조건은 `BattleMapData`의 승리 조건으로 확장할 수 있게 둔다.
- [ ] Command 공통 인터페이스: `apCost()`, `canExecute(state) → ActionResult`, `execute(state) → 결과`
  - `MoveCommand(unit, cover, slot)`, `AttackCommand(unit, target, apSpent)`, `ThrowCommand(unit, layer)`, `EndTurnCommand`
- [ ] 사망 처리: 즉시 `queue_free`하지 않는다. `alive = false` + signal → 각 목록에서 제거 → 연출 → view가 스스로 해제(C11)

### 2-6. AI 분리 (S)
- [ ] `factionClass.gainTurn`의 AI 코드를 `ai/` 아래 `AiBrain`으로 옮긴다. `vojnikBrainClass`를 재활용한다.
- [ ] 출력은 **Command 목록**이다. 실행은 상태머신이 한다.
- [ ] 1차 목표: 지금 동작과 같게 만든다(사거리 안에 적이 있으면 공격, 없으면 전진).

### 2-7. 전투 공식 정리
기호: `e` = experience, `m` = morale(0~100), `d` = 거리, `R` = 무기 maxRange, `t` = 행동에 쓴 시간

| 항목 | 현재 | 정리안 |
|---|---|---|
| 명중 확률 | `p = (e/100)(m/100)` (B1 때문에 실제로는 무시됨) | `p = clamp(a_w · f_e · f_m · f_r · (1 − c), p_min, p_max)` <br> `f_e = 1 + k_e·e`, `f_m = 0.5 + 0.5·m/100`, `f_r = 1 − (d/R)²`, `c` = 엄폐 회피 보정 |
| 부위 선택 | 가중치 `w_i = 1 + α_i·p` (머리 0.3, 몸통 0.5, …) | 그대로 둔다. `P_i = w_i / Σw_j`로 정규화된다는 점만 문서화하고, `α_i`는 `BodyPartTable`로 옮긴다. |
| 발사 수 | `rounds = t/60 · rpm` (float, t=1 고정) | `rounds = floor(t · rpm / 60)`, `t = apSpent · secondsPerAp`, 탄마다 명중 판정 |
| 엄폐 감쇄 | `amt' = amt − protection[part]` (뺄셈) | 둘 중 하나로 정한다. **임계형**: `amt' = max(0, amt − armor)` (지금 방식) / **비율형**: `amt' = amt · (1 − protection)`. 섞어 쓰지 않는다. |
| 피해 전이 | 부위 HP가 0 미만이 되면 `amt` 전체에 비율을 곱해 모든 부위로 재귀 전이 | **초과분만** 전이: `over = max(0, −hp_p)`, `Δhp_j = over · r_{p→j}`. 재귀 대신 1단계 반복, `Σ_j r_{p→j} ≤ 1` 보장 |
| 사망 | 머리 또는 몸통 ≤ 0 | 그대로. 치명 부위 목록을 데이터로 분리 |
| 이동 시간 | `Δt = |pos_a − pos_b| / (v · (1 + 0.5e))` | 그대로 |
| 반격 확률 | `p_c = (e/100)(m/100)` (노출 시간과 무관) | `p_c = p_hit · (1 − e^(−λ·Δt))` — 오래 노출될수록 반격받을 확률이 커진다 |
| 폭발 | 레이어 내 한쪽 면의 모든 부위에 0.7 | `amt(d) = A · max(0, 1 − d/r_blast)`, 부위마다 따로 적용하고 엄폐 감쇄도 적용 |

- [ ] 명중 공식 확정 후 B1 임시 구현(항상 명중)을 해제한다. 디버그 옵션(`alwaysHit`)으로 남겨 두는 것도 가능하다.
- [ ] 공식의 상수(`k_e`, `λ`, `p_min/max` 등)는 하드코딩하지 않고 `core/`의 밸런스 Resource 하나에 모은다.

## 완료 조건 (DoD)
- [ ] model 폴더의 스크립트가 view, ui, 카메라를 참조하지 않음 (`grep visual\.|interface\.|viewport` 결과 0건)
- [ ] 플레이어와 AI가 같은 Command 경로를 사용
- [ ] 결과 문자열 0건, B1~B9 해결
- [ ] 기존 테스트 전투 3개가 새 구조에서 동작
- [ ] 스모크 테스트 통과
