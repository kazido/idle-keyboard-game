shader_type canvas_item;

uniform sampler2D screen : hint_screen_texture, filter_linear_mipmap;
uniform float lod : hint_range (0.0, 5.0) = 2.5;

void fragment() {
	COLOR = vec4(textureLod(screen, SCREEN_UV, lod).rgb * 0.6, 1.0);
}
