# 3. 도구 비교

> 확인 날짜 **2026-12-22**. "공식"은 회사 페이지를 직접 열어 읽음, "검색"은 검색 결과 요약만 봄.
> 품질 비교는 **측정하지 않았다.** 첫 시험에서 확인한다.

## 결론
1. **그림 생성: 제미나이 앱의 Nano Banana 3.** 투명 배경, 참고 그림, 부분 수정이 다 된다.
2. **한도에 걸리면: ChatGPT Images 2.6**으로 이어 간다. 여기도 투명 배경과 부분 수정이 된다.
3. **급할 때: Gemini API**(쓴 만큼 냄). 1K 한 장 약 0.034달러. 만 18세 이상만 쓸 수 있다.
4. **이 PC에서는 그림을 만들지 않는다.** 배경 제거·크기 맞추기 같은 후처리만 한다.

> **같은 날 고침:** 이틀 마감에 맞춘 무료 한도(Flow 20 + 400장, 검색 25장), 한국의 보이는 워터마크, 계정 2개 문제는 [schedule.md](schedule.md)에 있다. 워터마크 때문에 화면을 꽉 채우는 그림은 ChatGPT를 먼저 쓴다.

## 이 PC로 로컬 생성이 되나 → 권하지 않음
| 항목 | 값 |
|---|---|
| 그래픽카드 | RTX 3050 Ti Laptop, **VRAM 4GB** |
| CPU / RAM | Ryzen 5 5600H / 31GB |
| C: 여유 | **약 20GB** |

| 모델 | 필요한 것 | 판단 |
|---|---|---|
| FLUX.2 klein 4B | 공식 안내 VRAM 약 13GB | 4GB로는 크게 모자람 |
| Qwen-Image-Edit-2511 | 4비트로 줄여도 파일만 약 12GB(검색) | 디스크·VRAM 모두 모자람. 4GB에서 돌렸다는 글이 하나 있으나 확인 못 함 |
| Qwen-Image-2.1 (7B) | 투명 배경·참고 그림 10장 지원 | 라이선스가 **연구·평가용, 상업 이용 금지** |

12/17에 권했던 "실루엣을 글로 바꾸지 말고 그림째 편집 모델에 넣기"는 그대로 유효하다. 돌리는 곳만 로컬에서 웹으로 바뀐다. 캐릭터 LoRA 학습도 이 PC로는 어렵다고 본다 [추측].

## 웹 도구
| | 제미나이 앱 | Gemini API | ChatGPT | PixelLab |
|---|---|---|---|---|
| 모델 | Nano Banana 3 (12/8 출시) | `gemini-nano-banana-3` | Images 2.6 | 자체(픽셀 아트 전용) |
| 투명 배경 | 됨 | 됨(`background: transparent`) | 됨 | 확인 안 함 |
| 참고 그림 | 됨. 그림체를 저장해 `@이름`으로 부름 | 최대 14장 | 됨. 참고 사진 저장 | 확인 안 함 |
| 한 번에 | 4장 (Pro·Ultra 10장) | 호출당 과금 | 확인 안 함 | — |
| 가격 | 무료 / Plus 월 7,500원 / Ultra 월 119,000원~ (Pro 금액은 페이지에서 못 읽음) | 1K 0.0336, 2K 0.0504, 4K 0.113달러. 배치는 절반. 무료 구간 없음 | 무료 / 유료(금액 확인 안 함) | 무료 40장 체험, 월 12 / 24 / 50달러 |
| 한도 | 장수 비공개. 5시간마다 회복 + 주간 한도. Plus 2배, Pro 4배 | 돈 낸 만큼 | 장수 비공개. 앱에 표시된 시각에 회복 | 월 2,000 / 5,000 / 10,000회 |
| 나이 | **18세 이상** | **18세 이상** | 13세 이상, 18세 미만은 보호자 허락 | 확인 안 함 |
| 결과물 권리 | 구글이 소유권을 주장하지 않음 | 같음 | 사용자에게 넘김 | 상업 이용 가능(AI 학습용은 제외) |
| 표시 | 보이지 않는 SynthID + **한국은 보이는 워터마크 자동**(Ultra만 끔) | SynthID. 보이는 것은 확인 못 함 | 보이지 않는 SynthID·C2PA(검색) | — |

- 나이: 구글 도움말에는 유료 요금제가 "대부분 나라에서 13세 이상"이라고 나오지만, 한국 요금제 페이지와 Nano Banana 3 발표 글은 18세 이상이다. 쓰는 계정이 조건에 맞는지 먼저 확인한다.
- 구글 약관은 "AI가 만든 것을 사람이 만든 것으로 오해하게 하는 것"을 금지한다. 부스나 크레딧에 **AI 사용을 밝힌다.**
- Steam에 낼 경우: 게임에 들어가는 AI 그림은 설문에 적어야 한다(개발 중 미리 만든 것도 포함).

## 종류별로 맞는 도구
| 종류 | 도구 | 이유 |
|---|---|---|
| 병력 | Nano Banana 3, **한 장씩** | 여러 자세를 한 장에 뽑으면 크기와 위치가 흔들린다 |
| 엄폐물·아이콘·탈것 | 같음 | 투명 배경이 바로 나온다 |
| 회랑 배경 | 같음(2K) | 역방향은 정방향 그림을 넣고 "돌아본 모습"으로 |
| 컷신 인물 | 같음 | 병력과 같은 기준표를 쓴다 |
| 총구 화염·폭발 | 같음, 또는 고도 파티클 | 반투명은 후처리에서 손이 간다 |
| UI 틀 | 고도 StyleBox + 질감 한 장 | 글자가 깨지지 않는다 |
| 픽셀 아트를 고를 때만 | PixelLab 무료 체험 | 최대 크기 200~512 px |
| 배경 제거가 덜 됐을 때 | rembg(MIT, 검색) CPU로 | 설치가 필요하니 쓰기 전에 묻는다. RMBG-2.0은 상업 이용 금지라 피한다 |

## 비용 어림 (API로만 뽑을 때)
한 장을 얻는 데 5번 뽑는다고 가정, 1K 기준.

| 범위 | 완성 장수 | 비용 |
|---|---|---|
| 첫 시험(생성 약 30번) | 2 | 약 1달러 |
| 임무 1 | 40 | 약 7달러 |
| 전체, 자세 2개 | 90 | 약 15달러 |
| 전체, 부드러운 프레임 애니메이션 | 약 450 | 약 76달러 |

## 확인하지 못한 것
- 제미나이·ChatGPT에서 하루 몇 장이 되는지(회사가 숫자를 공개하지 않음)
- Midjourney, Adobe Firefly의 현재 조건(공식 페이지를 직접 읽지 않음). 위 도구로 충분해 보여 뺐다.

## 출처 (모두 2026-12-22 확인)
- 구글: [앱 한도](https://support.google.com/gemini/answer/16275805?hl=en) · [한국 요금제](https://gemini.google/kr/subscriptions/?hl=ko) · [Nano Banana 3 발표](https://blog.google/innovation-and-ai/products/gemini-app/nano-banana-3-gemini-app/) · [API 가격](https://ai.google.dev/gemini-api/docs/pricing) · [API 이미지 문서](https://ai.google.dev/gemini-api/docs/image-generation) · [API 약관](https://ai.google.dev/gemini-api/terms) · [서비스 약관](https://policies.google.com/terms?hl=ko)
- OpenAI: [Images in ChatGPT](https://help.openai.com/en/articles/11084440-images-in-chatgpt) · [이용약관](https://openai.com/ko-KR/policies/row-terms-of-use/)
- 모델: [FLUX.2 klein 4B](https://huggingface.co/black-forest-labs/FLUX.2-klein-4B) · [Qwen-Image-Edit-2511](https://huggingface.co/Qwen/Qwen-Image-Edit-2511) · [Qwen-Image-2.1 라이선스](https://huggingface.co/Qwen/Qwen-Image-2.1/blob/main/LICENSE)
- 기타: [PixelLab](https://www.pixellab.ai/) · [Steam 콘텐츠 설문](https://partner.steamgames.com/doc/gettingstarted/contentsurvey) · [스프라이트 제작 후기(개인 블로그)](https://ilikekillnerds.com/2026/12/09/nano-banana-3-game-sprites-guide/) · [rembg(검색)](https://pypi.org/project/rembg/2.0.74/)
