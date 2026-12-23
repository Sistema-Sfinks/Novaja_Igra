shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never;
// 그림의 모양대로 하얗게 덮음. Sprite3D의 modulate는 1을 넘지 못해 밝아지지 않기 때문
uniform sampler2D shape : source_color, filter_linear_mipmap;
uniform float amount : hint_range(0.0, 1.0) = 0.0;
void fragment() {
	ALBEDO = vec3(1.0);
	ALPHA = texture(shape, UV).a * amount;
}
