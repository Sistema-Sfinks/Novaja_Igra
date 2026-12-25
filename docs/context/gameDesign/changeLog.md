# Claude가 게임 폴더에서 건드린 것

12/23부터 `docs/` 밖의 파일을 바꿀 때마다 여기에 적는다. 새 기록이 위로 간다. 여기 없는 변경은 Claude가 한 것이 아니다.

적는 것: 때, 기준 커밋, 시킨 말, 파일마다 무엇을, 지운 것, 확인한 것, 되돌리는 법.

---

## 2026-12-24 8시 45분 수송기 안의 공군

- **기준:** `c291c79`
- **시킨 말:** "수송기 안에선 공군도 2~3명 정도 나와야함"
- **커밋:** 안 함

| 파일 | 무엇을 |
|---|---|
| `characters/airman.tscn`, `airman_*.png` 여섯 장 (새로) | 공군 병사. 필로트카, 하늘색 깃표와 견장, AK-74. 피해 2 |
| `stage3b.tscn` | 화물칸의 갱 둘 → 공군 둘. 보통 실력 승률 약 83%, 서툰 실력 약 41% |
| `stage3.tscn` | 뒷문의 자동소총 갱 둘 → 공군 둘 (수치는 그대로) |

---

## 2026-12-24 8시 7분 음악 단추, 하단 글 숨김

- **기준:** `fa8bd01` (8시 변경 다음)
- **시킨 말:** "투명 버튼 하나 둬서 배경음악 켜고끌 수", "메인 메뉴 음악 볼륨은 조금만", "하단 바 바로 위 … 일단은 지우고"
- **커밋:** 안 함

| 파일 | 무엇을 |
|---|---|
| `startScreen/startMenuClass.gd`, `startScreen.tscn` | 오른쪽 위 "음악 끄기/켜기". 시작 화면 음악만 멈춤 |
| `mainMenu/mainMenu.tscn` | 음악 -5 → -9 dB |
| `battleHudClass.gd` | `showSpeech = false`. 무전과 외침 글, 그 소리가 안 나옴. true로 바꾸면 되돌아옴 |

---

## 2026-12-24 8시 지프 세 차선, 굴러오는 수류탄, 종결 화면, 볼륨

- **기준:** `fa8bd01` (7시 45분 변경 다음)
- **시킨 말:** "지프를 병력 칸에 넣어서, 레이어마다 왼 가운 오 3개로", "수류탄 계속 던지는 놈", "걍 사건 종결 만 띄우자", "시작 화면 노래는 볼륨을 좀 줄여"
- **커밋:** 안 함

| 파일 | 무엇을 |
|---|---|
| `vojnikClass.gd` | `vehicle` 추가. 지프만 옮겨 다니고 운전병은 행동 불가. 달리는 차 위의 엄폐도는 3부터 |
| `jeepCoverClass.gd`, `battleManager.gd` | 칸마다 차선 셋. 고른 지프를 한 번 더 누르면 앞 칸으로. 뒤로는 못 감 |
| `grenadeClass.gd`, `factionClass.gd` | 지프 앞 칸, 같은 차선에 던짐. 턴이 끝날 때 굴러와 같은 차선이면 다침 |
| `vojnikCardsClass.gd`, `battleHudClass.gd`, `hudGuideClass.gd`, `minimapClass.gd` | 지프 카드, "행동 불가" 표시 |
| `visualizer.gd`, `coverClass/jeep/*.tscn`, `stage3.tscn` | 적 아홉(투척병 셋), 10턴. 보통 실력 승률 약 81% |
| `campaign/caseBoardClass.gd` | "사건 종결"만 |
| `startScreen/startScreen.tscn` | 음악 -3 → -14 dB |

---

## 2026-12-24 7시 45분 추격의 적은 수송기 안에만, 갈림길 휠 설명

- **기준:** `fa8bd01` (7시 30분 변경 다음)
- **시킨 말:** "진입 전에는 적은 수송기에서 쏘기만 해야 함", "마우스 커서 방향에 따라 휠 굴렸을 때 가는 위치가 달라진다는 설명이 있던가?"
- **커밋:** 안 함

| 파일 | 무엇을 |
|---|---|
| `stage3.tscn` | 활주로의 드럼통과 배관을 모두 뺌. 적 여덟은 수송기 뒷문 안의 네 자리에서만 나옴 |
| `stage2.tscn` | 첫 안내 "통로는 둘이다"에 휠과 커서 설명을 붙임 |

---

## 2026-12-24 7시 30분 플레이 기록 반영

- **기준:** `fa8bd01` (7시 15분 변경 다음)
- **시킨 말:** 채팅에 붙여 넣은 플레이 기록
- **커밋:** 안 함

| 파일 | 무엇을 |
|---|---|
| `vojnikClass.gd` | 등이 보일 때도 넘어가는 그림을 씀. 전에는 통째로 기울어짐 |
| `factionClass.gd`, `battleManager.gd` | 턴이 지나 오는 적은 안쪽 칸에서 뛰어 들어옴 |
| `stage2.tscn`, `stage2b.tscn` | 옆방에 갑자기 나타나던 적 셋을 맨 안쪽 칸으로. "양쪽 통로에 병력을 두면" 안내 뺌 |
| `cutScene/opening1, opening2, ending1, ending2.tscn` | 신고 접수 시각, "놈들이", "비올라(무전기)", "총번", 상부의 명령 |
| `startScreen/startMenuClass.gd` | "1986년 여름" 줄 뺌 |

**내가 정한 것:** 신고 시각 23시 40분.

---

## 2026-12-24 7시 15분 차에 탄 추격, 메뉴 카드, 붉은 글

- **기준:** `fa8bd01` (6시 45분 변경 다음)
- **시킨 말:** "차 타고 접근하는 건 맞음. 그걸 전투 기반으로 행동을 제한해서", "클릭도 범위가 이상하게 먹고", "해금 안된 임무 버튼은 아예 안 보이게", 붉은 글 검수
- **커밋:** 안 함

| 파일 | 무엇을 |
|---|---|
| `coverClass/jeepCoverClass.gd`, `seatClass.gd`, `coverClass/jeep/*.tscn` (새로) | 순찰차 한 칸과 차 안의 자리. 탄 칸이나 갈 수 있는 칸에만 차가 보임 |
| `vojnikClass.gd` | `rides`, `drives` 추가. 탄 사람은 못 걷고, 운전병만 차를 옆 칸으로 옮김. 운전병은 못 쏨. 쓰러지면 다음 사람이 대신 몲 |
| `battleManager.gd` | 차가 움직이면 탄 사람도 함께. 행동은 운전병만 씀 |
| `wallClass.gd` | `rolling`: 바닥이 뒤로 흘러감 |
| `visualizer.gd`, `coverGaugeClass.gd` | 운전병 그림(차 그림에 이미 있음)과 탄 사람 머리 위 숫자를 숨김 |
| `stage3.tscn` | 적 여덟, 10턴. 뒷문을 제압하고 차를 붙이면 화물칸으로 |
| `stage2.tscn` | 적을 다 잡으면 깃발 설명 |
| `battleHudClass.gd` | 붉은 글 다섯 → 셋. 문구는 사용자가 정한 그대로 |
| `mainMenu/carouselClass.gd` | 보이는 순서와 눌리는 순서를 맞춤. 테두리, 그림자, 뒤의 빛, "눌러서 캠페인 시작" |
| `campaign/caseBoardClass.gd` | 안 열린 임무는 안 보임 |
| `cutScene/ending.tscn` | 마지막 줄을 "재판은 공개되지 않았다."로 |

---

## 2026-12-24 6시 45분 컷씬 전부 다시, 글자 단추, 완결 화면

- **기준:** `fa8bd01`에 6시 25분 변경을 더한 상태.
- **시킨 말:** "퍼런 버튼 좀 별론데", "컷씬을 손봐야 함. 너무 대충대충", `1224 0629 피드백.txt`
- **커밋:** 안 함

| 파일 | 무엇을 |
|---|---|
| `cutScene/opening1~3, ending1~2, middle1~2, board, ending.tscn` | 사용자 메모와 기획서의 순서대로 대사를 전부 다시 씀. 모두 80여 줄. 장면 안에서 장소가 바뀜 |
| `cutScene/places/` 일곱 장 (새로) | 유조차 마당, 조사실, 구시가지, 무기 상자, 산길, 비행장 철조망, 멈춘 수송기 |
| `cutScene/people/capture, troop, suspect.png` (새로) | 체포조, 내무군, 붙잡힌 자 |
| `cutScene/cutSceneClass.gd` | 말하는 사람만 밝게 |
| `mainMenu/menuKitClass.gd`, `startMenuClass.gd`, `carouselClass.gd`, `caseBoardClass.gd` | 파란 표지판 단추를 빼고 글자 단추로 |
| `campaign/caseBoardClass.gd` | 3장을 깨고 돌아오면 "사건 종결, 1부 완결" 화면. МК-52 사진 출처도 여기에 |
| `stage3b.tscn` | 화물칸 적 셋 → 넷, 8턴. 자동으로 돌린 승률: 잘함 100%, 보통 65% |
| `stage2.tscn` | "후방 사격이다" → "적이 후방에 출현했다" |

**내가 지은 것(메모에 없음):** 화물칸의 마지막 적이 대위라는 것, 전사자 권총을 분실로 처리한 서류에 대위가 서명했다는 것, "내무국에는 사본이 남지 않았다".

---

## 2026-12-24 6시 25분 피드백 0607 (활주로, 메뉴, 전진 목표, 카메라)

- **기준:** `fa8bd01`에 5시 42분 변경을 더한 상태. `export_presets.cfg`는 사용자가 고친 것이라 건드리지 않음.
- **시킨 말:** `1224 0607 피드백.txt`, "일단 '나' 한번 시도해보자"
- **커밋:** 안 함

| 파일 | 무엇을 |
|---|---|
| `battleClass/stage3.tscn`, `layerClass/runway/` (새로) | 추격을 보통 전투로. 활주로 여섯 칸, 9턴 안에 수송기 칸까지. 도형 점선이 있던 옛 추격(`chaseClass.gd`)은 안 쓰지만 지우지 않음 |
| `battleClass/stage3b.tscn`, `cutScene/board.tscn` (새로) | 화물칸 전투와 그 앞의 짧은 대화 |
| `cutScene/ending.tscn`, `places/black.png` | 결말을 늘림: 지도와 신분증 이야기 → 보고 → 두 줄 |
| `stage2.tscn`, `stage2b.tscn`, `event_setGoal.gd`, `battleHudClass.gd`, `minimapClass.gd` | 목표를 "소탕 후 전진"으로. 적을 모두 잡고 깃발 칸에 닿아야 이김 |
| `stage2.tscn` | "지나온 통로로도 적이 들어온다" 뺌 |
| `battleManager.gd`, `vojnikClass.gd`, `supportClass.gd` | 장갑차 사격, 수류탄 폭발, 아군이 맞을 때 카메라가 그 칸으로. 기습한 자동소총 갱이 그 뒤로 자리만 지키던 것을 고침 |
| `effects/fallEffectClass.gd` | 접히는 표현을 없앰. 앞이나 옆이면 넘어가는 그림, 그림이 없으면 통째로 넘어감 |
| `grenadeClass.gd`, `hudGuideClass.gd`, `assets/sounds/land.wav` | 수류탄을 작게, 돌면서 날아와 두 번 튀고 구름. 붉은 깜빡임 대신 화면 표지. 떨어지는 소리 새로 |
| `stage2b.tscn`, `stage2c.tscn`, `stage3.tscn` | 체포조와 내무군 체력 5 → 7 |
| `startScreen/startScreen.tscn`, `startMenuClass.gd` (새로) | 시작 화면. 원래 단추와 이벤트는 숨기고 그대로 부름 |
| `mainMenu/mainMenu.tscn`, `carouselClass.gd`, `menuKitClass.gd`, `menuArt/` (새로) | 메인 메뉴를 겹친 가로 카드로 |
| `campaign/campaign.tscn`, `caseBoardClass.gd` (새로) | 캠페인을 수사 보드와 사건 파일로. 편집기에서만 보이는 시험 단추 네 개 |

[시작](look/menuStart.png) · [메뉴](look/menuCards.png) · [캠페인](look/menuCase.png) · [활주로](look/runway.png)

---

## 2026-12-24 5시 42분 2장의 긴 전투 둘, 체포조, 내무군

- **기준:** `fa8bd01`에 5시 27분 변경을 더한 상태.
- **시킨 말:** "2장 전투가 끝나면 분량이 꽤 긴 전투를 한 두번 더", "아군 체포조", "내무군 병력도 증원", "btr은 창가 레이어에만"
- **커밋:** 안 함

| 파일 | 무엇을 |
|---|---|
| `battleClass/stage2b.tscn` (새로) | 안채. 조장, 운전병, 체포조 2. 적 24명. 처음부터 장갑차 |
| `battleClass/stage2c.tscn` (새로) | 뒤채. 통로 셋. 4턴에 내무군 2명 증원. 적 26명 |
| `events/battleEventClass/event_nextBattle.gd` (새로) | 이기면 캠페인으로 안 돌아가고 다음 전투로. 지면 그 전투부터. 2장을 깼다는 기록은 뒤채를 이겼을 때만 |
| `cutScene/middle1.tscn`, `middle2.tscn` (새로) | 전투 사이의 짧은 대화 |
| `characters/capture*`, `troop*` (새로) | 체포조(АКМ, 방탄복)와 내무군. 피해 2의 자동소총 |
| `vojnikClass.gd`, `battleManager.gd` | 아군 자동소총도 연달아 쏨. 내 사격이라 반드시 맞음 |
| `supportClass.gd`, `layerClass.gd`, `wallClass.gd`, `minimapClass.gd`, `battleHudClass.gd`, `tutorialClass.gd` | 장갑차는 창이 있는 칸만. 배치도에 되는 칸만 표시 |
| `layerClass/hideout/window.png` (새로), `stage2.tscn` | 은신처 창문 벽. 첫 전투의 바깥쪽 네 칸 |
| `coverClass/factory/pipe_side.png` (새로) | 송유관 옆모습 |
| `vojnikCardsClass.gd` | 여섯 명이면 글씨를 줄여 안 겹치게 |

자동으로 돌린 승률(각 9~13판이라 대략): 첫 전투 잘함 100%, 보통 85% · 안채 100%, 91% · 뒤채 100%, 100%, 많이 서툴면 40%.

[화면](look/longBattles.png)

---

## 2026-12-24 5시 27분 피드백 0459 (문체, 숫자 표시, 옆모습)

- **기준:** `fa8bd01`에 4시 30분 변경을 더한 상태. 그 뒤로 고치신 것이 없는지 확인했다.
- **시킨 말:** `1224 0459 피드백.txt`
- **커밋:** 안 함

| 파일 | 무엇을 |
|---|---|
| `tutorial/tutorialClass.gd`, `tutorialStepClass.gd` | 왼쪽 초록 줄을 뺌. 소제목은 측면, 수류탄, 자동소총, 장갑차가 처음 나올 때만. 뒤돌기 안내(`TURN`)는 단추든 우클릭이든 돌기만 하면 넘어감 |
| `stage1~3.tscn` | 안내를 교범 문체로, 실제 규칙의 숫자로 다시 씀. 드럼통 대신 엄폐도. 휠이 커서 쪽으로 간다는 설명 |
| `vojnikClass/coverGaugeClass.gd` | 병력 옆 막대를 숫자로("엄폐 4↑", "체력 5"). 화살표는 턴이 끝날 때 바뀌는 쪽 |
| `battleInterface/battleHudClass.gd`, `vojnikCardsClass.gd`, `hudGuideClass.gd` | 조작판 가운데에 고른 병력의 체력, 엄폐도, 피격률. 색 설명은 뺌. 카드와 마우스 설명도 숫자 |
| `battleInterface/letterboxClass.gd` (새로), `battleManager.gd` | 자동소총이 처음 나올 때 위아래 검은 띠와 한마디. 이어서 설명 |
| `battleInterface/helpPageClass.gd` | 도움말을 "할 일: 방법"과 규칙 여섯 줄로 |
| `hud/menuRetry*.png`, `hud/bar.png` | "재시작", 상표 글씨 간격 |
| `vojnikClass.gd`, `visualizer.gd`, `effects/faceCameraClass.gd` | 쏘는 동안 그림이 상대 쪽을 봄(엄폐 방향은 그대로). 앞, 뒤, 좌, 우가 90도씩 같음(전에는 120, 120, 60, 60) |
| `effects/hitEffectClass.gd` | 안 쓰게 된 `showPips` 지움. 맞으면 "체력 n" |
| `characters/*_side_idle.png`, `*_side_shot.png` (새로 13장), `*.tscn` | 모든 병력의 옆모습 |
| `coverClass/visualCoverClass.gd`, `factory/drumA_side.png`, `drumB_side.png` | 드럼통을 옆에서 보면 한 통만 |
| `cutScene/people/sergeant.png`, `textBoxClass.gd`, `ending.tscn` | 손짓 없는 조장, 꾸밈 없는 대사 띠, 보고는 검은 화면에 이름 없이 |

[숫자 표시](look/numbers.png) · [레터박스](look/letterbox.png) · [도움말](look/helpPlain.png)

---

## 2026-12-24 4시 30분 갱의 뒷모습 사격 그림

- **기준:** `fa8bd01`에 4시 17분 변경을 더한 상태.
- **시킨 말:** 에셋 세션의 그림 작업을 이관하라고 하신 것(28, 30, 31번 꾸러미)
- **커밋:** 안 함

| 파일 | 무엇을 |
|---|---|
| `characters/gunner_back_shot.png`, `boss_back_shot.png`, `thugB_back_shot.png` (새로) | 등을 보이고 쏘는 그림. 자동소총 갱은 뒤돌면 갱 A로 바뀌던 것이 고쳐짐 |
| `characters/gunner.tscn`, `boss.tscn`, `thugB.tscn` | 새 그림 연결. 자동소총 갱은 뒤 대기 그림이 없어 같은 그림을 씀 |
| `characters/*.png` | 새 그림이 들어와 색판을 다시 맞춤. 모양은 같음 |

---

## 2026-12-24 4시 17분 안내창과 목표 창을 이전 모양으로, 고증 고침

- **기준:** `fa8bd01`에 4시 0분 변경을 더한 상태. 그 뒤로 고치신 것이 없는지 확인했다.
- **시킨 말:** "오버레이 튜토리얼과 상단 목표 창은 이전이 낫다", "왜 전반적으로 더 AI같아졌지?", "뽑은 에셋들 고증 검사 한 번 돌려"
- **커밋:** 안 함

| 파일 | 무엇을 |
|---|---|
| `tutorial/tutorialClass.gd` | 안내창을 이전의 검은 띠로. 시킬 때는 한 줄, 규칙을 가르칠 때만 작은 소제목 |
| `battleInterface/hudGuideClass.gd` | 목표를 이전처럼 위 가운데 한 줄로. 급할 때만(수류탄, BTR, 모두 행동함) 밑에 한 줄 더. 마우스 설명도 검은 띠 |
| `battleInterface/battleHudClass.gd` | 턴과 적 표시에서 금속 테를 뺌. `getUrgent` 추가 |
| `battleInterface/vojnikCardsClass.gd` | "선택", "행동 가능"을 없애고 "행동 끝"만 보임 |
| `stage1~3.tscn` | 안내 문장을 줄임 |
| `cutScene/textBoxClass/textBoxClass.gd` | 이름 색을 병력 카드의 노랑에서 가져옴(모양은 그대로) |
| `chase/jeep.png`, `chase/road.png`, `layerClass/cargo/wall.png` | 고증: 노란 순찰차, 쓰는 활주로, 크림색 화물칸 |
| `cutScene/people/clerk.png`, `sergeant.png`, `places/nightRoad.png`, `airfield.png` | 고증: 준위 견장과 모자, 조장 줄 자리, 앞유리 기둥, 활주로 |

[화면](look/oldWindowsBack.png) · [고증 전후](look/factCheck1224.png) · [고증 검사표](../assetPlan/characterResearch.md) · [AI처럼 보인 까닭](aiLook.md)

---

## 2026-12-24 4시 0분 피드백 문서 반영 (전투 화면, 안내, 컷씬)

- **기준:** `fa8bd01` (03:20)에 3시 30분 변경을 더한 상태. 그 뒤로 고치신 것이 없는지 확인했다.
- **시킨 말:** `1224 0334 피드백.txt`
- **커밋:** 안 함

| 파일 | 무엇을 |
|---|---|
| `battleInterface/hud/` (그림 24장) | 실물 사진 조각으로 만든 조작판, 턴 표시, 창, 명판, 체력 칸, 엄폐 칸(드럼통), Pause 단추. 상표 글씨 자리에 "ЭЛЕКТРОНИКА КОМАНДНЫЙ ПУЛЬТ"를 인쇄 |
| `battleHudClass.gd` | 턴과 적 수를 오른쪽 위로. 조작판에 병력 색 읽는 법. 무전은 자막으로 |
| `hudGuideClass.gd` | 왼쪽 위 목표 명판(목표 + 지금 할 일). 마우스를 대면 나오는 설명도 명판으로 |
| `vojnikCardsClass.gd` | "선택 / 행동 가능 / 행동 끝" 글자. 체력과 엄폐를 실물 칸으로 |
| `vojnikClass/coverGaugeClass.gd` | 병력 옆 수치 막대를 같은 실물 칸으로 |
| `battlePauseMenu.gd`, `helpPageClass.gd` | Pause 창을 새로(계속하기, 처음부터 다시, 도움말, 설정, 전투 나가기). 옛 창은 지우지 않고 숨김 |
| `tutorial/tutorialClass.gd`, `stage1~3.tscn` | 안내를 "제목 + 설명" 창으로. 말투는 "~습니다". 임무 1에 버티기, 체력과 엄폐, 뒤돌아보기 설명을 더함 |
| `battle/battle.gd` | 결과 창의 말 "버틴 턴" |
| `cutScene/people/` | 조장과 운전병을 컷씬용 새 그림으로, 보안실 직원과 비행장 근무자는 새로 |
| `cutScene/places/` | 정문, 밤길, 은신처 배경 새로 |
| `cutScene/opening1~3.tscn`, `ending.tscn` | 대사를 짧고 건조하게 다시 씀, 배경과 인물 연결 |
| `cutScene/ending1.tscn`, `ending2.tscn` (새로) | **1장과 2장의 끝 컷씬.** 이기면 나오고, 끝나면 저장하고 나감 |
| `cutScene/textBoxClass/textBoxClass.gd` | 대사 창을 전투 창과 같은 계기판으로 |

[컷씬 화면](look/cutscenes1224.png)

**아직 임시:** 전투, 컷씬, 추격에는 음악이 없음.

---

## 2026-12-24 3시 30분 추격, 화물칸, 쓰러지는 그림

- **기준:** `fa8bd01` (03:20). 그 뒤로 고치신 것이 없는지 확인했다.
- **시킨 말:** 할 일 목록의 "구린 사망모션 고치기", 그림 뽑기 자동화, "할 거 미리 해놓으셈"
- **커밋:** 안 함

| 파일 | 무엇을 |
|---|---|
| `chase/road.png`, `jeep.png`, `jump.png` (새로), `chaseClass.gd` | 추격의 임시 도형을 그림으로. 조장이 조수석에 앉고, 일어나고, 뛰는 자리와 크기를 순찰차 그림에 맞춤 |
| `layerClass/cargo/` (새로), `stage3.tscn` | 화물칸 벽, 늑골, 바닥 |
| `characters/*_front_fall.png` (새로), `boss, gunner, thugA, thugB.tscn` | 앞에서 맞으면 넘어가는 그림으로 바뀌며 쓰러짐. 등을 보이거나 옆모습이면 예전 방식 |
| `cutScene/places/airfield.png`, `opening3.tscn`, `ending.tscn` | 3장 컷씬과 결말의 배경 |
| `campaign/campaign.gd`, `campaign.tscn` | "시험" 단추는 **편집기에서 실행할 때만** 보이고 exe에서는 숨음. "시험 3장" 추가 |

[화면](look/newArt.png)

---

## 2026-12-24 2시 41분 임무 3, 컷씬, 새 인물 그림

- **기준:** `d245512` "이동 전 커밋". 그 뒤로 고치신 것이 없는지 확인했다.
- **시킨 말:** "이미지는 일단 보류, 컷씬 텍스트로 표현하자 일단", "할 거 미리 해놓으셈", "아 컷씬 전체를 글만으로가 아니라 마지막 보고서 말한건데", 할 일 목록의 임무 3, 컷씬, 사망 모션
- **커밋:** 안 함

| 파일 | 무엇을 |
|---|---|
| `battle/battleClass/stage3.tscn` (새로) | 임무 3. 컷씬 → 추격 → 조장 혼자 화물칸 여섯 차례 → 보고 |
| `campaign/campaign.tscn` | 3장 단추가 옛 시험용 전투 대신 임무 3을 엶 |
| `stage1.tscn`, `stage2.tscn` | 시작할 때 컷씬. 임무 2의 "대원"이 자기 그림을 씀 |
| `cutScene/opening1~3.tscn`, `ending.tscn`, `people/`, `places/` (새로) | 컷씬 네 개와 인물, 배경 그림 |
| `cutScene/cutSceneClass.gd` | 끝났다는 신호 `S_ended`. **안 보이는 컷씬이 스페이스로 넘어가던 것을 고침.** "다시 하기"에서는 건너뜀(`skipsOpening`) |
| `cutScene/textBoxClass/textBoxClass.tscn` | 대사 글씨 24 → 32, 줄바꿈 |
| `event_runCutScene.gd` | 컷씬 동안 전투를 멈추고, 끝나면 `whenEnded`를 부름. `endsBattle`은 결말용 |
| `battle/battle.gd` | `retry`가 컷씬을 건너뛰게 |
| `chase/chaseClass.gd`, `event_startChase.gd`, `chase/plane.png` | 비행기 그림, 지붕 없는 차, 조장이 뛰어오르는 연출(`leap`), 뛰는 그림 자리 `jumpPicture` |
| `fallEffectClass.gd`, `vojnikClass.gd` | 맞고 넘어가는 그림 자리 `fallfront`. 그림이 없으면 지금처럼 |
| `characters/` | 대원 네 자세와 `private.tscn` 새로. 나머지 인물은 색을 맞춘 새 판 |

**아직 임시:** 순찰차와 활주로는 도형, 화물칸은 공장 벽, 3장 컷씬과 결말의 배경은 검정.

---

## 2026-12-23 21시 07분 뒤로 갈 때는 커서를 반대로

- **기준:** `dfcca67` "8시커밋" 위에 20시 54분에 넣은 것까지. 그 뒤로 고치신 것이 없는지 확인했다.
- **시킨 말:** "뒤로 갈 때는 커서 방향을 반대로 봐야함"
- **커밋:** 안 함

| 파일 | 무엇을 |
|---|---|
| `battle/battleClass/subViewportAssembly.gd` | `getChoices`, `getWish`, `raycast`에서 뒤로 갈 때 커서를 반대로 읽음 |

**규칙(바로 아래 20시 54분 것을 고침)**
- 뒤로 갈 때 커서가 왼쪽이면 오른쪽 뒤로, 오른쪽이면 왼쪽 뒤로 물러난다.
- 옆 통로에서 물러나 나오면 커서가 있는 쪽을 본다. 가운데면 들어가기 전에 보던 쪽.
- 커서를 가만히 두고 휠을 반대로 돌리면 온 길을 되짚는 것은 그대로.

---

## 2026-12-23 20시 54분 휠이 뒤로도 커서를 따름

- **기준:** `dfcca67` "8시커밋" 위에 20시 27분에 넣은 것까지. 그 뒤로 고치신 것이 없는지 확인했다.
- **시킨 말:** "마우스 휠 뒤로 뺄 때 어떤 방향으로 커서가 있어도 걍 초기 정면 방향으로 가짐"
- **커밋:** 안 함
- **원인:** 뒤로 갈 때 시작점을 카메라 뒤로 잡아서 늘 바로 뒤 칸만 골랐고, 옆 통로에서 나오면 늘 레이어의 정면을 보게 했다.

| 파일 | 무엇을 |
|---|---|
| `battle/battleClass/subViewportAssembly.gd` | 새 함수 `getAim`(커서가 왼쪽인지 오른쪽인지), `getChoices`(갈 수 있는 이웃), `getWish`(도착해서 볼 쪽), `retrace`(온 길 되짚기). `raycast`는 뒤로 갈 때 앞뒤만 뒤집음 |

**규칙**
- 앞이든 뒤든 커서가 있는 쪽으로 간다. 옆 통로는 커서가 그쪽으로 35% 넘게 벗어났을 때만.
- 옆 통로에서 나올 때 커서가 가운데면, 들어가기 전에 보던 쪽을 본다.
- 커서를 40픽셀 안에서 가만히 두고 휠을 반대로 돌리면 온 길을 그대로 되짚는다.

**바꾸려면:** 파일 위쪽의 `SIDEAIM`(0.35), `SAMESPOT`(40).

---

## 2026-12-23 20시 27분 카메라가 누르자마자 반응

- **기준:** `dfcca67` "8시커밋". 그 뒤로 고치신 것이 없는지 확인했다.
- **시킨 말:** "내 조작에 대한 반응이 너무 느림. 반응성은 유지하면서도 카메라가 어느 경로를 거쳐 이동하는지, 공간을 인식할 수 있게 하고 싶음"
- **커밋:** 안 함
- **원인:** 19시 55분에 넣은 것이 천천히 출발해서, 누른 뒤 0.05초 동안 4%쯤만 움직였다.

| 파일 | 무엇을 |
|---|---|
| `battle/battleClass/camera.gd` | 천천히 출발하던 `glide`를 없애고 바로 출발하는 `approach`로. 새 함수 `getPace`(옆 통로로 들어갈 때는 시선이, 나올 때는 몸이 먼저), `forgetFreed`(이동 중에 전투가 끝나도 오류가 없게) |
| `minimapClass.gd` | 지나온 길이 1.6초 동안 남음(전에는 0.9초) |
| `tutorialClass.gd` | 카메라가 멈춘 뒤 안내가 더 빨리 나타남 |

| 이동 | 90% 도착, 전 | 지금 |
|---|---|---|
| 한 칸 | 0.65초 | 0.25초 |
| 옆 통로로 들어가기, 나오기 | 0.60초 | 0.35초 |
| 뒤돌기 | 0.77초 | 0.33초 |
| 임무 2의 가장 먼 칸 | 1.72초 | 0.57초 |

**빠르기를 바꾸려면:** `camera.gd` 위쪽의 `MOVETIME`, `TURNTIME`(지금 0.1). 꺾는 순서를 빼려면 `HOLDBACK`을 1로.

---

## 2026-12-23 20시 07분 뒤돌기를 우클릭으로

- **기준:** `5f83ce6` "6시 커밋" 위에 19시 55분에 넣은 것까지. 그 뒤로 고치신 것이 없는지 확인했다.
- **시킨 말:** "카메라 돌리는 단축키 우클릭으로 바꾸자"
- **커밋:** 안 함

| 파일 | 무엇을 |
|---|---|
| `project.godot` | 입력 `action_flip_camera`를 F에서 마우스 오른쪽 단추로. **F는 이제 안 먹음** |
| `hud/cameraKey.png`, `cameraKeyDown.png` | 노란 키의 F를 우클릭 마우스 그림으로 (`docs/context/gameDesign/ui52/mouseKey.py`로 만듦) |
| `helpPageClass.gd` | "뒤돌아보기"를 "우클릭으로 뒤돌기"로 |
| `stage2.tscn` | 안내 "뒤에서 쐈습니다! 우클릭으로 뒤돌아보세요" |
| `subViewportAssembly.gd` | 새 함수 `isCovered`. Pause 창이나 컷신이 떠 있으면 휠과 우클릭이 안 먹음 |
| `tutorialClass.gd` | 안내 중에 딴 데를 보면, 카메라가 멈춘 뒤 가리킬 대상으로 다시 맞춤 |

**되돌리려면:** 프로젝트 설정 > 입력 맵 > `action_flip_camera`에서 키를 바꾼다.

---

## 2026-12-23 19시 55분 카메라가 부드럽게 움직임

- **기준:** `5f83ce6` "6시 커밋" 위에 18시 44분에 넣은 것까지. 그 뒤로 고치신 것이 없는지 확인했다.
- **시킨 말:** "카메라 이동할 때, 너무 확확 이동해서 어디서 어디로 갔는지 모르겠음"
- **커밋:** 안 함
- **원인:** ① 방향이 한 프레임에 바뀌었다. ② 자리가 프레임마다 1/7씩 가서, 144Hz 화면에서는 60Hz의 2.4배로 빨랐다. ③ 먼 칸은 벽을 가로질러 곧장 갔다.

| 파일 | 무엇을 |
|---|---|
| `battle/battleClass/camera.gd` | 새 함수 `travel`, `findWay`, `measure`, `advance`, `glide`, `getGoal`, `isMoving`, `getYawOf`. `getLag`와 `setReceivedPosition`은 없앰. `setOrientation`과 `flip`은 이제 목표 방향만 정하고, `_process`가 시간 기준으로 돌림 |
| `subViewportAssembly.gd` | `setCursor`가 `travel`을 부름. 휠은 도착할 자리와 방향을 기준으로 고름. 새 함수 `waitStill` |
| `battleManager.gd` | 기습하는 적은 카메라가 도착한 뒤에 쏨 |
| `minimapClass.gd` | 지나온 길을 굵은 선으로(`drawTrail`), 화살표가 카메라와 함께 움직임(`drawEye`) |
| `tutorialClass.gd` | 카메라가 가는 동안 안내를 걷었다가 멈추면 서서히 보임(`isWaiting`) |

**빠르기를 바꾸려면:** `camera.gd` 위쪽의 `MOVETIME`(이동)과 `TURNTIME`(회전). 지금 0.3이고 클수록 느리다.

**걸리는 시간(90% 도착):** 한 칸 0.65초, 옆 통로 0.6초, 뒤돌기 0.8초, 임무 2의 가장 먼 칸 1.7초. 30, 60, 144fps에서 같다.

[화면](look/cameraMove.png)

---

## 2026-12-23 18시 44분 은신처, 갱 A의 옆모습, 맞을 때의 번쩍임

- **기준:** `5f83ce6` "6시 커밋". 그 뒤로 고치신 것이 없는지 확인했다.
- **시킨 말:** 앞서의 "지금까지 확보된 에셋 가지고 게임에 넣어보자". 에셋 세션이 새 그림이 나왔다고 알려 옴. **은신처 장면은 사용자가 아직 의견을 말하지 않은 상태에서 넣었다.**
- **커밋:** 안 함

| 파일 | 무엇을 |
|---|---|
| `battle/battleScenes/layerClass/hideout/` (새 폴더) | 은신처 벽, 틀, 바닥 그림과 `hideoutWall.tscn` |
| `stage2.tscn` | 벽을 모두 은신처로. 가로 통로의 엄폐물을 양 끝으로 옮김(기둥에 안 가리게) |
| `characters/` | `thugA_side_shot`(옆모습 사격), `driver_back_idle` 새로 넣음. 나머지는 색을 맞춘 새 판 |
| `battleManager.gd` | 새 함수 `getAmbushCover`. 기습하는 적이 맞을 사람 쪽 자리에서 나옴 |
| `battle/visualizer.gd` | 옆모습의 총 끝 자리. 자세를 바꾸면 바로 옆모습인지 정함 |
| `subViewportAssembly.gd` | 뒤집힌 그림도 클릭이 맞게 |
| `whiteFlash.gdshader`, `visualizer.gd` | 맞을 때 몸이 아니라 가장자리만 하얘지던 것을 고침 |

**은신처를 공장으로 되돌리려면:** `hideoutWall.tscn`의 네 그림을 `factory/` 것으로 바꾼다.

[화면](look/hideout.png)

---

## 2026-12-23 18시 08분 수류탄, 폭발, 화염을 실제 앞뒤대로

- **기준:** 아래 변경까지 넣은 상태 (커밋 안 됨). 넣기 전에 고치신 것이 없는지 확인했다.
- **시킨 말:** "수류탄이 다른 모든 것보다 앞에 보이는데"
- **커밋:** 안 함

| 파일 | 무엇을 |
|---|---|
| `grenadeClass.gd` | 수류탄과 폭발 연기의 "항상 맨 앞에 그리기"(`no_depth_test`, `render_priority`)를 뺌 |
| `hitEffectClass.gd` | 총구 화염과 먼지도 같음. 화염과 총알 줄이 `getMuzzle`에서 나옴 |
| `battle/visualizer.gd` | 새 함수 `getMuzzle`. 사격 그림에서 잰 총 끝의 자리 |

맞은 뒤의 체력 칸과 엄폐도 눈금은 읽는 표시라 지금처럼 맨 앞에 둔다.

[화면](look/depth.png)

---

## 2026-12-23 17시 59분 던지는 자세, 자동소총 갱, 운전병 뒷모습

- **기준:** 아래 변경까지 넣은 상태 (커밋 안 됨). 넣기 전에 고치신 것이 없는지 확인했다.
- **시킨 말:** 앞서의 "지금까지 확보된 에셋 가지고 게임에 넣어보자". 에셋 세션이 새 그림이 나왔다고 알려 옴.
- **커밋:** 안 함

| 파일 | 무엇을 |
|---|---|
| `characters/` | `thugA_front_throw`, `gunner_front_idle`, `gunner_front_shot`, `driver_back_shot`, `driver_front_idle` 새로 넣음. `gunner.tscn` 새로 만듦. `thugA.tscn`에 던지는 자세, `driver.tscn`에 뒷모습. 나머지 인물 그림은 색을 맞춘 새 판 |
| `stage2.tscn`, `testBranch.tscn` | 자동소총 적을 `gunner`로 |
| `battle/visualizer.tscn` | 클릭 상자 폭 3.4 → 4.6 (던지는 팔) |
| `tutorialClass.gd`, `helpPageClass.gd` | 던지는 사람의 밝은 네모를 넓힘. 도움말의 "던진다"를 새 그림으로 |

아직 때운 것: 자동소총 갱의 뒷모습은 갱 A 것, 운전병의 뒤 대기는 뒤 사격 것, 하사와 대원은 조장 것.

[화면](look/poses.png)

---

## 2026-12-23 17시 49분 수류탄 실물 그림

- **기준:** 아래 변경까지 넣은 상태 (커밋 안 됨). 넣기 전에 고치신 것이 없는지 확인했다.
- **시킨 말:** "수류탄 이미지 너무 짜침" / 에셋 세션이 전한 답 "f1은 실물 가지고 하셈"
- **커밋:** 안 함

| 파일 | 무엇을 |
|---|---|
| `battle/battleScenes/grenade/grenade.png`, `grenade_hand.png` (새 파일) | 바닥에 누운 것, 손에 든 것. 에셋 세션이 실물 사진(위키미디어 F1_grenade_DoD.jpg, 미 해군, 퍼블릭 도메인)으로 만듦 |
| `grenadeClass.gd` | 위의 그림을 씀. 코드로 그리던 임시 도형(`drawTemporary`, `getPicture`)을 없앰. 붉은 깜빡임을 약하게 |
| `vojnikClass.gd`, `helpPageClass.gd` | 손에 든 그림을 씀. 던지려는 적의 수류탄이 안내의 밝은 네모 안에 들어오게 자리를 옮김 |

[화면](look/grenade.png)

---

## 2026-12-23 17시 31분 운전병 그림

- **기준:** 아래 변경까지 넣은 상태 (커밋 안 됨).
- **시킨 말:** 앞서의 "지금까지 확보된 에셋 가지고 게임에 넣어보자". 에셋 세션이 새 그림이 나왔다고 알려 옴.
- **커밋:** 안 함

`characters/driver.tscn`, `driver_front_shot.png` 새로 넣음. `stage2.tscn`의 `patrol1`을 운전병으로. 나머지 인물 그림 14장은 색을 맞춘 새 판으로 덮어씀. 운전병의 뒷모습은 아직 조장 것, 앞 대기는 앞 사격 것.

---

## 2026-12-23 17시 28분 직접 해야 넘어가는 안내, 할 일 표시, 각도대로 기우는 그림

- **기준:** `2f7a3dc` "4시 반 커밋" + 아래 휠, 카드 변경 (커밋 안 됨). 넣기 전에 고치신 것이 없는지 확인했다.
- **시킨 말:** "튜토리얼이나 수류탄 등장시 스테이지의 강제성이 좀 부족함" / "좀 불친절함" / "90도 각도일 때 걍 뒷모습이 보이거나 앞모습이 보이는데 … 각도대로 기울어서 보여야 하는데"
- **커밋:** 안 함

| 파일 | 무엇을 |
|---|---|
| `tutorialClass.gd`, `tutorialStepClass.gd` | 밝은 곳을 누르면 시킨 일을 대신 해 주고, 그 일을 해야 넘어감. 할 수 없는 상황이면 저절로 건너뜀. 대상을 전투 중에 고르는 자리(쏠 수 있는 아군, 피할 사람, 피할 엄폐물 등)와 할 일(뒤돌아보기, BTR 부르기, 자리 고르기)을 더함. Pause는 언제나 눌림 |
| `event_ambush.gd`, `battleManager.gd` | 기습마다 `lesson`을 걸 수 있음. 다음 내 차례에 뜸 |
| `event_spawnNear.gd`, `event_throwIn.gd`, `event_sureDrop.gd` (새 파일) | 아군이 보이는 자리에 적을 내보냄 / 문 쪽에서 수류탄이 날아듦 / 다음 투척병은 맞으면 반드시 떨어뜨림 |
| `hudGuideClass.gd` (새 파일), `battleHudClass.gd` | 화면 위에 목표, 가운데 판에 지금 할 일, 마우스를 올리면 결과, 모두 움직이면 행동 종료를 가리킴 |
| `faceCameraClass.gd`, `visualizer.gd`, `visualCoverClass.gd`, `fallEffectClass.gd` | 실제 각도대로 기울되 50도에서 멈춤. 카메라 코앞의 것은 숨김 |
| `vojnikClass.gd` | 옆모습 자리 `sideidle`, `sideshot`(화면 왼쪽을 보는 그림. 오른쪽은 뒤집어 씀) |
| `subViewportAssembly.gd` | `click`에서 `getThingAt`을 떼어 냄(마우스 설명도 씀) |
| `stage1.tscn`, `stage2.tscn` | 안내를 다시 짬. 임무 2에서 뒤쪽 기습 하나와 왼쪽 바깥 기습을 뺌 |

[화면](look/lessons.png)

---

## 2026-12-23 16시 56분 병력 카드

- **기준:** `2f7a3dc` "4시 반 커밋" + 아래 휠 변경 (커밋 안 됨). 넣기 전에 고치신 것이 없는지 확인했다.
- **시킨 말:** "원래 기획대로 아래 인터페이스에 내 팩션 vojnik들 다 카드로 표시하는 창이 있는 게 나을 거 같은데"
- **커밋:** 안 함

| 파일 | 무엇을 |
|---|---|
| `battle/battleScenes/battleInterface/vojnikCardsClass.gd` (새 파일) | 카드. 이름, 초상, 체력, 엄폐도, 행동이 남았는지. 누르면 고르고 카메라가 감. 쓰러지면 자리에 X |
| `battleHudClass.gd` | 큰 유리창에 카드(`CARDS`). 차례와 적 수는 작은 창으로(`DIGITCENTERS` 등). 아군 수는 없앰. 안내 글을 18칸 위로 |
| `hud/bar.png` | 작은 표시창이 있는 새 판. 만든 도구는 `ui52/barCards.py` |
| `tutorialClass.gd` | `COUNTS`가 가리키는 자리 |
| `vojnikClass.gd` | `title`(카드에 적히는 이름) |
| `stage1.tscn`, `stage2.tscn` | 이름: 조장, 운전병, 하사, 대원 |

전에 만들어 두신 `vojnikInterfaceButton`은 옛 AP 방식이라 쓰지 않고 그대로 뒀다. 이름과 초상 구성은 거기서 가져왔다.

[화면](look/cards.png)

---

## 2026-12-23 16시 47분 휠을 빨리 돌리면 뒤집히던 것

- **기준:** `2f7a3dc` "4시 반 커밋". 그 뒤로 고치신 것이 없는지 확인했다.
- **시킨 말:** "마우스 휠 개빠르게 돌리면 카메라 반전되는데 이거 의도한거임?"
- **커밋:** 안 함

| 파일 | 무엇을 |
|---|---|
| `battle/battleClass/subViewportAssembly.gd` | `_input`: 앞뒤를 카메라가 아니라 지금 보는 레이어를 기준으로 가름(`BACKDOT`). `raycast`: 카메라가 도착할 자리에서 고름 |
| `battle/battleClass/camera.gd` | 새 함수 `getLag`. 멈출 자리까지 남은 거리 |

**까닭:** 13시에 넣은 "가는 쪽을 본다"가 원인. 카메라는 천천히 따라가는데 휠은 지금 카메라 자리를 기준으로 골라, 지나온 칸을 앞쪽으로 착각했다.

**확인한 것:** 네 통로에서 여섯 빠르기로 앞뒤, 48번. 고치기 전 35번 어긋남(18번 뒤집힘), 고친 뒤 0번. 옆을 가리키면 옆 통로로 들어가고, F로 돌아본 뒤에는 앞뒤가 바뀌는 것도 확인.

**되돌리는 법:** `git restore battle/battleClass`

---

## 2026-12-23 14시 53분 Pause 창의 도움말, Pause 단추 자리

- **기준:** 아래 변경까지 넣은 상태 (커밋 안 됨). 넣기 전에 고치신 것이 없는지 확인했다.
- **시킨 말:** 도움말을 넣을지 여쭌 것에 "ㅇㅇ" / "pause 버튼 왼쪽 위 모서리를 창 왼쪽 위모서리에 맞춰주셈"
- **커밋:** 안 함

| 파일 | 무엇을 |
|---|---|
| `battle/battleScenes/battleInterface/helpPageClass.gd` (새 파일) | 도움말 한 장. 말은 `POSES`와 `words`에 있음 |
| `battlePauseMenu.gd` | "Placeholder" 자리(`Label2`)에 도움말을 넣음. 창이 떠 있는 동안 뒤의 전장과 단추가 안 눌리게 함(전에는 눌렸음) |
| `battlePauseMenu.tscn` | 창을 넓히고(여백 200/100 → 90/62) 바탕을 덜 비치게 |
| `battleHudClass.gd` | `PAUSEKEY` 자리 (10, 10) → (0, 0) |
| `grenadeClass.gd` | 수류탄 그림을 한 번만 만들어 두고 씀(`getPicture`) |

[화면](look/helpPage.png)

---

## 2026-12-23 14시 42분 갱 B와 우두머리의 앞 대기 그림

- **기준:** 아래 변경까지 넣은 상태 (커밋 안 됨).
- **시킨 말:** 앞서의 "지금까지 확보된 에셋 가지고 게임에 넣어보자". 에셋 세션이 새 그림이 나왔다고 알려 옴.
- **커밋:** 안 함

`battle/battleScenes/vojnikClass/characters/`만 바뀜: `thugB_front_idle.png`, `boss_front_idle.png` 새로 넣음. `thugB.tscn`, `boss.tscn`의 앞 대기를 갱 A 것에서 자기 것으로. 나머지 인물 그림 12장은 색을 맞춘 새 판으로 덮어씀.

---

## 2026-12-23 14시 39분 쓰러지는 표현

- **기준:** 아래 클릭 판정까지 넣은 상태 (커밋 안 됨). 넣기 전에 고치신 것이 없는지 확인했다.
- **시킨 말:** "죽는 표현 너무 별로임"
- **커밋:** 안 함

| 파일 | 무엇을 |
|---|---|
| `battle/battleScenes/effects/fallEffectClass.gd` (새 파일) | 그림을 허리에서 상체와 하체로 나눠 무너지게 함. 세 가지가 들어 있고 맨 위 `style`로 고름: `SLUMP`(지금), `SINK`, `CRUMBLE` |
| `battle/battleScenes/effects/dissolve.gdshader` (새 파일) | 알갱이로 부스러짐, 번쩍임, 어두워짐 |
| `vojnikClass.gd` | `fall`이 위의 것을 부름. `FALLTIME` 없앰. 판자처럼 넘어지던 코드 없앰 |
| `battle/visualizer.gd` | 넘어질 때만 쓰던 `facing` 없앰 |

세 가지 비교: [그림](look/fall.png)

---

## 2026-12-23 14시 33분 클릭 판정

- **기준:** `9e3fe4b` + 아래 14시, 14시 15분 변경 (커밋 안 된 상태). 넣기 전에 고치신 것이 없는지 확인했다.
- **시킨 말:** "한 칸 앞 엄폐물 누르는데 두 칸 앞 적을 쏨 … 엄폐물 판정부터 하자"
- **커밋:** 안 함

| 파일 | 무엇을 | 까닭 |
|---|---|---|
| `battle/battleClass/subViewportAssembly.gd` | `click`을 다시 씀. `pick`을 없애고 `pickAll`, `isDrawnAt`을 넣음 | 병력만 먼저 찾아 앞의 엄폐물을 뚫었음. 이제 가까운 것부터 보고, 그림이 투명한 곳은 지나침. 벽에 가린 것은 안 잡힘 |
| `battle/battleScenes/layerClass/wallClass.gd` | `solids`, `addSolid`, `hides` | 두 점 사이를 벽이 가리는지 계산 |
| `battle/visualizer.tscn` | 클릭 상자 2.5×5 → 3.4×5.8 | 모자와 팔이 상자 밖이었음 |
| `battle/battleScenes/coverClass/visualCoverClass.tscn` | 클릭 상자 5.4×3.5 → 6.4×3.7, 가운데로 | 배관의 양 끝이 상자 밖이었음 |

엄폐물을 무조건 먼저 찾지 않은 까닭: 앞에 보이는 적을 눌렀을 때 그 뒤쪽의 엄폐물이 잡힌다.

**확인한 것:** 화면에 그려진 것과 클릭 결과를 8개 시점, 약 2만 점에서 비교. 틀린 곳이 16~56%에서 0~0.4%로. 신고하신 경우를 재현해 이동만 하는 것을 확인.

**되돌리는 법:** Claude에게 말한다(커밋 전이라 `git restore`는 14시 변경까지 지운다).

---

## 2026-12-23 14시 15분 임무 2, 수류탄, 실제 녹음 소리, 짧은 안내

- **기준:** `9e3fe4b` + 아래 14시 변경 (커밋 안 된 상태). 넣기 전에 고치신 것이 없는지 확인했다.
- **시킨 말:** 체력 5 / 임무 2를 甘 자 지형으로, 첫 기습은 권총, 뒤에는 자동소총 / 수류탄 1~4 모두 가, 피아 구분 없음, 던지려다 맞으면 확률적으로 자기 칸에 떨어뜨림 / 소리도 그렇게 / 튜토리얼이 줄글이라 이론을 찾아 다듬기
- **커밋:** 안 함

### 새로 넣은 것
| 자리 | 것 |
|---|---|
| `battle/battleClass/stage2.tscn` | 임무 2 |
| `battle/battleScenes/grenade/grenadeClass.gd` | 떨어진 F-1. 내 차례가 끝나면 그 칸의 모두에게 2 |
| `battle/battleScenes/effects/blast1~6.png` | 폭발 |
| `events/battleEventClass/event_ambush.gd` | 측면 기습. `victims`에 아군이 있으면 쏨. `blockers`를 모두 지키면 못 쏨 |
| `events/battleTriggerClass/` | `trigger_ambushed`, `trigger_enemyPlan`, `trigger_grenadeNear`, `trigger_alliesLeft` |
| `assets/sounds/` | 녹음으로 만든 24개. 출처는 [soundSources.md](soundSources.md) |

### 지운 것
`assets/sounds/`의 합성 소리 `cannon` `fall` `hit` `key` `miss` `shot` `step`(.wav와 .import). `turn`은 덮어씀. `radio`는 아직 합성한 것.

### 고친 것
| 파일 | 무엇을 |
|---|---|
| `campaign/campaign.tscn` | 2장 단추를 `stage2`로(전에는 `testBattle2`). "시험 전투"를 "시험 2장"으로 |
| `vojnikClass.gd` | 역할 `GRENADIER`, 예고 `THROW`, `holds` `grenades` `throwfront`, `tryDrop` `getThrowLayer` `throwGrenade` `showHandGrenade`. 떨굴 확률은 `dropChance`(0.5) |
| `battleManager.gd` | 수류탄 목록, 기습 목록. `rollTurn`의 순서: BTR → 수류탄 폭발 → 방향 잡기 → 기습 → 적 행동 |
| `factionClass.gd` | `planTurn`: 한 턴에 한 명만 던짐, `holds`면 안 다가감 |
| `soundClass.gd` | `shot_1`, `shot_2`처럼 번호가 붙은 것 가운데 하나를 뽑음 |
| `tutorialClass.gd`, `tutorialStepClass.gd` | 한 줄 큰 글씨, 누를 곳에 물결, 화면을 안 막는 `passive`, 이미 할 줄 알면 건너뜀, 가리킬 것이 안 보이면 보이는 자리로 카메라를 옮김 |
| `battleHudClass.gd`, `minimapClass.gd` | 수류탄 경고 한 줄, 배치도의 별표 |
| `faceCameraClass.gd`, `coverGaugeClass.gd`, `subViewportAssembly.gd` | 다른 통로의 눈금이 벽을 뚫고 보이지 않게 |
| `hitEffectClass.gd` | 총소리를 골라 받음 |
| `stage1.tscn`, `testBranch.tscn` | 아군 체력 5, 임무 1 안내를 새로 씀 |

### 확인한 것
- 넣은 뒤의 폴더를 새로 복사해 184항목 통과
- 난이도는 [missions.md](missions.md)의 임무 2 표

### 되돌리는 법
커밋 전이라 `git restore`를 쓰면 14시 변경까지 같이 사라진다. 이 변경만 되돌리려면 Claude에게 말한다(시험 사본에 단계별 기록이 있다. 임시 폴더라 오래 안 간다).

---

## 2026-12-23 14시 임무 1 스테이지, 측면 시험장, 규칙 몇 가지

- **기준:** `9e3fe4b` "1시 커밋". 넣기 전에 그 뒤로 고치신 것이 없는지 확인했다.
- **시킨 말:** "지금까지 확보된 에셋 가지고 게임에 넣어보자 맵도 구현하고" / 자동소총은 연사 연출에 피해 2 / 인디케이터는 제자리에서 희미하게 / "못 쏨"은 사거리를 벗어났다는 말로, 쏘는 사람 위에 / 측면 피해는 2배
- **커밋:** 안 함

### 새로 넣은 것
| 자리 | 것 |
|---|---|
| `battle/battleClass/stage1.tscn` | 임무 1. 6칸 직선, 벽, 뒷문, 등장표, 승패, 안내 문장 |
| `battle/battleClass/testBranch.tscn` | 측면 시험장. 켜자마자 옆에서 쏠 수 있음. BTR 바로 사용, 3턴에 자동소총. **출품 전에 뺀다** |
| `battle/battleScenes/vojnikClass/characters/` | 조장, 갱 A, 갱 B, 우두머리 씬 4개와 그림 12장 |
| `battle/battleScenes/coverClass/factory/` | 드럼통 둘, 배관 씬 3개와 그림 3장 |
| `battle/battleScenes/effects/faceCameraClass.gd` | 종이 그림을 카메라 쪽으로 돌림 |

### 고친 것
| 파일 | 무엇을 | 까닭 |
|---|---|---|
| `campaign/campaign.tscn` | 1장 단추를 `stage1`로. "시험 측면", "시험 전투"(`testBattle`) 단추 둘을 더함 | **출품 전에 시험 단추 둘을 뺀다** |
| `vojnikClass.gd` | `getDamageTo`: 자동소총 2, 엄폐 안 되는 쪽이면 누구든 ×2. `burst` 다시 씀. `whyCannotShoot` 새로. `popText`는 제자리에서 나타났다 사라짐. `fall` | 시키신 규칙 |
| `battleManager.gd` | "못 쏨" → 쏘는 병력 위에 "사거리를 벗어남" 또는 "시야에서 벗어남" | 〃 |
| `battle/visualizer.gd`, `visualCoverClass.gd`, `coverGaugeClass.gd` | 늘 카메라를 봄. 엄폐가 안 되는 쪽에서 보면 병력의 등이 보임 | 90도 갈래에서 옆으로 서서 안 보였음 |
| `camera.gd` | `_ready`에서 자기를 `faceCameraClass`에 알림 | 병력은 다른 viewport라 카메라를 못 찾음 |
| `wallClass.gd` | `door`(뒷문). 멀수록 어둡게가 안 먹던 것을 고침 | 〃 |
| `hitEffectClass.gd` | 체력 칸이 희미하게 나타났다 사라짐 | 시키신 것 |
| `tutorialClass.gd`, `event_showTutorial.gd` | 쏘는 동안 걷힘. 안내가 겹치면 차례로 | 명중 표시를 가렸음 |
| `battle.gd`, `event_endBattle.gd` | "놓친 놈" → "놓친 적" | 속된 말 |
| 벽, 효과 그림의 `.import` | `detect_3d` 끔 | 고도가 압축해서 흐려지는 것을 막음 |

### 확인한 것
- 넣은 뒤의 폴더를 새로 복사해 174항목 통과. 임무 1은 실제 클릭으로 안내를 따라 승리까지, 캠페인에서 시작 → 패배 → 다시 하기 → 나가기
- 임무 1 성공률(방식마다 17판쯤, 오차 큼): 안 옮김 0%, 매 턴 옮김 0%, 초보 흉내 72%와 82%, 잘하면 94%

### 알아 둘 것
- (14시 42분에 해결) 갱 B와 우두머리의 앞 대기 그림이 없어 갱 A의 것으로 때웠다. `thugB_front_idle.png`, `boss_front_idle.png`가 오면 씬의 `idlefront`만 바꾼다.
- 스테이지를 만든 도구는 `stageTool/mkstage.py`. 고도에서 씬을 직접 고치신 뒤에는 다시 돌리지 않는다(덮어쓴다).

### 되돌리는 법
`git restore battle campaign events` 뒤에 위의 새 파일을 지운다.

---

## 2026-12-23 13시 남은 시스템 8단계

- **기준:** `30d37a0` + 아래 10:36, 09시 변경 (커밋 안 된 상태). 넣기 직전에 직접 고치신 것이 없는지 확인했다.
- **시킨 말:** "1-1. 가 … 5-2. 나 / 6-1. 둘 다 아니고, 고르고 내 턴이 끝날 때 / … 8-1. 임시 소리가 품이 많이 안 들면 ㄱ" (8단계를 모두 넣을지 여쭌 것에 대한 답)
- **커밋:** 안 함. **씬 파일은 고치지 않았다.**

### 고친 것 (11개)
| 파일 | 무엇을 | 단계 |
|---|---|---|
| `battle/battle.gd` | 새 함수 `showResult`, `retry` | 4 |
| `battle/battleClass/camera.gd` | `NEAR`(11), `TURNDOT` 상수, `_ready`에서 `near`. `setOrientation`이 "보고 싶은 쪽"(`Rwish`)을 받음. 옛 조건은 주석으로 남김 | 1, 5 |
| `battle/battleClass/subViewportAssembly.gd` | `setCursor`가 `Rwish`를 받아 카메라에 넘김. 휠 두 곳(33, 36줄)이 가는 쪽을 넘김 | 5 |
| `battle/battleScenes/battleInterface/battleHudClass.gd` | `goal`, `say`, `getLine`, `tutorial`, `cover`, BTR 단추(`SUPPORTKEY`, `callSupport`, `refreshSupport`), 단추 소리. `addKey`가 단추를 돌려줌 | 3, 6, 7, 8 |
| `battle/battleScenes/battleInterface/battleInterface.gd` | `makeMinimapWith`에 한 줄. 배치도에 지원 정보를 넘김 | 6 |
| `battle/battleScenes/battleInterface/minimapClass.gd` | `support`, `drawSight`. 고르는 중이면 누른 곳이 BTR 목표가 됨 | 6 |
| `battle/battleScenes/battleManager/battleManager.gd` | `support`. `begin`에서 만들고, `rollTurn` 처음에 `endTurn`(BTR 발사), `finishTurn`에서 `startTurn`. 차례 소리 | 6, 8 |
| `battle/battleScenes/factionClass/factionClass.gd` | 새 함수 `isPlayer` | 5 |
| `battle/battleScenes/vojnikClass/vojnikClass.gd` | 역할 `GUNNER`, 새 함수 `getDamageTo` `burst` `fall`. `shoot` `takeHit` `popText` `fire`를 바꿈("-1" 글자 없앰). 이동 소리 | 2, 5, 8 |
| `battle/visualizer.gd` | 새 함수 `playHit` | 2 |
| `global/Global.gd` | 새 함수 `clearStage`. `stg1~3`을 켬 | 4 |

### 새로 넣은 것
| 자리 | 것 |
|---|---|
| `battle/battleScenes/layerClass/` | `wallClass.gd`, `wallClass.tscn`, `factory/` 그림 4장 |
| `battle/battleScenes/effects/` | `hitEffectClass.gd`, `soundClass.gd`, `whiteFlash.gdshader`, 화염·먼지 그림 6장 |
| `battle/battleScenes/tutorial/` | `tutorialClass.gd`, `tutorialStepClass.gd` |
| `battle/battleScenes/chase/` | `chaseClass.gd` |
| `battle/battleScenes/battleInterface/` | `resultClass.gd`, `hud/`에 `supportKey`와 `chase…` 단추 그림 10장 |
| `battle/battleScenes/battleManager/` | `supportClass.gd` |
| `events/battleEventClass/` | `event_radio`, `event_setGoal`, `event_showTutorial`, `event_endBattle`, `event_enableSupport`, `event_startChase` |
| `events/battleTriggerClass/` | `trigger_coverLow`, `trigger_layerReached` |
| `assets/sounds/` | 합성한 임시 소리 9개 |

스크립트마다 `.uid`, 그림과 소리마다 `.import`가 같이 들어갔다.

### 확인한 것
- 넣은 뒤의 폴더를 새로 복사해 152항목 통과, `testBattle` 승패 끝까지 오류 없음
- `testBattle`을 창으로 띄워 고르기, 사격, 행동 종료를 해 봄. 벽을 안 놓은 스테이지는 전과 같이 보인다.

### 알아 둘 것
- 벽, 튜토리얼, BTR, 추격은 **스테이지에 놓아야** 나온다. `testBattle`에서 바로 달라지는 것은 명중 표시, 소리, 카메라 방향, 옆구리 피해 2다.
- 소리는 들어 보지 못했다.

### 되돌리는 법
고치기 전 파일 11개가 `draft2/before/`에 있다. 그것을 덮어쓰고 위의 새 파일을 지운다. `git restore`를 쓰면 커밋 안 된 10:36 UI까지 같이 사라진다.

---

## 2026-12-23 10:36 전투 UI를 МК-52 조작판으로

- **기준:** `30d37a0` + 아래 09시 변경 (커밋 안 된 상태). 넣기 전에 직접 고치신 것이 없는지 확인했다.
- **시킨 말:** "b로 하는데" / "2번 안으로 하고, 배경을 수호이 항법으로 한 것도 한번 같이 줘봐" ("골라 주시면 B 배치의 UI를 바로 게임에 넣을까요?"에 대한 답)
- **커밋:** 안 함

### 새로 넣은 것
| 파일 | 하는 일 |
|---|---|
| `battle/battleScenes/battleInterface/battleHudClass.gd` (`.uid` 포함) | 조작판. 판과 단추를 놓고, 켜진 숫자를 그림. 자리는 맨 위 상수 |
| `battle/battleScenes/battleInterface/hud/` 그림 10장과 `.import` 10개 | `bar`(아래 바), `map` `mapNav`(배치도 유리 두 가지), `endKey` `cameraKey` `pauseKey`와 눌린 모습 `Down`, `digits`(켜진 숫자의 빛) |

### 고친 것
| 파일 | 무엇을 | 까닭 |
|---|---|---|
| `battle/battle.gd` | `loadBattle`에서 `showTurn` 연결 두 줄을 빼고 `interface.showHud(manager)` 한 줄 넣음. `unloadBattle`에서 연결 끊는 줄 뺌 | 턴 수를 조작판이 직접 읽음 |
| `battle/battleScenes/battleInterface/battleInterface.gd` | `turnLabel`과 `showTurn` 없앰. `hud`와 `showHud` 넣음. `makeMinimapWith`가 `hud.minimapSpot`에 붙임. 09시에 넣은 `mouse_filter` 줄은 필요 없어져 뺌 | 씬의 `level1` `level2` `forMiniMap` `pause`는 **지우지 않고 숨기기만** 한다. 전장 화면은 90 위로 |
| `battle/battleScenes/battleInterface/minimapClass.gd` | 거의 새로 씀. 고리·마름모·선, 빔 숫자, 어긋난 자리 맞추기(`straighten`), 겨눈 적은 깜빡임 | Су-27 항법 화면 방식 |
| `battle/battleClass/subViewportAssembly.gd` | `raycast`의 마우스 위치 한 줄(82) | 전장을 위로 올려도 휠 방향이 맞게 |
| `battle/battleScenes/vojnikClass/coverGaugeClass.gd` | 눈금을 작게, 병력 왼쪽으로, 색을 МК-52 단추 색으로 | 배치도에 가리고 개발용 표시처럼 보였음 |

### 확인한 것
- 넣은 뒤의 폴더를 새로 복사해 시험 87항목 통과, `testBattle`을 이길 때까지·질 때까지 오류 없음
- 창을 띄워 행동 종료, 카메라, Pause, 병력 고르기, 갈래 쪽 적 쏘기를 눌러 봄. 휠 방향 계산 20/20
- 화면: [지금 게임](look/inGameNow.png)

### 알아 둘 것
- 전장만 위로 올라가고 `testBattle`의 배경 그림(`bg`)은 그대로라 병력과 바닥이 어긋나 보인다. 새 벽이 들어가면 없어진다.
- 단추마다 다른 닳음은 행동 종료 글씨에 조금만 있다.
- 배치도 유리를 바꾸려면 `battleHudClass.gd`의 `MAPGLASS`를 `"mapNav"`로.
- UI 그림은 위키미디어의 МК-52 사진(Panther, CC BY-SA 3.0)을 가공한 것이다. `refs/mk52_source.txt`

### 되돌리는 법
`git restore battle` 뒤에 `battleHudClass.gd`, `battleHudClass.gd.uid`, `hud` 폴더를 지운다. 09시 변경도 같이 되돌아간다.

---

## 2026-12-23 09시 턴 수 분리, 미니맵 뒤 클릭 고침

- **기준 커밋:** `30d37a0`
- **시킨 말:** "턴 넘김 버튼에 턴수 표시하지 말고 분리" / "레이어1에 커서 있는 상태에서 레이어5의 엄폐물에 병력 보내려고 누르니까 안가짐"
- **커밋:** 안 함

| 파일 | 무엇을 | 까닭 |
|---|---|---|
| `battle/battleScenes/battleInterface/battleInterface.gd` | 변수 `turnLabel` 추가, `showTurn`이 버튼 글자 대신 조작판 왼쪽 위의 새 글자에 "2턴"처럼 씀 | 턴 수 분리. 버튼은 씬에 적힌 "행동 종료" 그대로 |
| 같은 파일 | `makeMinimapWith`에서 `miniMapPlacement.mouse_filter`를 IGNORE로 | 이 칸이 오른쪽 아래 287×290의 클릭을 모두 막고 있었다. 레이어5의 책상이 그 안에 있다 |
| `battle/battleScenes/battleInterface/minimapClass.gd` | 함수 `_has_point` 추가 | 미니맵도 같은 넓이를 막고 있었다(Claude의 버그). 이제 점 근처 22픽셀에서만 클릭을 받는다 |

- **확인한 것:** 레이어1에서 레이어5 책상의 15지점을 눌러 모두 받음, 병력이 실제로 옮겨 감, 미니맵 점 5개 모두 눌림, 단계별 시험 87항목 통과, 턴 글자는 화면을 찍어 확인
- **되돌리는 법:** `git restore` 뒤에 위 두 파일

---

## 2026-12-23 07:51 미터와 글자 표시 고침

- **기준 커밋:** `0f193b1` + 아래 06:06 변경 (커밋 안 된 상태)
- **까닭:** 그래픽카드를 써도 된다고 하셔서 사본에서 게임을 실제로 켜 찍어 보니, 06:06에 넣은 미터가 제대로 안 보였다. Claude가 만든 코드만 고쳤다.
- **커밋:** 안 함

| 파일 | 무엇을 | 까닭 |
|---|---|---|
| `battle/battleScenes/vojnikClass/coverGaugeClass.gd` | 상수 `BOTTOM` 1.6 추가 (6줄), 미터와 체력 칸의 첫 칸 높이를 0.6에서 `BOTTOM`으로 (25, 27줄) | 맨 아래 칸이 아래쪽 조작판에 묻혔다 |
| 같은 파일 | `addCell`에 `cell.render_priority = 10` (34줄) | 오른쪽 병력의 미터가 책상에 가렸다 |
| `battle/battleScenes/vojnikClass/vojnikClass.gd` | `popText`에 `label.pixel_size = 0.025` (245줄). 이 아래 줄 번호가 1씩 밀림 | "빗나감"이 너무 커서 연달아 뜨면 서로 겹쳤다. `damageIndicator.tscn`은 안 건드림 |

- **확인한 것:** 단계별 시험 87항목 통과, 화면을 찍어 미터·체력 칸·글자가 보이는 것
- **해 봤다가 되돌린 것 (게임에는 안 들어감):** 고른 병력 색을 1보다 크게 해 밝히기. Sprite3D는 색 값을 1에서 잘라서 오히려 아무 색도 안 보였다.
- **초록 판:** 사본에서만 끄고 찍었다. 게임의 `visualLayerClass.tscn`은 그대로다.
- **되돌리는 법:** 위 네 줄만 고치면 된다. `BOTTOM`을 0.6으로, `render_priority`와 `pixel_size` 줄은 지운다.

---

## 2026-12-23 06:06 전투 시스템 1~7단계 넣음

- **기준 커밋:** `0f193b1` (####긴급수혈 전 백업). 넣기 직전에 게임 파일 변경이 없는 것을 확인했다.
- **시킨 말:** "일단 넣되, 앞으로 네가 메인 폴더의 어느 부분을 건드렸는지 철저하게 기록해."
- **커밋:** 안 함
- **크기:** 고친 스크립트 12개(+534줄, −17줄), 새 스크립트 5개
- **원리와 이유:** [draft/README.md](draft/README.md)의 단계별 문서

줄 번호는 넣은 직후 기준이다. 옛 코드를 묶어 두신 `"""` 주석은 모두 그대로 있고, 새 코드는 그 위에 있다.

### 고친 파일
| 파일 | 바꾼 함수 (줄) | 새로 넣은 것 (줄) | 단계 |
|---|---|---|---|
| `battle/battle.gd` | `loadBattle` 21, `unloadBattle` 38, `exitBattle` 51 | | 2, 5, 7 |
| `battle/battleClass/subViewportAssembly.gd` | | 상수 `COVERMASK` `VOJNIKMASK`, 신호 `S_vojnikClicked` `S_coverClicked` `S_nothingClicked`, 함수 `_gui_input` 40, `click` 44, `pick` 57 | 2 |
| `battle/battleScenes/battleInterface/battleInterface.gd` | `clearCutScene` 39, `makeMinimapWith` 51 | 변수 `minimap`, 함수 `showTurn` 23, `clearMinimap` 57 | 3, 5, 7 |
| `battle/battleScenes/battleManager/battleManager.gd` | **1~131줄을 새로 씀** (아래 참고) | | 2~6 |
| `battle/battleScenes/corridorClass/corridorClass.gd` | | `@export enemyExit` | 4 |
| `battle/battleScenes/coverClass/coverClass.gd` | | 변수 `visual`, 함수 `getLayer` 7 | 2 |
| `battle/battleScenes/coverClass/visualCoverClass.gd` | | 함수 `setTint` 9 | 2 |
| `battle/battleScenes/factionClass/factionClass.gd` | `_ready` 12, `checkEmpty` 23 | `@export shootLimits`, 변수 `waiting` `escapedCount`, 함수 `startTurn` 30, `spawnFor` 34, `planTurn` 46, `runTurn` 60 | 4, 5 |
| `battle/battleScenes/layerClass/layerClass.gd` | `_ready` 14 (한 줄 더함) | 상수 `STRAIGHTDOT`, 표 `distances` `firstSteps` `straights`, 함수 `measureDistances` 28, `getEmptyCover` 51 | 1, 4 |
| `battle/battleScenes/vojnikClass/vojnikClass.gd` | `adjustDirection` 62, `settle` 79 | 아래 참고 | 2~6 |
| `battle/visualizer.gd` | | 변수 `front` `back`, 함수 `setTint` 24, `setTextures` 28 | 2, 3 |
| `events/battleEventManagerClass/battleEventManagerClass.gd` | `_process` 34 | 함수 `checkTriggers` 37 | 5 |

**`battleManager.gd`에서 켜져 있다가 꺼진 것** (지우지 않고 132줄부터 주석으로 옮김)
- 함수: `initialize`, `_ready`, `setTurn`, `order_attack`, `order_move`, `removeVojnik`, `unloadAll`, `_process`, `endBattle`
- 변수: `rootBattle`, `battle`, `floor`, `interface`, `factions`, `turn`, `turnIndex`, `vojniks`, `inputManagerScene`, `inputManager`
- 이름은 같지만 내용이 바뀐 것: `rollTurn` 46, `tempDefeatBattle` 128
- 새 함수: `begin` 19, `finish` 31, `getEnemyFactions` 36, `isLocked` 43, `finishTurn` 59, `onVojnikClicked` 74, `onCoverClicked` 85, `orderMove` 91, `orderShoot` 98, `select` 105, `refreshTints` 111

**`vojnikClass.gd`에 새로 넣은 것**
- 인스펙터 값: `role`, `spawnTurn` 1, `maxHp` 2, `fireRange` 2, 그림 `idleback` `idlefront` `shotback` `shotfront` (씬에 이미 지정돼 있던 값이 다시 쓰임)
- 물어보는 함수: `getLayer` 43, `distanceTo` 46, `getFoes` 49, `getNearestFoe` 55, `canMoveTo` 97, `canShoot` 100, `getTargets` 171, `getHitChance` 190, `isCoveredFrom` 195, `isFlanked` 201, `isGaugeGrowing` 207
- 하는 함수: `_ready` 40, `place` 72, `hideAway` 93, `moveTo` 105, `shoot` 116, `takeHit` 127, `leave` 135, `setPlan` 141, `runPlan` 151, `fire` 164, `pickTarget` 178, `updateGauge` 210, `stepTo` 214, `runAway` 220, `startTurn` 229, `showShot` 235, `popText` 241, `wait` 248

### 새 파일
| 파일 | 하는 일 | 단계 |
|---|---|---|
| `battle/battleScenes/vojnikClass/coverGaugeClass.gd` | 엄폐도 미터와 체력 칸 | 6 |
| `battle/battleScenes/battleInterface/minimapClass.gd` | 미니맵 | 7 |
| `events/battleEventClass/event_spawnVojnik.gd` | 이벤트로 병력 등장 | 5 |
| `events/battleTriggerClass/trigger_turnPassed.gd` | 몇 턴을 버티면 | 5 |
| `events/battleTriggerClass/trigger_escaped.gd` | 몇 명을 놓치면 | 5 |

파일마다 `.gd.uid`가 하나씩 있다. `event_spawnVojnik.gd.uid`는 고도가 만들었고 나머지 넷은 Claude가 넣었다. 커밋할 때 같이 넣으면 된다.

### 안 건드린 것
씬(`.tscn`), 리소스, `project.godot`, 그림, `global/`, `cutScene/`, `campaign/`, 카메라(`camera.gd`), 무기·`IVojnik...` 스크립트, `healthInspector`.

**인스펙터에서 직접 하실 일이 그대로 남아 있다:** [5단계](draft/5_spawnResult.md)와 [4단계](draft/4_turn.md) 문서의 "인스펙터에서 할 일".

### 확인한 것 (넣은 뒤의 게임 폴더를 복사해 화면 없이 실행)
- 단계별 시험 7개, 87항목 모두 통과
- 지금 `testBattle` 그대로 이길 때까지, 질 때까지 한 번씩 실행해 새 코드의 오류 없음
- 이기면 전투 화면에 남는다. 승리 이벤트가 `unloadBattle`이라서 그렇고, `event_exitBattle`로 바꾸면 나간다.
- **못 본 것:** 화면에 보이는 모습

### 되돌리는 법
고도를 닫고 프로젝트 폴더에서 한다. **그 뒤에 직접 고치신 것도 같이 사라지니** 먼저 커밋하거나 `git diff`로 확인한다.
- 파일 하나만: `git restore 파일경로`
- 전부: `git restore battle events` 뒤에 위의 새 파일 5개와 `.uid`를 지운다.
