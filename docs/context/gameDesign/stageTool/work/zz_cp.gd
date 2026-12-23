extends "res://zz_base.gd"
func _ready():
	Global.stg1 = false; Global.stg2 = false; var c = load("res://campaign/campaign.tscn").instantiate(); add_child(c); await frames(3); var b = {}; for n in ["campaignButton","campaignButton2","campaignButton3","testBranchButton","testStage2Button","testStage3Button"]: b[n] = c.find_child(n, true, false)
	var ed = OS.has_feature("editor"); ok(b.campaignButton.visible and not b.campaignButton2.visible and not b.campaignButton3.visible, "only chapter 1 at first"); ok(b.testBranchButton.visible == ed and b.testStage2Button.visible == ed and b.testStage3Button.visible == ed, "test buttons only in the editor (editor %s)" % ed); ok(b.testStage3Button.battlePack.resource_path.ends_with("stage3.tscn"), "test 3 opens stage3")
	Global.stg1 = true; Global.stg2 = true; c.chkProgress(); ok(b.campaignButton2.visible and b.campaignButton3.visible, "chapters open after wins"); await get_tree().create_timer(0.5).timeout
	if DisplayServer.get_name() != "headless": await RenderingServer.frame_post_draw; get_viewport().get_texture().get_image().save_png("res://zz_shot_cp.png")
	Global.stg1 = false; Global.stg2 = false; done()
