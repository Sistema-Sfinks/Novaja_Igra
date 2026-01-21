extends Control

var anim
var world:Node2D

# Called when the node enters the scene tree for the first time.
func _ready():
	visible = 0
	anim = $AnimationPlayer
	anim.assigned_animation = "provwinpop"


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta):
	###$Label.text = get_parent().provinces[get_parent().selected].provname
	$wholeVBox/headHBox/Label.text = world.provinces[world.selected].provname

func showwindow():
	if (visible == false) :
		visible = 1
		##anim.play("provwinpop")
		anim.play()	
	else: visible = 1	
	
func closewindow():
	##anim.play("provwinpop", -1, 1, true)
	#anim.play_backwards()
	visible = 0
	
func _on_closebutton_pressed():
	closewindow()
	
