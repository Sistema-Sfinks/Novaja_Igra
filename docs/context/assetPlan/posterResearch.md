# 포스터, 어떻게 만드는 게 좋은가

> 2026-12-22. **[확인]** = 원문이나 그림을 직접 봄, **[요약]** = 검색 요약으로만 봄, **[판단]** = 내 의견.
> 비교판: `work\boards\posterAB.png`. 뽑는 문장: [posterPrompts.md](posterPrompts.md)

## 결론
1. 그림은 큰 덩어리 하나, 글은 **제목 + 한 줄 + 장르**만. 줄거리와 조작법은 안 넣는다.
2. 방식은 **B(소련 영화 포스터식)**를 권한다. 이미 뽑은 조장 그림만 쓰므로 AI 한도를 안 쓴다.
3. 조장 고쳐 뽑기가 끝나면 그림만 바꿔 다시 돌린다. 포스터 때문에 순서를 바꿀 필요가 없다.

## 부스 포스터가 하는 일
- 관람객은 몇 미터 밖에서 몇 초 만에 고른다. 순서는 **배너(게임 이름, 한 줄, 대표 그림) → 움직이는 화면 → 직접 해 보는 자리** [확인: Bugnet]
- 돈이 없으면 배경막과 세우는 배너 두 가지부터. 화면 한 대는 바깥을 향하게 [확인: Kitfox]
- QR은 연결할 곳이 있을 때만 [판단]. 게임 화면 사진도 옆에 실물 화면이 있으니 뺀다 [판단]

## 글자 크기
| 보는 거리 | 최소 글자 | 지금 시안(A3) |
|---|---|---|
| 7.5 m | 160pt | 제목 글자 높이 A 44 mm, B 59 mm (160pt 대문자는 약 40 mm) |
| 1.5 m | 32pt | 첫 줄 46pt, 둘째 줄 30pt |
| 0.7 m | 16pt | AI 안내 12pt (가까이서만 읽음) |

기준은 워싱턴대 포스터 안내(ScienceBuddies 표) [확인]. 간판 쪽 어림은 3 m마다 글자 높이 25 mm [요약].

## 그림
- 주인공 하나가 흐리게 해도 남아야 한다(실눈 검사). 흑백 축소판으로 대비를 본다. 제목 자리는 처음부터 구도에 넣는다 [요약]
- 검사 결과 [확인]: A는 흐리면 인물이 어둠에 묻히고, B는 제목과 인물이 둘 다 남는다.

## 진짜 소련 영화 포스터에서 본 것 [확인: AntikBar 판매 목록 그림]
기획서 참고작이 소련 범죄극이라 게임 내용과 맞다.
- 색이 3~4가지다. 검정·빨강·크림이 많다. 「Огарева, 6」(내무부 수사물)은 회색·검정·빨강이다.
- 사람이나 물건 하나가 크고, 나머지는 작게 곁들인다. 「Инспектор уголовного розыска」(1972)는 큰 얼굴 위에 총 든 남자가 작게 있다.
- 제목은 투박한 덩어리 글자다. 가운데 정렬이 드물고 왼쪽에 붙거나 기울어진다.
- 크기는 약 55×87 cm. A열보다 조금 길쭉하다.
- 특정 포스터의 그림이나 글자를 베끼지 않고 방식만 가져왔다. B의 제목 글자는 도형으로 직접 그렸다.

## 인쇄
- 해상도: A3는 150~300dpi, A2·A1은 200~300dpi 권장 [확인: HP]. 시안은 A3 300dpi이고, 점무늬가 칸으로 되어 있어 A2로 키워도 흐려지지 않고 칸만 커진다 [판단]
- 인쇄소: 사방 3 mm 여유, 글자는 가장자리에서 5 mm 이상, CMYK 여부 확인 [요약]. 지금 글자는 19 mm 안쪽이다. **3 mm 여유는 아직 안 넣었다.** 인쇄소에 맡기면 넣는다.
- 학교 프린터는 가장자리까지 못 찍는 경우가 많다. 흰 테가 생기면 크림색 바탕인 B가 덜 어색하다 [판단]
- A는 거의 검은 그림이라 인쇄하면 더 어두워질 수 있다. 어느 쪽이든 A4로 한 장 먼저 찍어 본다 [판단]

- 출력: 플로터와 일반 프린터 둘 다, 여백은 출력하는 사람이 조정(12/22 사용자). `work\poster\final\*.pdf`는 글자가 벡터 윤곽선이라 A4~A1 어디로 뽑아도 글자가 안 깨지고 글꼴도 필요 없다. 그림은 도트라 커지면 칸만 커진다.

## 확인 못 한 것
- 부스 크기, 제출 규격, 출력 방법(학교 프린터/인쇄소)
- 1980년대 소련 포스터 글자·색에 관한 전문 자료. 위 내용은 실제 포스터 11점을 보고 적은 것이다.

## 출처
[Bugnet 부스 준비](https://bugnet.io/blog/how-to-prepare-for-a-convention-booth) · [Kitfox 부스 디자인](https://medium.com/kitfox-games/game-conventions-as-an-indie-a-booth-design-guide-e1d82f560608) · [워싱턴대 글자 크기](https://knightadrc.wustl.edu/professionals-clinicians/poster-printing/fonts-posters/) · [HP 해상도](https://largeformat.hp.com/uk/blog/what-is-the-best-image-resolution-for-printing-posters) · [AntikBar 소련 포스터](https://antikbar.co.uk/search?q=soviet+film+poster+detective+police&type=product) · [간판 글자 크기](https://www.thesignshed.co.uk/pages/viewing-distances) · [도련 안내](https://docs.channel.io/coreverguide/ko/categories/%EC%9D%B8%EC%87%84-%EA%B0%80%EC%9D%B4%EB%93%9C-4f2aadba) · [대표 그림 원칙](https://creativepool.com/teammlcstudio/news/how-to-create-great-video-game-key-art-and-earn-more-game-wishlists--expert-tips-and-examples.31286)
