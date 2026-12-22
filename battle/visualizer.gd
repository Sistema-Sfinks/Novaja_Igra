extends Node3D
class_name visualizer
@onready var frontP:AnimationPlayer = $front/AnimationPlayer
@onready var backP:AnimationPlayer = $back/AnimationPlayer
@onready var front:Sprite3D = $front
@onready var back:Sprite3D = $back
@onready var area:Area3D = $"%Area3D"

func setup(Falib:AnimationLibrary, Balib:AnimationLibrary)->void:
	frontP.add_animation_library("",Falib)
	backP.add_animation_library("",Balib)
	
func play(animName:String)->void:
	frontP.play(animName)
	backP.play(animName)
func playOnce(animName:String)->void:
	var prevAnimName:StringName = frontP.current_animation
	frontP.play(animName)
	frontP.queue(prevAnimName)
	backP.play(animName)
	backP.queue(prevAnimName)
	

func setTint(Rcolor:Color)->void:
	front.modulate = Rcolor
	back.modulate = Rcolor

func setTextures(Rback:Texture2D, Rfront:Texture2D)->void:
	back.texture = Rback
	front.texture = Rfront
