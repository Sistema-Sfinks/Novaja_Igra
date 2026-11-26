# project_state
- 프로젝트: Godot 4.7(Mobile 렌더러), 복도/레이어/엄폐 기반 턴제 전술 + 컷신 + 캠페인. 동아리 프로젝트, 1인 개발.
- 상태(2026-11-23): 재정비 시작 전. 계획은 `ROADMAP/README.md`, 문제 목록은 `ROADMAP/00_diagnosis.md`.
- 방침: 점진적 리팩터링, 데모(v0.1) → 확장. 모든 기능 유지.
- 사용자 규칙: 코드는 사용자가 직접 작성, 요청 전 코드 제공 금지. 구조·방향·공식만 제시.
- 상위 `GodotProjects/CLAUDE.md`의 주제(가솔린 기관)는 다른 곳에서 백업해 온 것이라 무관하다. 코드 작성 규칙만 유효하다.
- 진단 B1(항상 명중)은 의도된 임시 구현이다. 나머지는 임시 구현이거나 실제 문제다.
- 코드 위치: 현재 전부 `resources/scenes/`. 핵심은 `battleScenes/vojnikClass`, `battleManager`, `factionClass`, `layerClass`, `Global.gd`.
