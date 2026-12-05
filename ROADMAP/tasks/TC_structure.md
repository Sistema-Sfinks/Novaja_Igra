# TC. 구조 정리 트랙 (최우선 · T0 바로 다음)

> 원칙: `../design/structureCleanup.md`
> 이 트랙의 목표는 **동작은 그대로 두고 구조만 바꾸는 것**이다. 기능 수정이나 버그 수정은 하지 않는다(발견하면 진단 문서에 메모만 한다).

## A. 인벤토리 (현황 파악, 코드 수정 없음)
- [x] **TC-01** ⏱30 · 함수 목록 작성: 파일별로 함수 이름과 호출처 수(§1의 경로를 전부 검색) → `docs/context/analysis/functionInventory.md`
- [ ] **TC-02** ⏱30 · TC-01을 이어서 마무리하고, 각 함수를 삭제/보류/통합/유지로 표시 → 분류 **초안** 작성됨(2026-12-05), 보류 항목 사용자 확인 필요
- [x] **TC-03** ⏱30 · 참조 변수 목록 작성: 클래스별 `@export`와 멤버 참조를 ⬇/⬆/↔(§3)로 분류 → `analysis/referenceInventory.md`
- [x] **TC-04** ⏱20 · 중복 저장된 사실 목록 확인(§4 표에 빠진 것 추가) → `analysis/referenceInventory.md` §3
- [x] **TC-05** ⏱20 · 초기화 흐름 기록: 캠페인 버튼 클릭부터 첫 턴까지 호출 순서(`_ready` 포함)를 화살표로 → `analysis/initFlow.md`
- [ ] **TC-06** 🧭⏱15 · 소유 트리(§2)를 지금 노드 이름에 맞춰 확정

## B. 삭제 (작은 커밋 여러 개)
- [ ] **TC-07** ⏱15 · 주석 처리된 코드 블록 삭제(battle 폴더) → 위치 목록·남길 것: `docs/context/analysis/commentedCode.md`
- [ ] **TC-08** ⏱15 · 주석 처리된 코드 블록 삭제(나머지 폴더) → 같은 목록
- [ ] **TC-09** ⏱15 · 빈 `_process`/`_ready`/`pass` 함수 삭제
- [ ] **TC-10** ⏱20 · TC-02에서 "삭제"로 표시한 함수 제거 → 🧪 실행 확인
- [ ] **TC-11** ⏱15 · 빈 껍데기 클래스에 `# TEMP` 표시. 쓰이지 않는 `.tscn`/`.gd`는 삭제하거나 `tests/`로 이동 ⚠ `testBattle`·`222testBattle`·`testBattle2`는 캠페인 스테이지라 제외(진단 E1). `battleScenes/field/`는 **삭제하지 않고 `tests/`로 이동**(Q4 임시 결정). 이동은 에디터 FileSystem 독에서(rules 원칙 3)

## C. 초기화 순서
- [ ] **TC-12** 🧪⏱15 · 전투에 진입할 때 출력창의 에러/경고를 전부 기록(`add_child` 이중 부모 여부 확인)
- [x] **TC-13** ⏱20 · `_ready`에서 다른 객체를 읽는 곳 목록 작성 → ② 연결 단계로 옮길 대상 → `analysis/initFlow.md` §2
- [ ] **TC-14** ⏱30 · `battleManager.initialize`를 3단계(생성/연결/시작)로 나누고, 연결 순서를 한 함수에 모은다
- [ ] **TC-15** ⏱20 · `vojnik._ready`의 `get_parent().manager` 제거 → 연결 단계에서 주입
- [ ] **TC-16** ⏱20 · `battleClass._ready`와 `init()`의 역할 정리(컷신 표시, manager 대입 → 연결 단계로)
- [ ] **TC-17** ⏱20 · `subViewportAssembly._ready`가 `currentLayer`에 의존하는 부분 → `bind()`로 이동

## D. 단일 진실 원천
- [ ] **TC-18** ⏱30 · 유닛 목록을 하나로: `battleClass.vojniks`, `manager.vojniks`, `faction.vojniks` → 한 곳 + 조회 함수
- [ ] **TC-19** ⏱30 · 유닛 위치를 하나로: `vojnik.layer`, `vojnik.corridor`는 `cover`에서 계산하도록
- [ ] **TC-20** ⏱30 · `layer.vojniks`를 엄폐물 슬롯 조회로 대체
- [ ] **TC-21** ⏱20 · `die()`가 목록 여러 곳에서 지우던 코드 → 한 곳에서 제거 + `died` signal

## E. 위·옆 참조 제거 (기존 T2-16~23을 이곳으로 이동)
- [ ] **TC-22** 🧭⏱15 · vojnik signal 목록 확정(`moved`, `attacked`, `damaged`, `apChanged`, `died`) ← 기존 T2-16
- [ ] **TC-23** ⏱20 · vojnik → camera, interface 직접 호출을 signal로(`indicateDamage`, `updatePosition`) ← T2-19, T2-21
- [ ] **TC-24** ⏱20 · `hp` → `get_parent()` 호출을 signal로 ← T2-20
- [ ] **TC-25** ⏱20 · `vojnik.MyInterface` 제거 → UI가 `unit → 버튼` 사전을 관리
- [ ] **TC-26** ⏱30 · `manager` 참조를 가진 클래스 5개를 하나씩: 주입 또는 signal로 대체(필요하면 작업을 더 나눈다)
- [ ] **TC-27** ⏱20 · 체인 `a.b.c.d` 34곳 정리(중간 객체에 함수 추가 또는 signal)

## F. 마무리
- [ ] **TC-28** 🧪⏱20 · 측정을 다시 해서 처음 값과 비교 + 스모크 테스트 → 결과를 `structureCleanup.md` 상단에 기록
- [ ] **TC-29** ⏱20 · 각 클래스 파일 맨 위에 `## 책임:` 한 줄 작성(한 줄로 안 써지는 클래스는 진단 문서에 메모)
