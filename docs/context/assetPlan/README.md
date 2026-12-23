# assetPlan — AI로 게임 그림 만들기

**지금(12/23 10:45): 임무 1 그림 대부분 완성 → [완성본](finalAssets.md) `work\out\final`. 남은 자세 5개는 `work\now\01~05`. UI는 기획 상담 세션에서 배치 확정 중([UI](uiReferences.md)). 보류는 `now\later`(수사 보드, 사건 파일).** 포스터 두 장은 끝남.

**AI 티 빼기:** [deAi.md](deAi.md). 색 + 빛 + 화면 전체 한 격자. 비교판 `work\boards\deAi_compare.png`, 사용자 확인 기다림.

> **12/22 급한 일: 포스터.** [문구](posterCopy.md), [조사](posterResearch.md), [뽑는 문장](posterPrompts.md). **끝남**: 게임 `work\poster\final\kwRow.pdf`, 동아리 `work\ludus\ludusA.pdf`.

| 문서 | 내용 | 언제 보나 |
|---|---|---|
| [firstTest.md](firstTest.md) | 가장 작은 첫 시험(조장 뒷모습 2장) | **지금** |
| [schedule.md](schedule.md) | 이틀 일정, 한도, 막혔을 때, 워터마크 | **지금** |
| [questions.md](questions.md) | 정할 것과 답 기록 | 정할 때 |
| [prompts.md](prompts.md) | 붙여 넣을 문장 | 뽑을 때 |
| [propPrompts.md](propPrompts.md) | 드럼통, 배관, 화염, 먼지, 사건 파일 (첨부 없음, 폰 가능) | PC가 꺼졌을 때 |
| [wallPrompts.md](wallPrompts.md) | 공장 벽, 틀, 바닥, 창문, 통로 | 배경 뽑을 때 |
| [pickingProcess.md](pickingProcess.md) | 고르는 절차, 후처리, 검수표 | 고를 때 |
| [assetList.md](assetList.md) | 필요한 그림, 크기, 순서 | 다음에 뭘 만들지 볼 때 |
| [toolComparison.md](toolComparison.md) | 도구·가격·약관·이 PC 사양 | 도구를 바꿀 때 |
| [characterResearch.md](characterResearch.md) | 인물별 옷·장비 고증과 출처 | 고증이 헷갈릴 때 |
| [designSummary.md](designSummary.md) | 기획 요약, 어긋나는 곳 | 기획이 헷갈릴 때 |

핵심 세 줄
- 이 PC(VRAM 4GB)로는 그림을 만들지 않고, 웹 도구로 뽑아 여기서는 후처리만 한다.
- 지금 병력과 컷신 인물은 옷이 기획과 달라(남색 외투) 전부 교체 대상이다.
- 사용자는 번호만 고르고, 고른 이유를 문장으로 바꾸는 일은 Claude가 한다.

작업 폴더 `work/`: `refs` 첨부할 그림 · `trial01` 뽑은 그림 넣는 곳 · `boards` 고르기 판 · `raw` 고른 원본 · `out` 완성본 · `tools` 후처리 스크립트. 고도와 git이 무시하게 해 두었다(따로 백업).

제한: 그래픽카드 쓰는 작업은 2026-12-24 18:00까지 금지. 설치·결제·계정·업로드는 사용자가 직접 하거나 먼저 묻는다.
