shader_type canvas_item;
// Flat two-color background: center_color in the middle fading to edge_color at the corners.

uniform vec4 center_color : source_color = vec4(0.126, 0.303, 0.505, 1.0);
uniform vec4 edge_color : source_color = vec4(0.046, 0.111, 0.185, 1.0);

void fragment() {
	float v = smoothstep(0.0, 0.75, distance(UV, vec2(0.5)));
	COLOR = vec4(mix(center_color.rgb, edge_color.rgb, v), 1.0);
}
