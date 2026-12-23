extends "res://zz_base.gd"
var got = []
func onC(x): got.append(x.get_parent().name + "/" + x.name)
func onV(x): got.append(x.name)
func onN(): got.append("빈 곳")
func _ready():
	await open()
	var m = bt.manager; var r1 = V("vojnikRegular1"); var va = bt.interface.viewportAssembly
	V("vojnikRebel2").takeHit(99); await frames(5)
	var c = L(5).get_node("cover2")
	print("layer5 엄폐물 비었나 ", c.slot == null, " 갈 수 있나 ", r1.canMoveTo(c), " 커서 ", va.layerCursor.name)
	print("미니맵 영역 ", bt.interface.minimap.get_global_rect(), " mouse_filter ", bt.interface.minimap.mouse_filter, " 화면 ", get_viewport().get_visible_rect().size)
	va.S_coverClicked.disconnect(m.onCoverClicked); va.S_coverClicked.connect(onC); va.S_vojnikClicked.connect(onV); va.S_nothingClicked.connect(onN)
	for h in [0.3, 1.0, 1.8, 2.5, 3.0]:
		for dx in [-1.2, 0.0, 1.2]:
			var p = va.camera.unproject_position(c.global_position + Vector3(dx, h, 0)); got = []
			var direct = va.pick(p, va.COVERMASK)
			await clickAt(p)
			print("h%.1f dx%.1f 화면 %s 광선 %s -> 클릭 %s 커서 %s" % [h, dx, p.round(), direct.get_parent().name if direct else "없음", got, va.layerCursor.name])
			if va.layerCursor != L(1):
				va.setCursor(L(1)); await frames(60)
	va.S_coverClicked.disconnect(onC); va.S_coverClicked.connect(m.onCoverClicked)
	await clickAt(screen(r1)); print("고름 ", m.selected != null)
	await clickAt(va.camera.unproject_position(c.global_position + Vector3(0, 1.8, 0))); await frames(60)
	print("옮긴 뒤 ", r1.cover.get_parent().name, " 커서 ", va.layerCursor.name)
	for n in [2,3,4,5,1]:
		await clickAt(bt.interface.minimap.get_global_rect().position + bt.interface.minimap.dotOf(L(n))); await frames(2); print("점 ", n, " -> ", va.layerCursor.name)
	done()
