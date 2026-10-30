extends Node3D
class_name coverClass
@export var coverName:String
@export var protectionFactor:distribution = distribution.new({
	"head":0.2,
	"thorax":0.5,
	"stomach":0.5,
	"armR":0.2,
	"armL":0.2,
	"legR":0.6,
	"legL":0.6
})
@export var layer:layerClass
@export var vojnikBack:vojnikClass ##플레이어 시점에서 뒤쪽
@export var vojnikFront:vojnikClass ##그 반대
@export var visual:visualCoverClass

func Cover_activateCoverArea3D()->void:
	visual.activateArea()
	visual.blued()
func Cover_deactivateCoverArea3D()->void:
	visual.deactivateArea()
	visual.unblued()

func unload()->void:
	call_deferred("queue_free")

var on_vojnikEntered:Array[Callable]
func vojnikEnteredBack(Rvojnik:vojnikClass)->void:
	vojnikEntered(Rvojnik, false)
func vojnikEnteredFront(Rvojnik:vojnikClass)->void:
	vojnikEntered(Rvojnik, true)
func vojnikEntered(Rvojnik:vojnikClass, side:bool)->void:
	if (!side):
		vojnikBack = Rvojnik
	else:
		vojnikFront = Rvojnik
	if (layer.vojniks.has(Rvojnik) == false) :
		layer.vojniks.append(Rvojnik)
	if is_instance_valid(Rvojnik) and is_instance_valid(Rvojnik.visual):
		Rvojnik.visual.update_cover_sorting()
	for i in on_vojnikEntered.size():
		on_vojnikEntered[i].call()
		
var on_vojnikExited:Array[Callable]
func vojnikExitedBack()->void:
	vojnikExited(vojnikBack)
func vojnikExitedFront()->void:
	vojnikExited(vojnikFront)
func vojnikExited(Rvojnik:vojnikClass)->void:
	print("vojnik exited")
	for i in on_vojnikExited.size():
		on_vojnikExited[i].call()
	var Svojnik:vojnikClass
	var front:bool = false
	if (Rvojnik == vojnikFront): 
		Svojnik = vojnikFront
		front = true
	elif (Rvojnik == vojnikBack): 
		Svojnik = vojnikBack
		front = false
	else: return
	if (Svojnik.layer != layer):
		layer.vojniks.erase(Svojnik)
	if (front): vojnikFront = null
	else: vojnikBack = null
	
	
var on_vojnikDied:Array[Callable]
func vojnikDiedBack()->void:
	vojnikDied(vojnikBack)
func vojnikDiedFront()->void:
	vojnikDied(vojnikFront)
func vojnikDied(Rvojnik:vojnikClass)->void:
	print("layer's vojnik died")
	for i in on_vojnikDied.size():
		on_vojnikDied[i].call()
	if (Rvojnik == vojnikFront):
		layer.vojniks.erase(Rvojnik)
		vojnikFront = null
	elif (Rvojnik == vojnikBack):
		layer.vojniks.erase(Rvojnik)
		vojnikBack = null
	

func setPosition(Rx:float, Ry:float, Rz:float)->void:
	var temp:Vector3 = Vector3(Rx, Ry, Rz)
	set_position(temp)
