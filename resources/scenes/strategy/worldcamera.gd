extends Camera2D

const shift = 25
##const zoomamt = 0.2
const zoomAmt = 1.01
const minZoom = 0.05
const maxZoom = 3

var mapwidth
var mapheight

# Called when the node enters the scene tree for the first time.
func _ready():
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta):
	var pos : Vector2
	pos.x = 0
	pos.y = 0
	if Input.is_action_pressed("key_left"):
		print("worldcamera moved to left")
		pos.x -= shift
	if Input.is_action_pressed("key_right"):
		print("worldcamera moved to right")
		pos.x += shift
	if Input.is_action_pressed("key_up"):
		print("worldcamera moved to up")
		pos.y -= shift
	if Input.is_action_pressed("key_down"):
		print("worldcamera moved to down")
		pos.y += shift
	
	
	#if Input.is_action_pressed("key_MW_up"):
	#	print("worldcamera zoomed in")
	#	zoom.x += 0.1
	#if Input.is_action_pressed("key_MW_down"):
	#	print("worldcamera zoomed out")
	#	zoom.x += -0.1

	if Input.is_action_just_released("key_MW_up"):
		print("worldcamera zoomed in")
		if zoom.x < 3:
			zoomIn(zoomAmt)
			##changeZoom(1 * zoomAmt)
		else:
			print("Already too zoomed in")
	if Input.is_action_just_released("key_MW_down"):
		print("worldcamera zoomed out")
		if zoom.x > 0.05:
			zoomOut(zoomAmt)
			##changeZoom(0.1 * zoomAmt)
		else:
			print("Already too zoomed out")
			
			
	###position.x += pos.x * delta줌
	##if (pos.x < 0):
		##position.x = 0
	if (pos.x > mapwidth):
		position.x = mapwidth
	else :
		position.x += pos.x
	###position.y += pos.y * delta 
	##if (pos.y < 0):
	##	position.y = 0
	if (pos.y > mapheight):
		position.y = mapheight
	else :
		position.y += pos.y
	force_update_scroll() ###얘 안하면 스크롤 때 마우스 위치 기반으로 움직이는 게 현재 카메라 기준이 아니게 됨. 이걸로 갱신해서 맞춰
	
	print("줌" + str(zoom))
	print("위치" + str(position))

func zoomIn(zoomFactor):
	var actualMousePos = get_global_mouse_position()
	##var viewportMousePos = get_viewport().get_mouse_position()
	var viewportMousePos = DisplayServer.mouse_get_position()
	var screenPos = DisplayServer.window_get_position()
	var prevZoom = zoom
	var newZoom = zoom * zoomFactor
	##var newPos = Vector2i((actualMousePos.x + viewportMousePos.x) * (newZoom.x / prevZoom.x) - viewportMousePos.x, (actualMousePos.y + viewportMousePos.y) * (newZoom.x / prevZoom.x) - viewportMousePos.y)
	var newPos = Vector2((actualMousePos.x + (viewportMousePos.x - screenPos.x)) * (newZoom.x / prevZoom.x) - (viewportMousePos.x - screenPos.x), (actualMousePos.y + (viewportMousePos.y - screenPos.y)) * (newZoom.x / prevZoom.x) - (viewportMousePos.y - screenPos.y))
	position -= newPos
	zoom = newZoom
	force_update_scroll()
	
func zoomOut(zoomFactor):
	var actualMousePos = get_global_mouse_position()
	##var viewportMousePos = get_viewport().get_mouse_position()
	var viewportMousePos = DisplayServer.mouse_get_position()
	var screenPos = DisplayServer.window_get_position()
	var prevZoom = zoom
	var newZoom = zoom / zoomFactor
	##var newPos = Vector2i((actualMousePos.x + viewportMousePos.x) * (newZoom.x / prevZoom.x) - viewportMousePos.x, (actualMousePos.y + viewportMousePos.y) * (newZoom.x / prevZoom.x) - viewportMousePos.y)
	var newPos = Vector2i((actualMousePos.x + (viewportMousePos.x - screenPos.x)) * (newZoom.x / prevZoom.x) - (viewportMousePos.x - screenPos.x), (actualMousePos.y + (viewportMousePos.y - screenPos.y)) * (newZoom.x / prevZoom.x) - (viewportMousePos.y - screenPos.y))
	position -= Vector2(newPos)
	zoom = newZoom
	##force_update_scroll()

func changeZoom(zoomFactor):
	var actualMousePos = get_global_mouse_position()
	var viewportMousePos = get_viewport().get_mouse_position()
	var prevZoom = zoom
	var newZoom = zoom * zoomFactor
	var newPos = Vector2((actualMousePos.x + viewportMousePos.x) * (newZoom.x / prevZoom.x) - viewportMousePos.x, (actualMousePos.y + viewportMousePos.y) * (newZoom.x / prevZoom.x) - viewportMousePos.y)
	position -= newPos
	zoom = newZoom
	##force_update_scroll()
