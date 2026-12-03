shader_type canvas_item;

uniform vec4 base_color : source_color = vec4(0.25, 0.6, 1.0, 1.0);
uniform float bg_brightness = 0.35;
uniform float bg_edge_brightness = 0.05;
uniform float bubble_whiten = 0.5;

uniform vec2 bubbleReslution = vec2(24.0, 13.5);
uniform float bubbleDuration = 0.2;
uniform float cycleSpeed = 0.05;
uniform float scrollSpeed = 0.05;

// Depth
uniform float far_scale = 1.8;   // far squares are this many times smaller
uniform float far_speed = 0.5;   // far scroll speed, relative to scrollSpeed
uniform float far_dim = 0.35;    // far layer brightness
uniform vec2 shadow_offset = vec2(0.004, 0.008);
uniform float shadow_strength = 0.5;

uniform sampler2D noiseTexture : repeat_enable, filter_nearest;
uniform sampler2D bubbleTexture : filter_linear;

// Your original bubble code, made reusable. seed offsets the layer so it doesn't mirror the others.
vec4 bubble_layer(vec2 uv, vec2 res, float scroll, float seed) {
	vec2 suv = uv + vec2(seed, TIME * scroll);
	vec2 qUV = floor(suv * res) / res;
	vec2 localUV = fract(suv * res);

	float noiseVal = texture(noiseTexture, qUV).r;
	float loopTime = fract(TIME * cycleSpeed + seed);

	float minDis = min(min(distance(loopTime, noiseVal), distance(loopTime - 1.0, noiseVal)), distance(loopTime + 1.0, noiseVal));
	float blinkVal = smoothstep(1.0 - bubbleDuration, 1.0, 1.0 - minDis);

	localUV.y += minDis / (bubbleDuration * 12.0);
	localUV = (localUV - 0.5) * 2.0;
	localUV /= blinkVal;
	localUV = (localUV + 1.0) * 0.5;

	float t = texture(bubbleTexture, localUV).a;
	vec3 dark = base_color.rgb * 0.5;
	vec3 bright = mix(base_color.rgb, vec3(1.0), bubble_whiten);
	float a = t * blinkVal - smoothstep(0.3, 0.7, distance(uv, vec2(0.5)));
	return vec4(mix(dark, bright, t), clamp(a, 0.0, 1.0));
}

void fragment() {
	float v = smoothstep(0.0, 0.75, distance(UV, vec2(0.5)));
	vec3 col = base_color.rgb * mix(bg_brightness, bg_edge_brightness, v);

	// 1. far layer: small, slow, dim
	vec4 far = bubble_layer(UV, bubbleReslution * far_scale, scrollSpeed * far_speed, 0.37);
	col += far.rgb * far.a * far_dim;

	// 2. shadow: the near layer shifted down-right, used only to darken
	float shadow = bubble_layer(UV - shadow_offset, bubbleReslution, scrollSpeed, 0.0).a;
	col *= 1.0 - shadow * shadow_strength;

	// 3. near layer: your original squares
	vec4 near = bubble_layer(UV, bubbleReslution, scrollSpeed, 0.0);
	col += near.rgb * near.a;

	COLOR = vec4(col, 1.0);
}
