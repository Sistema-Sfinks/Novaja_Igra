extends Control
@export var speakerName:Label
@export var line:Label
@export var portrait:TextureRect
var endPlay = false

var lineToDisplay:String

func _ready():
	speakerName.text = ""
	line.text = ""
	portrait.texture = null

func showFullLine():
	endPlay = true
	line.text = lineToDisplay

func playLine():
	endPlay = false
	for i in range(0, lineToDisplay.length() + 1, 1):
		if (endPlay):
			break
		line.text = lineToDisplay.left(i)
		await get_tree().create_timer(0.05).timeout
	endPlay = true
		
func setBox(Rname:String, Rline:String, Rportrait:Texture):
	endPlay = false
	visible = true
	speakerName.text = Rname
	lineToDisplay = Rline
	line.text = ""
	portrait.texture = Rportrait
	playLine()

func hideSelf():
	visible = false
	
