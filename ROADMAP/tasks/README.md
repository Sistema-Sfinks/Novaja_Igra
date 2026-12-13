# 소규모 작업 목록 (15~30분 단위)

큰 갈래(`../README.md`)를 **한 번 앉아서 끝낼 수 있는 크기**로 쪼갠 목록이다.

## 읽는 법
`- [ ] **ID** ⏱분 · 할 일 → 완료: 끝났다고 판단하는 기준`
- 🧭 = 결정 작업(코드 없음). 결과를 해당 문서의 결정 로그에 적는다.
- 🧪 = 확인 작업(스모크 테스트 / export)
- 순서는 위에서 아래로 진행한다. 다른 순서로 해도 되는 경우는 `(병렬 가능)`으로 표시했다.

## 진행 순서
| 순서 | 파일 | 대응 Phase | 작업 수 |
|---|---|---|---|
| 1 | [T0_safetyNet.md](T0_safetyNet.md) | Phase 0 | 9 |
| 2 | [TC_structure.md](TC_structure.md) | **Phase 0.5 구조 정리 (최우선)** | 29 |
| 2' | [T1_skeleton.md](T1_skeleton.md) | Phase 1 | 23 |
| 3 | [T2_battleCore.md](T2_battleCore.md) 의 **2-1 ~ 2-3** (2-3 일부는 TC로 이동) | Phase 2 | 24 |
| 4 | [TM_mapSystem.md](TM_mapSystem.md) | Phase 2 (맵 트랙) | 32 |
| 5 | [T2_battleCore.md](T2_battleCore.md) 의 **2-5 ~ 2-7** | Phase 2 | 19 |
| 6 | [T3_demo.md](T3_demo.md) | Phase 3 | 22 |
| — | Phase 4 | 데모가 끝난 뒤 같은 방식으로 분해 | |

> TC를 T1(폴더 이동)보다 먼저 하는 이유: 안 쓰는 코드를 지우면 옮길 파일이 줄어들고, 참조를 정리하면 폴더를 옮겨도 깨지는 곳이 줄어든다.
> 맵 트랙을 전투 흐름(2-5)보다 먼저 하는 이유: MoveCommand와 AttackCommand가 레이어 그래프(경로)와 LOS(사격 가능 판정)를 사용하기 때문이다.

## 보조 문서 (2026-12-06)
- **다시 만들기 안내(생각 순서·시스템 순서·공부법·특색)**: `docs/context/rebuildGuide.md`
- 결정 고르기: `docs/context/decisionCards.md`
- 코드 작업 단계별 안내: `docs/context/implementationGuides.md`
- 직접 실행 확인: `docs/context/userRunChecklists.md` → 결과는 `docs/context/baseline.md`

## 세션 습관 (매번)
1. `docs/checkpoints/current.json`의 `next`를 확인한다.
2. 작업 하나를 진행한다 → 실행해서 확인 → 커밋
3. 체크박스를 표시하고 `next`를 갱신한다.
