# Claude가 게임 폴더에서 건드린 것

12/23부터 `docs/` 밖의 파일을 바꿀 때마다 여기에 적는다. 새 기록이 위로 간다. 여기 없는 변경은 Claude가 한 것이 아니다.

적는 것: 때, 기준 커밋, 시킨 말, 파일마다 무엇을, 지운 것, 확인한 것, 되돌리는 법.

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
