shader_type canvas_item;

uniform vec4 color_a : source_color = vec4(0.1, 0.85, 0.55, 1.0);
uniform vec4 color_b : source_color = vec4(0.2, 0.5, 1.0, 1.0);
uniform float stripe_width = 14.0;
uniform float stripe_speed = 1.5;
uniform float shine_speed = 0.6;

void fragment() {
	// Only restyle the fill: it's the green stylebox; the gray background and text pass through.
	bool is_fill = COLOR.g > COLOR.r + 0.2 && COLOR.g > COLOR.b + 0.1;
	if (is_fill) {
		vec3 base = mix(color_a.rgb, color_b.rgb, SCREEN_UV.x);
		// Diagonal stripes scrolling right.
		float stripes = step(0.5, fract((FRAGCOORD.x + FRAGCOORD.y) / stripe_width - TIME * stripe_speed));
		base *= mix(0.82, 1.0, stripes);
		// Bright band sweeping across every so often.
		float shine = smoothstep(0.08, 0.0, abs(fract(TIME * shine_speed) * 1.6 - 0.3 - SCREEN_UV.x));
		base += shine * 0.5;
		COLOR = vec4(base, COLOR.a);
	}
}
