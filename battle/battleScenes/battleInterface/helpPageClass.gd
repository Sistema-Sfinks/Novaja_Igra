extends Control
class_name helpPageClass ##도움말 한 장. "하려는 일"로 찾아 읽게, 왼쪽은 할 일이고 오른쪽은 방법

const PEOPLE:String = "res://battle/battleScenes/vojnikClass/characters/"
const FACE:Rect2 = Rect2(118, 246, 288, 288) ##인물 그림에서 윗몸
const WIDEFACE:Rect2 = Rect2(40, 246, 356, 356) ##던지는 팔까지
const INK:Color = Color(0.95, 0.97, 0.93)
const SOFT:Color = Color8(168, 166, 156)
const TEXTSIZE:int = 21
const ROW:float = 31
const PICTURE:float = 92
const NAMEWIDTH:float = 112 ##"할 일" 칸의 폭

const ORDERS:Array = [["병력 선택", "병력이나 카드를 누른다"], ["이동", "푸른 엄폐물을 누른다. 한 칸"], ["사격", "붉은 적을 누른다. 반드시 맞는다"], ["앞뒤 이동", "휠. 커서가 가리키는 통로로 간다"], ["뒤로 돌기", "마우스 오른쪽 단추"], ["칸 보기", "배치도의 칸을 누른다"]]
const RULES:Array = ["한 턴에 이동이나 사격 중 하나만 한다", "엄폐도 1마다 피격률이 20% 낮다", "측면과 후방은 엄폐도가 없다. 피해 2배", "새 엄폐물에서 2턴 오르고 그 뒤 내린다", "사격하면 엄폐도가 1 내린다", "명중당한 적은 그 턴에 행동하지 못한다"]
const POSES:Array = [["thugA_front_shot", 0, "사격"], ["thugB_front_idle", 9, "전진"], ["thugA_front_throw", 0, "투척"], ["thugB_back_idle", 0, "도주"], ["boss_front_idle", 0, "대기"]] ##그림, 기울기(도), 말

func _draw()->void:
	var half:float = size.x / 2 + 8
	for i in ORDERS.size():
		write(Vector2(0, 24 + ROW * i), ORDERS[i][0], SOFT)
		write(Vector2(NAMEWIDTH, 24 + ROW * i), ORDERS[i][1], INK)
	for i in RULES.size():
		write(Vector2(half, 24 + ROW * i), RULES[i], INK)
	var top:float = 24 + ROW * ORDERS.size() + 18
	write(Vector2(0, top), "적의 자세는 다음 턴의 행동이다", SOFT)
	var step:float = size.x / POSES.size()
	for i in POSES.size():
		var spot:Vector2 = Vector2(step * i, top + 14)
		drawPerson(spot, POSES[i][0], POSES[i][1])
		write(spot + Vector2(PICTURE + 10, PICTURE / 2 + 8), POSES[i][2], INK)

func write(Rspot:Vector2, Rtext:String, Rcolor:Color)->void:
	draw_string(battleHudClass.HANGUL, Rspot, Rtext, HORIZONTAL_ALIGNMENT_LEFT, -1, TEXTSIZE, Rcolor)

func drawPerson(Rspot:Vector2, Rname:String, Rtilt:float)->void:
	var foot:Vector2 = Rspot + Vector2(PICTURE / 2, PICTURE)
	draw_set_transform(foot, deg_to_rad(Rtilt))
	draw_texture_rect_region(load(PEOPLE + Rname + ".png"), Rect2(-PICTURE / 2, -PICTURE, PICTURE, PICTURE), WIDEFACE if Rname.ends_with("throw") else FACE)
	draw_set_transform(Vector2.ZERO)
