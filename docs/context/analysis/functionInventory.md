# 함수 인벤토리 (TC-01 · TC-02 초안)

> 작성 2026-12-05 (Claude). 대상 `resources/scenes/**/*.gd` 82개 파일, 함수 307개.
> 방법: 주석을 뺀 `.gd`에서 이름 단어 검색(정의 제외) + `.tscn/.tres/.json`에서 `"이름"` 검색(signal 연결·문자열 호출).
> 한계: 이름이 여러 파일에 있는 함수(`initialize`, `unload`, `action` 등)는 합산이라 부정확하다 → 아래 분류는 호출처를 직접 확인한 결과다.
> 분류는 **제안**이다. "보류/확인"은 사용자 확인이 필요하다(`docs/checkpoints/current.json` questions).

## 1. 삭제 후보 (호출 0건 확인)
| 파일 | 함수 | 비고 |
|---|---|---|
| coverClass.gd | `vojnikEnteredBack/Front`, `vojnikExitedBack/Front`, `vojnikDiedBack/Front` (6개) | 래퍼. 호출처 없음 |
| coverClass.gd | `setPosition` | 유일한 호출처가 `layerClass.adjustCovers`(호출 0) |
| layerClass.gd | `adjustCovers` | "미완성" 주석, 호출 0 |
| layerClass.gd | `initialize` | 호출 0 → B10 원인. **삭제가 아니라 TM-08에서 호출되게 고칠 대상** |
| subViewportAssembly.gd | `setDirectionForward`, `setDirectionBackward`, `getProjectedVector2` | |
| vojnikClass.gd | `init`, `setWeapon` | `battle.init()`은 battleClass 쪽. 데이터화(2-2) 때 `setup(data)`로 대체 |
| visualCoverClass.gd | `change_texture` | 엄폐물 텍스처를 바꾸는 곳 없음 |
| inputManager.gd | `subscribeInputPhysics`, `unsubscribeInput`, `unsubscribeInputPhysics` | inputManager를 InputMap으로 대체할 때 함께 |
| sliderSettingBar.gd | `setMin`, `setStep`, `enableRounded`, `disableRounded` | 우선순위 낮음 |
| eventManager.gd | `appendTrigger`, `eraseTrigger`, `appendPhysicsTrigger`, `erasePhysicsTrigger` | 트리거는 씬에서 `@export`로만 넣음. 오토로드 문제와 함께 결정(질문 Q5) |

## 2. 빈 함수 (TC-09)
`battleClass._process`, `battleManager._ready`, `battleManager._process`, `vojnikClass._process`(주석+pass) · 디버그 print만 있는 `battleInterface._ready`

## 3. 보류 (`# TEMP` 표시 대상, TC-11)
| 대상 | 이유 |
|---|---|
| `vojnikClass.tempThrowGranata` | 수류탄 기능, UI 미연결 |
| `battleManager.tempDefeatBattle`, `event_tmpStg1~3Clr`, `Global.stg1~3` | 부스용 진행도(C6). Phase 3에서 교체 |
| `vojnikBrainClass`, `skillTreeClass` | 빈 껍데기(계획 기능) |
| `Utils.stringToVector2i` | 호출 0이지만 설정 로드(T0-07)에서 해상도 문자열 → Vector2i에 필요할 수 있음(질문 Q6) |

## 4. 통합
| 묶음 | 방향 |
|---|---|
| `layerClass.Layer_(de)activateVojnikArea3DbyFaction`, `Layer_(de)activateCoverArea3D` (4개) | "범위 안 레이어 목록" 1개 → TM-10, 이후 MapGraph |
| `actionMenu.(de)activateVojnikArea3DbyFaction`, `(de)activateCoverArea3D` (4개) | 위 함수의 단순 전달. 같이 정리 |
| `vojnik.Vojnik_(de)activate…`, `cover.Cover_(de)activate…`, `visual.redded/blued/…` | 하이라이트 API 하나(대상, 색)로 |
| `coverClass.vojnikEntered/Exited/Died` | 유닛 위치를 `cover + slot` 하나로 만들면(TC-19~21) 대부분 사라짐 |
| `vojnik.useAp` + `battleManager.order_move`의 `ap - 1 < 0` | AP 검사 두 곳 → Command `canExecute` 하나 |

## 5. 폴더 단위
- `battleScenes/field/` 전체(field, layer, scroll_label, testObject, testObjectContainer): **밖에서 참조 0** — 초기 2D 마진 원근 프로토타입. 삭제 또는 `tests/` 이동(질문 Q4).
- ⚠ `battleClass/testBattle.tscn`, `222testBattle.tscn`, `testBattle2.tscn`은 **캠페인 1·2·3 스테이지가 실제로 쓰는 씬**이다(`campaign.tscn` battlePath). 이름은 테스트지만 본 콘텐츠이므로 삭제·이동 금지, T1에서 이름만 바꾼다.

## 6. 전체 목록 (파일: 함수:줄(호출수))
표기: `+sN` = 씬/JSON 문자열 참조 N, `E` = 빈 본문, `DN` = 같은 이름이 N개 파일에 정의(호출수는 합산)

```
AudioManager.gd: setVolume:6(1)
Global.gd: _ready:27(0 D24), popSceneStack:44(2), pushSceneStack:55(1), loadSceneNode:59(1), loadScene:63(2+s2), startFadeIn:74(1 D2), startFadeOut:77(5 D2), showSettingWindow:80(1), hideSettingWindow:83(1)
globalEffectCanvasLayer.gd: startFadeIn:6(1 D2), startFadeOut:11(5 D2)
GraphicManager.gd: addResolution:9(1), setResolution:16(2), setFullscreen:24(1)
Utils.gd: stringToVector2i:3(0), vector2iToString:20(1)
battle/battle.gd: loadBattle:5(1), unloadBattle:21(1), exitBattle:28(2)
battleClass/battleClass.gd: _ready:12, init:20(2 D2), _process:28(E), removeVojnik:31(3 D3), unload:35(7 D7)
battleClass/subViewportAssembly.gd: _ready:21, flipDirection:28(1), setDirectionForward:31(0), setDirectionBackward:34(0), setCameraDirectionFlipped:37(3), _updateAllVojnikCoverSorting:42(1), adjustDirection:49(2), setManager:52(1), adjustFront:55(4 D2), moveCamera:59(4), moveCameraForward:66(1), moveCameraBackward:72(1), moveCameraActualForward:78(2), moveCameraActualBackward:83(2), initialize:88(4 D5), resetViewportSize:94(3), getProjectedVector2:99(0), setFocusVojnik:102(2), nullFocusVojnik:104(2), bookNullFocus:107(1), _process:115, _physics_process:149, unload:154(7 D7)
battleScenes/spriteOutlineUtils.gd: get_outline_sprite:5(7), get_outline_texture:40(1)
battleScenes/battleInterface/actionMenu.gd: initialize:14(4 D5), activateVojnikArea3DbyFaction:44(2), deactivateVojnikArea3DbyFaction:47(2), activateCoverArea3D:51(2), deactivateCoverArea3D:54(2), freeSelf:58(4 D2), _input:62, mouseRaycast:68(2), _on_attack_button_down:107(+s1), _on_move_button_down:136(+s1)
battleScenes/battleInterface/battleInterface.gd: _ready:16, turnRolledTo:21(1), projectVojnikBoxShape:26(1), disableAllVojniksControlAreas:45(1), bakeVojniksControlAreas:49(2), removeVojnikControlArea:80(1), addVojnikInterface:84(1), selected:92(2 D2), showActionMenu:95(1), showHealthInspecter:109(1), _on_roll_turn_button_button_down:123(+s1), _on_exit_pressed:127(+s1), showEndWindow:132(1)
battleScenes/battleInterface/battlePauseMenu.gd: _on_button_pressed:4(+s1)
battleScenes/battleInterface/healthInspector.gd: setVojnik:15(2 D2), adjustMaxPart:18(1), adjustPart:27(3), initialize:36(4 D5), removeSelf:69(1)
battleScenes/battleInterface/vojnikControlArea.gd: setPolygon:9(1), _has_point:13(엔진), on_mouse_entered:25(1), on_mouse_exited:30(1), _ready:34
battleScenes/battleInterface/vojnikInterfaceButton.gd: setInterface:8(1), setVojnik:11(2 D2), _on_button_down:15(+s1), freeSelf:20(4 D2), updateAP:24(2)
battleScenes/battleManager/battleManager.gd: initialize:17(4 D5), _ready:50(E), setTurn:53(2), rollTurn:61(2), order_attack:69(3), order_move:76(2), removeVojnik:86(3 D3), unloadAll:91(2 D2), _process:101(E), tempDefeatBattle:104(1), endBattle:107(1)
battleScenes/corridorClass/corridorClass.gd: someoneMoves:6(1), unload:10(7 D7)
battleScenes/coverClass/coverClass.gd: Cover_activateCoverArea3D:18(1), Cover_deactivateCoverArea3D:21(1), unload:25(7 D7), vojnikEnteredBack:29(0), vojnikEnteredFront:31(0), vojnikEntered:33(3), vojnikExitedBack:46(0), vojnikExitedFront:48(0), vojnikExited:50(3), vojnikDiedBack:70(0), vojnikDiedFront:72(0), vojnikDied:74(3), setPosition:86(1)
battleScenes/coverClass/visualCoverClass.gd: _ready:14, change_texture:19(0*), activateArea:25(2 D2), deactivateArea:28(4 D2), blued:31(1), unblued:38(1)
battleScenes/damageIndicator/damageIndicator.gd: setText:6(1), startTimer:9(1), _process:12
battleScenes/factionClass/factionClass.gd: checkEmpty:13(2), removeVojnik:17(3 D3), setPlayer:21(1), regenAp:24(2 D2), gainTurn:28(1), endTurn:47(2), unload:50(7 D7)
battleScenes/field/*: (폴더 전체 외부 참조 0)
battleScenes/floorClass/floorClass.gd: unloadAll:7(2 D2)
battleScenes/inputManager/inputManager.gd: subscribeInput:17(3), subscribeInputPhysics:28(0), unsubscribeInput:39(0), unsubscribeInputPhysics:50(0), callArray:61(6), _input:65, _process:70, _physics_process:77
battleScenes/layerClass/layerClass.gd: initialize:19(0*), adjustCovers:29(0), Layer_activateVojnikArea3DbyFaction:37(3), Layer_deactivateVojnikArea3DbyFaction:52(3), Layer_activateCoverArea3D:68(3), Layer_deactivateCoverArea3D:83(3), Layer_someoneMoves:99(1), explosiveDamage:104(1), unload:118(7 D7)
battleScenes/vojnikClass/area_3d.gd: enable:7(2), disable:9(2)
battleScenes/vojnikClass/visualVojnikClass.gd: _ready:21, indicateDamage:27(6 D2), adjustFront:35(4 D2), shakeSelf:42(2), activateArea:48(2 D2), deactivateArea:51(4 D2), set_outline:54(3), change_texture:64(3), set_direction:71(1), update_cover_sorting:80(5), _apply_sorting_offset:104(2), redded:112(1), unredded:115(1), selected:118(2 D2)
battleScenes/vojnikClass/vojnikClass.gd: init:25(0*), Vojnik_activateVojnikArea3DbyFaction:31(1), Vojnik_deactivateVojnikArea3DbyFaction:35(1), _ready:40, shotTemp:47(2), iniialize:52(1), _process:55(E), seekTarget:59(1), updateMyInterFaceAP:66(2), useAp:70(2), gainAp:79(1), regenAp:85(2 D2), indicateDamage:88(6 D2), setDirection:95(2), updatePosition:100(2), setWeapon:104(0), move:108(4), tempThrowGranata:141(0), attack:146(7 D2), counterAttack:172(1), takeDamage:186(4), freeMyInterface:207(1), die:212(3), unload:231(7 D7)
battleScenes/vojnikHPClass/distributionClass.gd: _init:21(엔진)
battleScenes/vojnikHPClass/vojnikHPClass.gd: checkDead:50(1), damagePart:56(2)
battleScenes/weaponClass/weaponClass.gd: attack:10(7 D2)
campaign/campaign.gd: _ready:9, startField:27(1), _enter_tree:34(엔진), chkProgress:37(2)
campaign/campaignButton.gd: activeField:11(1), _on_texture_button_pressed:14(+s1)
campaign/tempresetbutton.gd: _on_pressed:6(+s1)
cutScene/BG.gd: crossFade:3(1)
cutScene/cutSceneClass.gd: _gui_input:11(엔진), _process:21, _ready:25, endCutScene:33(1), setCutScene:37(2), rollCutScene:53(2), setImage:60(4 D2)
cutScene/cutSceneImageClass/cutSceneImageClass.gd: setImage:6(4 D2), setOrientation:14(1), popUp:23(2), retract:39(2)
cutScene/textBoxClass/textBoxClass.gd: _ready:9, showFullLine:14(1), playLine:18(1), setBox:27(2), hideSelf:36(5 D3)
effects/screen/fadeIn·fadeOut.gd: startFadeUntil:8(2 D2), _process:13
eventClass/*.gd (15개): action (다형 호출), eventClass.delete:7(2 D2)
eventManager/eventManager.gd: appendTrigger:7(0), eraseTrigger:9(0), appendPhysicsTrigger:12(0), erasePhysicsTrigger:14(0), _physics_process:17, _process:22
mainMenu/mainMenuButton.gd, mainMenuSmallButton.gd: _ready
settingWindow/checkSettingBar.gd: _ready:9, setState:13(1), setEnable:16(1), setDisable:18(1), noticeChanged:21(3 D2)
settingWindow/dataViewerSettingBar.gd: _ready:8, setValueLabel:11(2)
settingWindow/dropdownSettingBar.gd: _ready:11, reloadItems:16(1), addItem:22(1), noticeSelected:27(1)
settingWindow/settingWindow.gd: _ready:11, loadSettingList:23(1), showSelf:64(2 D2), hideSelf:66(5 D3)
settingWindow/sliderSettingBar.gd: _ready:9, setMin:13(0), setMax:16(1), setStep:19(0), enableRounded:22(0), disableRounded:25(0), setValue:28(1), _noticeChanged:32(1), noticeChanged:35(3 D2)
startScreen/startScreen.gd: _ready:3
triggerClass/*.gd: check·trigger (다형 호출), triggerClass.do:14(2), triggerClass.delete:20(2 D2)
```
`0*` = 이름 합산으로는 호출이 있지만, 이 클래스의 함수를 부르는 곳은 0건임을 직접 확인.
