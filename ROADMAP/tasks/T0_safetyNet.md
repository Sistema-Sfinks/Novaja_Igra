# T0. 안전망 (Phase 0)

- [x] **T0-01** ⏱20 · 브랜치 3개(`main`, `total-refine260828`, `re-refine261031`)를 각각 실행해서 동작을 비교한다 → 완료: 기준 브랜치 결정 → 결정(2026-11-27): 히스토리가 일직선이라 820c331 계열(main) 채택, 실행 확인은 T0-09로 넘김
- [x] **T0-02** ⏱15 · 기준 커밋에 태그 `v0-before-refactor`, 나머지 브랜치에 `archive/*` 태그 → 완료: `git tag`에 표시됨
- [ ] **T0-03** ⏱15 · 필요 없는 브랜치를 로컬/원격에서 삭제하고 main을 기준 브랜치에 맞춘다 → 완료: 브랜치 1~2개 → 로컬 완료(2026-11-27), 원격 main 갱신·원격 브랜치 삭제는 push 보류
- [x] **T0-04** ⏱15 · `.gitignore` 점검(`.godot/`, export 출력 폴더) → 완료: `git status`에 불필요한 파일이 없음 → export 출력은 `/build/`로 통일
- [x] **T0-05** ⏱20 · `global.gd` → `Global.gd` 대소문자를 git에 반영한다(2단계 `git mv`, `.uid` 포함) → 완료: `git ls-files`에 `Global.gd`
- [ ] **T0-06** 🧭⏱15 · 설정 저장 형식 결정(JSON 유지 vs ConfigFile), 키 목록과 기본값을 `rules.md`에 적는다 → **임시 결정**(2026-12-05, 사용자 확인 전): 정의는 JSON 유지, 사용자 값은 ConfigFile(`user://`). `rules.md` §5, `../design/settingsStorage.md`
- [ ] **T0-07** ⏱30 · 설정 기본값은 `res://`, 사용자 값은 `user://`로 분리한다. 로드 순서: user → 없으면 기본값 복사 → 완료: 변경한 설정이 재시작 후에도 유지됨
- [ ] **T0-08** 🧪⏱20 · Windows export 빌드 → exe 실행 → 완료: 메인 메뉴까지 진입
- [ ] **T0-09** 🧪⏱30 · 스모크 테스트(`rules.md` §4)를 1회 실행하고 원래부터 안 되는 항목을 `docs/context/baseline.md`에 기록
