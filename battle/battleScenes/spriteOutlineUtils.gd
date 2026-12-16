extends RefCounted

## Creates (or synchronizes) a plain Sprite3D outline behind a source sprite.
## The child inherits the source sprite's world transform; its quad settings are copied explicitly.
static func get_outline_sprite(source_sprite: Sprite3D, create_if_missing: bool, radius: int = 3) -> Sprite3D:
	if source_sprite == null:
		return null

	var outline: Sprite3D = source_sprite.get_node_or_null("OutlineSprite") as Sprite3D
	if outline == null:
		if not create_if_missing:
			return null
		outline = Sprite3D.new()
		outline.name = "OutlineSprite"
		source_sprite.add_child(outline)
		# The outline sits behind the source quad, along its local normal.
		outline.position = Vector3(0, 0, -0.005)
		outline.visible = false

	outline.centered = source_sprite.centered
	outline.offset = source_sprite.offset
	outline.pixel_size = source_sprite.pixel_size
	outline.layers = source_sprite.layers
	outline.double_sided = source_sprite.double_sided
	outline.flip_h = source_sprite.flip_h
	outline.sorting_offset = source_sprite.sorting_offset - 0.01

	if source_sprite.texture == null:
		outline.texture = null
		return outline

	var source_id: int = source_sprite.texture.get_instance_id()
	if int(outline.get_meta("source_texture_id", -1)) != source_id:
		outline.texture = get_outline_texture(source_sprite.texture, radius)
		outline.set_meta("source_texture_id", source_id)
	return outline

## Builds a plain RGBA texture containing only the outside rim of a source texture.
## This is intentionally CPU-side image processing: no custom Shader or ShaderMaterial is used.
static func get_outline_texture(source_texture: Texture2D, radius: int = 3) -> Texture2D:
	if source_texture == null or radius < 1:
		return null

	var cache_key: StringName = StringName("_plain_outline_texture_radius_%d" % radius)
	if source_texture.has_meta(cache_key):
		var cached_texture: Variant = source_texture.get_meta(cache_key)
		if cached_texture is Texture2D:
			return cached_texture

	var source_image: Image = source_texture.get_image()
	if source_image == null:
		push_warning("Could not read image for outline: %s" % source_texture.resource_path)
		return null
	if source_image.is_compressed():
		var decompress_error: Error = source_image.decompress()
		if decompress_error != OK:
			push_warning("Could not decompress image for outline: %s" % source_texture.resource_path)
			return null
	if source_image.get_format() != Image.FORMAT_RGBA8:
		source_image.convert(Image.FORMAT_RGBA8)

	var source_width: int = source_image.get_width()
	var source_height: int = source_image.get_height()
	var padding: int = radius
	var outline_image: Image = Image.create(
		source_width + padding * 2,
		source_height + padding * 2,
		false,
		Image.FORMAT_RGBA8
	)
	outline_image.fill(Color(0.0, 0.0, 0.0, 0.0))

	# Dilate the opaque mask into a white silhouette.
	for y in range(source_height):
		for x in range(source_width):
			if source_image.get_pixel(x, y).a <= 0.05:
				continue
			for dy in range(-radius, radius + 1):
				for dx in range(-radius, radius + 1):
					if dx * dx + dy * dy > radius * radius:
						continue
					outline_image.set_pixel(
						x + padding + dx,
						y + padding + dy,
						Color.WHITE
					)

	# Remove the original opaque silhouette, leaving only the outside rim.
	for y in range(source_height):
		for x in range(source_width):
			if source_image.get_pixel(x, y).a > 0.05:
				outline_image.set_pixel(x + padding, y + padding, Color(0.0, 0.0, 0.0, 0.0))

	var result: ImageTexture = ImageTexture.create_from_image(outline_image)
	source_texture.set_meta(cache_key, result)
	return result
