shader_type canvas_item;

uniform vec4 outline_color : source_color = vec4(1, 0, 0, 1);
uniform float outline_width : hint_range(0.0, 10.0) = 2.0;
uniform bool show_outline = false;

void fragment() {
    vec4 color = texture(TEXTURE, UV);
    
    if (show_outline) {
        vec2 size = outline_width / vec2(textureSize(TEXTURE, 0));
        float alpha = texture(TEXTURE, UV + vec2(size.x, 0)).a;
        alpha = max(alpha, texture(TEXTURE, UV - vec2(size.x, 0)).a);
        alpha = max(alpha, texture(TEXTURE, UV + vec2(0, size.y)).a);
        alpha = max(alpha, texture(TEXTURE, UV - vec2(0, size.y)).a);
        
        if (color.a < 0.1 && alpha > 0.1) {
            COLOR = outline_color;
        } else {
            COLOR = color;
        }
    } else {
        COLOR = color;
    }
}