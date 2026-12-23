shader_type spatial;
render_mode unshaded, cull_disabled;
// 쓰러진 그림이 알갱이로 부스러져 사라짐. 알갱이 크기는 그림의 도트(3px)에 맞춤
uniform sampler2D picture : source_color, filter_linear_mipmap;
uniform vec2 pictureSize = vec2(512.0, 768.0);
uniform float gone : hint_range(0.0, 1.0) = 0.0;
uniform float dark : hint_range(0.0, 1.0) = 0.0;
uniform float flash : hint_range(0.0, 1.0) = 0.0;
const float GRAIN = 6.0;

float hash(vec2 p) {
	return fract(sin(dot(p, vec2(12.9898, 78.233))) * 43758.5453);
}

void fragment() {
	vec4 color = texture(picture, UV);
	if (color.a < 0.4 || hash(floor(UV * pictureSize / GRAIN)) < gone) {
		discard;
	}
	ALBEDO = mix(color.rgb * (1.0 - dark), vec3(1.0), flash);
}
