# 주석 처리된 코드 위치 (TC-07 · TC-08)

> 작성 2026-12-05 (Claude). 주석 줄 중 코드처럼 생긴 것(`var`, `func`, `if`, 대입, 호출 등)을 자동으로 찾고, 의심 줄은 직접 확인했다.
> structureCleanup의 "76줄"과 다른 이유: 측정 방식이 다르다(이번 것은 `##`로 시작하는 코드도 포함).
> 삭제는 사용자가 한다. 아래 **남길 것**만 빼고 지우면 된다(어차피 git 기록에 남는다).

## 남길 것 (의도적인 참고용, 삭제 금지)
| 위치 | 이유 | 언제 정리 |
|---|---|---|
| `vojnikClass.gd:152` | B1 이전의 원래 명중식. 2-7에서 명중 공식을 확정할 때 참고 | 2-7 이후 |
| `layerClass.gd:103, 108` | 폭발 중심·거리 버전("일단 보류"). 2-7 폭발 공식 `amt(d)`와 같은 방향 | 2-7 이후 |
| `visualVojnikClass.gd:81-82` | 꺼 둔 null 가드. 초기화 순서 문제 때문에 끈 것("맨처음에 조건문 안으로 안 들어가짐") | TC-14(3단계 초기화) 후 **복원** 검토 |
| `Global.gd:68-72` | `toField` 참고용("참조하려고 살려놈"). 같은 내용이 `campaign.startField`에 이미 있음 | TC-14 후 삭제 |

## 전체 목록 (파일 (줄 수): 줄 번호)
TC-07 = `battleClass/`·`battleScenes/` · TC-08 = 나머지. `battleScenes/field/`는 Q4(tests/로 이동, 임시 결정)에 따라 옮길 것이므로 건너뛰어도 된다.

- Global.gd (6): 36, 53, 68, 70-72
- battleClass/battleClass.gd (4): 13, 15-17
- battleClass/subViewportAssembly.gd (5): 5-6, 46, 92, 97
- battleScenes/battleInterface/actionMenu.gd (7): 39, 90, 103, 112, 114, 152-153
- battleScenes/battleInterface/battleInterface.gd (7): 17, 19, 97, 105, 111, 118, 128
- battleScenes/battleInterface/healthInspector.gd (1): 67
- battleScenes/battleInterface/vojnikControlArea.gd (12): 16, 19-22, 26-28, 31-32, 38-39
- battleScenes/battleInterface/vojnikInterfaceButton.gd (1): 27
- battleScenes/battleManager/battleManager.gd (4): 34, 74-75, 77
- battleScenes/corridorClass/corridorClass.gd (1): 3
- battleScenes/field/field.gd (4): 17-18, 29, 31
- battleScenes/field/testObject.gd (5): 4-5, 8-10
- battleScenes/field/testObjectContainer.gd (1): 17
- battleScenes/floorClass/floorClass.gd (1): 5
- battleScenes/layerClass/layerClass.gd (10): 6-7, 12, 14-17, 31, 103, 108
- battleScenes/skillTreeClass.gd (1): 5
- battleScenes/vojnikClass/area_3d.gd (1): 3
- battleScenes/vojnikClass/visualVojnikClass.gd (2): 81-82
- battleScenes/vojnikClass/vojnikClass.gd (3): 56, 125, 152
- battleScenes/vojnikHPClass/distributionClass.gd (1): 13
- campaign/campaign.gd (10): 10, 15-20, 23, 25, 28
- campaign/campaignButton.gd (3): 9-10, 15
- cutScene/BG.gd (4): 6-8, 20
- cutScene/cutSceneClass.gd (3): 7, 30, 45
- cutScene/cutSceneImageClass/cutSceneImageClass.gd (5): 10, 15, 17, 30-31
- effects/screen/fadeIn/fadeIn.gd (1): 14
- effects/screen/fadeOut/fadeOut.gd (1): 14
- settingWindow/dataViewerSettingBar.gd (1): 13
- settingWindow/settingWindow.gd (3): 15, 59-60
- triggerClass/triggerClass.gd (1): 11
- triggerClass/trigger_AND.gd (1): 12
- triggerClass/trigger_OR.gd (1): 12
- triggerClass/trigger_enemyEliminated.gd (1): 15
- triggerClass/trigger_friendlyEliminated.gd (1): 14
총 113줄(문서 주석 1줄 오탐 제외)
