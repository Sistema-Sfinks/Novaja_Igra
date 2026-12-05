# 설정 저장 (T0-06 결정 · T0-07 가이드)

> 작성 2026-12-05 (Claude). **결정은 임시**: 사용자 지시(중계)로 Q1을 정했고, 사용자 확인 전이다. 되돌리기 쉬운 방향으로 잡았다.

## 1. 결정 (Q1, 임시)
- **설정 창 정의**(`settingOrganization.json`: 항목 종류, 해상도 목록, 기본값)는 **그대로 JSON**.
- **사용자 값 저장**만 `ConfigFile`로 `user://settings.cfg`에 한다.
- 이유: ConfigFile은 `Vector2i`·`bool`·`float`를 타입 그대로 저장한다(문자열 변환 불필요). `user://`는 export 빌드에서도 쓸 수 있다(진단 A2).

## 2. 지금 상태 (코드 확인 결과)
| 항목 | 내용 |
|---|---|
| 저장 | **저장하는 코드가 아예 없다**. `settingFile.json`을 READ_WRITE로 열지만 읽은 텍스트를 쓰지도, 저장하지도 않는다(`settingWindow.gd:51~53`). → 진단 A2는 "export에서 저장 안 됨"이 아니라 "어디에서도 저장 안 됨" |
| 로드 | 기본값만 `settingOrganization.json`에서 읽어 적용한다(`settingWindow.loadSettingList`) |
| 해상도 표현 | 정의 파일은 **인덱스**(`value: 7`), `settingFile.json`은 **[1152, 648]** — 같은 값을 두 방식으로 적음 |
| 음량 | `AudioServer.set_bus_volume_linear(0, value)`, 기본 2, 슬라이더 최대 30 → 선형 2 = +6 dB, 30 = +29.5 dB(클리핑 위험) |
| 책임 위치 | 로드 코드가 설정 **창(UI)** 안에 있다. 창을 열기 전에도 값이 적용돼야 하므로 맞지 않는 위치 |

## 3. 키 목록과 기본값 (rules.md §5에도 기록)
| 섹션 | 키 | 타입 | 기본값 | 비고 |
|---|---|---|---|---|
| display | resolution | Vector2i | (1152, 648) | 인덱스가 아니라 실제 크기로 저장(목록이 바뀌어도 안전) |
| display | fullscreen | bool | false | |
| audio | volume | float | 정할 것 | 0~1 선형으로 바꾸는 것을 추천(지금 0~30 선형). 바꾸면 기본값도 다시 정함 |

## 4. T0-07 가이드 (코드 없이 구조만)
- 로드 순서: ① 정의 JSON 읽기(항목·기본값) → ② `user://settings.cfg`가 있으면 값 덮어쓰기, 없으면 기본값으로 새로 저장 → ③ GraphicManager·AudioManager에 적용 → ④ 설정 창은 **표시만** 한다.
- ①~③은 게임 시작 시 한 번, 설정 창과 무관하게 실행한다. 지금 위치(`settingWindow._ready`)에서 오토로드 쪽으로 옮긴다. Phase 1에서 `Global`을 나눌 때 `Settings` 오토로드가 그 자리다(rules.md §2 "오토로드는 Settings 같은 전역 서비스").
- 저장 시점: 값이 바뀔 때(`Mysignal`)마다 바로 저장하거나, 창을 닫을 때 한 번. 둘 다 되돌리기 쉽다. 바로 저장이 단순하다.
- 해상도 목록에 없는 값이 저장돼 있으면(모니터 변경 등) 기본값으로 되돌린다: `resolution ∈ 목록`인지 검사.
- 끝나면 `res://settingFile.json`은 필요 없다 → 삭제 후보. `Utils.stringToVector2i`도 ConfigFile을 쓰면 필요 없어진다(Q6는 "보류"로 임시 결정됨, T0-07 후 다시 판단).
- 완료 확인: 설정을 바꾸고 재시작 → 유지. `user://` 위치는 Windows에서 `%APPDATA%\Godot\app_userdata\<프로젝트 이름>\`.
