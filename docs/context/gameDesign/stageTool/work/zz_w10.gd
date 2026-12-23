extends "res://zz_w5.gd"
func _ready():
	await open("res://battle/battleClass/testBattle.tscn", func(p): branch(p); walls(p)); dressAll(); var va = bt.interface.viewportAssembly; var g = V("gun"); var a = V("vojnikRegular1"); var b = V("vojnikRegular2")
	va.setCursor(C("cell3")); await get_tree().create_timer(0.9).timeout; await shot("br1")
	va.setCursor(C("cell2"), Vector3(0,0,-1)); await get_tree().create_timer(0.9).timeout; await shot("br2")
	a.settle(C("side1").covers[0]); b.settle(C("side1").covers[1]); await frames(5); va.setCursor(C("side1"), Vector3(1,0,0)); dressAll(); await get_tree().create_timer(0.9).timeout; await shot("br3")
	g.setPlan(vojnikClass.plans.AIM); g.burst(a); await get_tree().create_timer(0.03).timeout; await shot("br4"); await get_tree().create_timer(0.8).timeout; done()
func walls(p):
	p.get_node("bg").visible = false; RenderingServer.set_default_clear_color(Color(0.05,0.05,0.045))
	for n in ["cell0","cell1","cell2","cell3","side1","side2"]:
		var w = load("res://battle/battleScenes/layerClass/wallClass.tscn").instantiate(); w.closed = n in ["cell0","side2"]
		if n == "cell2": w.right = null
		if n == "side1": w.position.z = 0
		p.get_node("corridor/" + n).add_child(w)
