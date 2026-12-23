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
	var paper:StyleBoxFlat = StyleBoxFlat.new() ##꾸밈 없는 검은 띠
	paper.bg_color = Color(0.02, 0.02, 0.02, 0.86)
	$backPanel.add_theme_stylebox_override("panel", paper)
	$HBoxContainer.offset_top = 30
	$HBoxContainer.offset_bottom = -24
	speakerName.add_theme_color_override("font_color", vojnikCardsClass.EDGE)
	speakerName.add_theme_font_size_override("font_size", 25)
	line.add_theme_font_size_override("font_size", 28)
	line.add_theme_color_override("font_color", battleHudClass.INK)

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
	speakerName.visible = Rname != "" ##보고처럼 말하는 사람이 없으면 그 줄도 비우지 않음
	lineToDisplay = Rline
	line.text = ""
	portrait.texture = Rportrait
	playLine()

func hideSelf():
	visible = false
	
