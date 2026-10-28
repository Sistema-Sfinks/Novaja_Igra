shader_type spatial;
render_mode unshaded, cull_disabled, blend_mix;

uniform vec4 outline_color : source_color = vec4(1, 0, 0, 1);
uniform float outline_width : hint_range(0.0, 10.0) = 2.0;
uniform bool show_outline = false;
uniform sampler2D texture_albedo : source_color, filter_linear_mipmap;

void fragment() {
    vec4 color = texture(texture_albedo, UV);
    ALPHA = color.a;
    
    if (show_outline) {
        vec2 size = outline_width / vec2(textureSize(texture_albedo, 0));
        float alpha = texture(texture_albedo, UV + vec2(size.x, 0)).a;
        alpha = max(alpha, texture(texture_albedo, UV - vec2(size.x, 0)).a);
        alpha = max(alpha, texture(texture_albedo, UV + vec2(0, size.y)).a);
        alpha = max(alpha, texture(texture_albedo, UV - vec2(0, size.y)).a);

        if (color.a < 0.1 && alpha > 0.1) {
            ALBEDO = outline_color.rgb;
            ALPHA = outline_color.a;
        } else {
            ALBEDO = color.rgb;
        }
    } else {
        ALBEDO = color.rgb;
    }
}