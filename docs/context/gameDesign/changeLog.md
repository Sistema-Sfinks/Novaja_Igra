# Claude가 게임 폴더에서 건드린 것

12/23부터 `docs/` 밖의 파일을 바꿀 때마다 여기에 적는다. 새 기록이 위로 간다. 여기 없는 변경은 Claude가 한 것이 아니다.

적는 것: 때, 기준 커밋, 시킨 말, 파일마다 무엇을, 지운 것, 확인한 것, 되돌리는 법.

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
