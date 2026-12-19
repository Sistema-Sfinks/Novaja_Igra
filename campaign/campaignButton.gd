extends Control

@export_multiline("monospace", "no_wrap") var stageName:String = "캠페인버튼플레이스홀더"
@export var battlePack:PackedScene

func _ready()->void:
	$"%TextureButton".pressed.connect(activeField)
	$"%Label".text = stageName

#func activeStrategy():
	#campaign.startStrategy(myCampaignNumber)
func activeField()->void:
	Global.startBattle(battlePack.instantiate())
