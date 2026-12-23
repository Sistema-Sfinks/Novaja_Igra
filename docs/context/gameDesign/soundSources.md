# 효과음 구하기 (12/23)

합성한 임시 소리는 쓰지 않기로 했다. 아래는 모두 **CC0**(출처 표시도 필요 없음)이다. **14시에 21개를 받아 잘라서 게임에 넣었다.** 자른 방법은 `soundTool/soundBuild.py`, 받은 주소는 `soundTool/list.txt`. BTR과 폭발은 총소리 녹음을 낮추고 겹친 것이다.

| 쓸 곳 | 파일 | 크기 | 어디서 |
|---|---|---|---|
| 권총 사격 | `Bersa/F_41P.wav`, `F_47P.wav` (.380 권총 실제 녹음) | 4.8, 4.4 MB | A |
| 자동소총, BTR | `AK-47/C_27P.wav`, `C_31P.wav` (실제 녹음) | 5.7, 5.1 MB | A |
| 발소리 | `footstep_concrete_000~004.ogg` | 30 KB | B |
| 빗나감 (드럼통에 맞음) | `impact_metal_medium_000~002.ogg` | 19 KB | B |
| 명중, 쓰러짐 | `impact_punch_heavy_000~002.ogg`, `impact_soft_heavy_000~002.ogg` | 52 KB | B |
| 단추, 차례 | `switch_001~003.wav` | 308 KB | C |

- A: [Free Firearms SFX Library](https://github.com/buddingmonkey/FreeFirearmsSFXLibrary) (`Prepared SFX` 폴더)
- B: [Kenney Impact Sounds](https://github.com/Boyquotes/kenney-impact-sounds-for-godot)
- C: [Kenney Interface Sounds](https://github.com/Calinou/kenney-interface-sounds)

**못 찾은 것:** 무전 잡음. AI로 뽑는다면 "Soviet handheld radio squelch, short burst of static, 0.4 seconds, no voice".

이 컴퓨터의 인터넷에서는 kenney.nl, opengameart.org, itch.io가 열리지 않는다. 깃허브는 된다.
