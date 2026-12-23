# 이어서 할 것 (12/24 08:07, 전원 끄기 전)

**거의 최종판:** `testExport/militsiya_final_1224.zip`, `testExport/1224/`. 게임 폴더와 같은 내용. 커밋은 안 됨.

## 하던 일: 수송기 안의 공군 2~3명
- 그림은 다 뽑음: `assetPlan/work/raw/airman_*.png` 여섯 장, 따낸 것은 `work/out/airman_*.png`.
- 남은 것: `out/chars/`에 넣고 `final.py chars` → `characters/`로 복사 → `mkstage.py`의 인물 목록에 `airman` 추가(uid 하나 새로) → 화물칸(V3 "F")의 guard1, guard3과 추격의 rifle1, rifle2를 airman으로 → 승률 재기(보통 65% 안팎 유지) → 전체 시험.

## 답을 기다리는 것
- **하단 바 바로 위의 글: 사용자가 "나중에 시간 있을 때 얘기해줘"라고 함. 다음에 켜면 먼저 꺼낼 것.** 지금은 `battleHudClass.showSpeech = false`로 숨김. 후보는 왼쪽 위 목표로 옮겨 `~하시오`로 쓰기.
- 음악 Insistent.ogg, assault.ogg 내려받기 허락.

## 도구 (임시 폴더가 지워졌을 때)
`stageTool/work/`에 시험(`zz_*`), `all.sh`, `ship.sh`, `put.py`, `uids.txt`를 복사해 둠. 시험 사본은 게임 폴더를 복사해서 다시 만들면 됨.

## 못 한 것
아군이 쓰러지는 그림, 엄폐물과 적 종류 늘리기, 맵 기믹. 안드로이드는 베타 4(07:38)가 마지막.
