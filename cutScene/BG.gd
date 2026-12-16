extends TextureRect

func crossFade(newT:Texture2D, duration:float = 0.5):
	var tween = create_tween().set_parallel(true)
	var temp:TextureRect = TextureRect.new()
	##temp.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT, Control.PRESET_MODE_MINSIZE)
	#temp.stretch_mode = StretchMode.STRETCH_KEEP_ASPECT_CENTERED
	#temp.expand_mode = ExpandMode.EXPAND_FIT_WIDTH_PROPORTIONAL
	temp.expand_mode = expand_mode
	temp.stretch_mode = stretch_mode
	temp.size = size
	temp.texture = newT
	temp.modulate.a = 0.0
	get_parent().add_child(temp)
	get_parent().move_child(temp, get_index() + 1)
	tween.tween_property(self, "modulate:a", 0.0, duration)
	tween.tween_property(temp, "modulate:a", 1.0, duration)
	await get_tree().create_timer(duration).timeout
	texture = newT
	#modulate.a = 1.0
	##안돼서 ai
	var cleanup_tween = create_tween()
	cleanup_tween.tween_callback(func():
		# 본체의 이미지를 완전히 새 이미지로 교체하고 투명도 복구
		texture = newT
		modulate.a = 1.0
		# 임시 노드 삭제
		temp.queue_free()
	)
	
