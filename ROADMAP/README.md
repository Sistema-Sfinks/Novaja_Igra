# Novaja_Igra 재정비 로드맵

> 작성일: 2026-11-23 · 기준 브랜치: `main` (기준선 태그 `v0-before-refactor` = `820c331`)
> 전제: **혼자 개발 / 점진적 정리 / 데모 완성 → 확장 / 전투·컷신·캠페인·편성/스킬/통계 모두 유지**

## 원칙 (모든 단계 공통)

1. **항상 실행 가능한 상태를 유지한다.** 한 번에 한 모듈만 손대고, 끝나면 스모크 테스트(`01_phase0_safetyNet.md` §3)를 돌린다.
2. **한 커밋 = 한 목적.** "폴더 이동"과 "로직 수정"을 같은 커밋에 섞지 않는다.
3. **파일 이동/이름 변경은 Godot 에디터 FileSystem 독에서 한다.** 그래야 uid와 씬 참조가 깨지지 않는다.
4. **의존 방향은 데이터 → 로직 → 화면/UI 한 방향.** 아래 계층이 위 계층을 직접 부르지 않고 signal로 알린다.
5. **새 기능은 Phase 3(데모)이 끝나기 전에 추가하지 않는다.** 떠오르는 아이디어는 `05_phase4_expansion.md` 맨 아래 "아이디어 보관함"에 적어 둔다.

## 큰 갈래

| Phase | 문서 | 목표 | 규모 |
|---|---|---|---|
| 진단 | [00_diagnosis.md](00_diagnosis.md) | 현재 문제 목록(근거 파일·줄 포함) | — |
| 0 | [01_phase0_safetyNet.md](01_phase0_safetyNet.md) | 브랜치 정리, 기준선 확보, 빌드를 막는 문제 제거 | S |
| 0.5 | [design/structureCleanup.md](design/structureCleanup.md) · [tasks/TC_structure.md](tasks/TC_structure.md) | **구조 정리(최우선)**: 안 쓰는 코드 삭제, 소유 트리, 참조 정리, 초기화 순서 | M |
| 1 | [02_phase1_skeleton.md](02_phase1_skeleton.md) | 폴더·이름 규칙 정리, `Global` 분해, 씬 전환 정리 | M |
| 2 | [03_phase2_battleCore.md](03_phase2_battleCore.md) | 전투를 데이터/로직/화면으로 분리, 턴 상태머신, 커맨드, AI 분리, 공식 정리 | **L** |
| 3 | [04_phase3_demo.md](04_phase3_demo.md) | 캠페인 데이터화, 세이브, 컷신 데이터화, 데모 빌드 | M |
| 4 | [05_phase4_expansion.md](05_phase4_expansion.md) | 편성, 스킬트리, 통계, AI 고도화 | L |
| 규칙 | [rules.md](rules.md) | 이름 규칙, 폴더 규칙, git 규칙, 체크리스트 | — |
| 설계 | [design/mapModel.md](design/mapModel.md) | 회랑·레이어 그래프, junction, 층, 3D LOS, 에디터 도구, 결정 로그 | — |
| 설계 | [design/corridorDirection.md](design/corridorDirection.md) | **회랑·정션 구현 방향 고찰**: 깨지는 곳, 배경 방식, 슬롯 기준, Link, 카메라 상태, 진행 순서 | — |
| **작업** | [tasks/README.md](tasks/README.md) | **실제 진행용: 15~30분 단위 작업 목록** | — |

```
Phase0 ──► Phase0.5 ──► Phase1 ──► Phase2 ──► Phase3(데모 빌드) ──► Phase4(확장)
 안전망     구조정리      골격        전투 코어     첫 마일스톤            반복 확장
```

## 진행 표시 방법

각 문서의 체크박스 `- [ ]`를 직접 `- [x]`로 바꾼다. 한 Phase의 **완료 조건(DoD)** 을 모두 체크해야 다음 Phase로 넘어간다.
