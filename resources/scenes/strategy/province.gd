extends Area2D

###지리
var provname = "○보위부"
var provnumber = 0 ###다른 경우에는 상관없는데 null에 0 넣을 때는 그냥 null로 유지돼서 selected로 값 보낼 때 문제 발생함. 그래서 초기값은 null로 둠.

###경제
var provtype = 0 ## 0 - 황무지 1 - 농촌 2 - 도시. 기본값을 일단 황무지로, 그 다음 파일 읽어서 받기
var area = 0 ##면적 
var x
var y
# Called when the node enters the scene tree for the first time.
func _ready():
	$namelabel.visible = 0

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta):
	if (Input.is_action_pressed("key_tab")):
		$namelabel.visible = 1
	else: $namelabel.visible = 0

func setname(name):
	provname = name
	$namelabel.text = '○' + provname

func setnumber(num):
	provnumber = num
	
func setposition(x1, x2, y1, y2):
	x = (x1 + x2) / 2
	y = (y1 + y2) / 2
	$namelabel.position.x = x - 960
	$namelabel.position.y = y - 540

func settex(img):
	var tex = ImageTexture.create_from_image(img)
	$provtexture.texture = tex

##sprite2d에서 감지하기로 함
#func _on_input_event(viewport, event, shape_idx):
	#if (event == InputEventMouseMotion):
	#	visible = 0
	#	if (Input.is_action_just_pressed('mouse_click')):
	#		get_parent().setselected(provnumber)
	
	#if (Input.is_action_just_pressed("key_LM")):
	#	visible = 0
	#	get_parent().setselected(provnumber)
		
	#if (event is InputEventMouseButton && event.pressed):
	#	print('Clicked')
	
	#if event is InputEventMouseButton \
	#and event.button_index == MOUSE_BUTTON_LEFT \
	#and event.is_pressed():
	#	print('Clicked')
	#	get_parent().setselected(provnumber)
