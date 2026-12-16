extends Control
class_name vojnikControlArea
var Myvojnik:vojnikClass
var interface:battleInterface
var MyhealthInspector:healthInspector

var _polygon: PackedVector2Array

func setPolygon(points:PackedVector2Array)->void:
	_polygon = points
	queue_redraw()

func _has_point(point:Vector2)->bool:
	if _polygon.size() < 3:
		return false
	#print(point, _polygon) #디버그용
	return Geometry2D.is_point_in_polygon(point, _polygon)

#func _draw()->void:##디버그용
	#if _polygon.size() < 3:
		#return
	#draw_colored_polygon(_polygon, Color(1.0, 0.0, 0.0, 0.451))


func on_mouse_entered()->void: ##풀링을해야하나???
	#if MyhealthInspector == null:
		#MyhealthInspector = interface.showHealthInspecter(Myvojnik)
	#MyhealthInspector.visible = true
	MyhealthInspector = interface.showHealthInspecter(Myvojnik)
func on_mouse_exited()->void:
	#if MyhealthInspector != null:
		#MyhealthInspector.visible = true
	MyhealthInspector.removeSelf()
func _ready()->void:
	mouse_entered.connect(on_mouse_entered)
	mouse_exited.connect(on_mouse_exited)
	
#func _process(delta)->void:
	#queue_redraw() ##디버그용
	
