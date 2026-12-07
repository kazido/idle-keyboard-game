shader_type canvas_item;
// Keycap finishes, drawn as a film over the cap. The finish works on the cap's flat color and the
// cap's own bevel shading is put back on top, so the key keeps its shape. A warped flow field makes
// the finish bend and twist, and a mask makes it stronger in some places than others.
// Output stays <= 1.0 so the HDR glow ignores it; glow is for backlight flashes only.

const vec3 LUMA = vec3(0.299, 0.587, 0.114);

// Metal: maps the cap's brightness onto a dark->light gradient (foil, gold)
uniform float metal_amount : hint_range(0.0, 1.0) = 0.0;
uniform vec4 metal_dark : source_color = vec4(0.2, 0.25, 0.35, 1.0);
uniform vec4 metal_light : source_color = vec4(0.85, 0.9, 1.0, 1.0);
uniform float ripple_amount : hint_range(0.0, 1.0) = 0.0; // light and dark swirls in the metal
// Rainbow: pastel spectral bands following the flow (holographic)
uniform float rainbow_amount : hint_range(0.0, 1.0) = 0.0;
uniform float flow_speed = 0.35;
// How patchy the finish is: 0 = even everywhere, 1 = some areas almost bare
uniform float patchiness : hint_range(0.0, 1.0) = 0.6;
// Glare: a quick diagonal glint every few seconds, rolling across the keyboard
uniform float glare_amount : hint_range(0.0, 1.0) = 0.0;
uniform float glare_interval = 2.5;
uniform float glare_duration = 0.35;

// Position in key widths, so the look is the same at any keyboard scale and flows from key to key
varying vec2 world_keys;

void vertex() {
	float key_size = length(MODEL_MATRIX[0].xy) / TEXTURE_PIXEL_SIZE.x; // sprite width in world pixels
	world_keys = (MODEL_MATRIX * vec4(VERTEX, 0.0, 1.0)).xy / key_size;
}

vec3 hue(float h) {
	return clamp(abs(mod(h * 6.0 + vec3(0.0, 4.0, 2.0), 6.0) - 3.0) - 1.0, 0.0, 1.0);
}

vec3 screen(vec3 base, vec3 layer) {
	return 1.0 - (1.0 - base) * (1.0 - layer);
}

void fragment() {
	// shape: 1 on the cap's face, above 1 on lit bevels, below 1 in shadow
	float face_lum = max(dot(texture(TEXTURE, vec2(0.5)).rgb, LUMA), 0.001);
	float shape = max(dot(texture(TEXTURE, UV).rgb, LUMA) / face_lum, 0.001);
	vec3 flat_col = COLOR.rgb / shape; // COLOR is texture * modulate; this is the cap's color without shading
	float lit = sqrt(dot(flat_col, LUMA)); // caps are dark; lift so the finish has range to work with

	// Warp the position a few times so the bands bend and twist in different directions
	float t = TIME * flow_speed;
	vec2 p = world_keys * 1.3;
	p += 0.7 * vec2(sin(p.y * 1.7 + t), cos(p.x * 1.3 - t * 0.8));
	p += 0.4 * vec2(sin(p.y * 2.9 - t * 1.3), cos(p.x * 2.3 + t * 1.1));
	float field = 0.5 + 0.5 * sin(p.x * 2.0 + p.y * 1.5);
	float mask = smoothstep(0.15, 0.85, 0.5 + 0.5 * sin(p.x * 0.9 - p.y * 1.4 + t * 0.5));
	float strength = mix(1.0, mask, patchiness);

	vec3 col = flat_col;

	float shade = clamp(lit * 0.85 + (field - 0.5) * 0.5 * ripple_amount, 0.0, 1.0);
	col = mix(col, mix(metal_dark.rgb, metal_light.rgb, shade), metal_amount * strength);

	vec3 rainbow = mix(vec3(1.0), hue(field * 0.6 + p.x * 0.15 - t * 0.1), 0.55);
	col = mix(col, rainbow * (0.3 + 0.7 * lit), rainbow_amount * strength);

	col *= shape;

	// Quick glint: sweeps corner to corner in glare_duration, then rests until the next one
	float sweep = mod(TIME - world_keys.x * 0.08, glare_interval) / glare_duration;
	float pos = sweep * 1.6 - 0.3;
	float diag = (UV.x + UV.y) * 0.5;
	float glare = smoothstep(0.08, 0.0, abs(diag - pos)) + 0.5 * smoothstep(0.04, 0.0, abs(diag - pos + 0.13));
	col = screen(col, vec3(glare * glare_amount));

	COLOR = vec4(min(col, vec3(1.0)), COLOR.a);
}
