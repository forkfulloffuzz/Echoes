shader_type canvas_item;
render_mode blend_mix;

uniform float wave_speed: hint_range(0.0, 5.0) = 0.01;
uniform float wave_width: hint_range(0.0, 1.0) = 0.15;
uniform float max_distance: hint_range(0.0, 2.0) = 0.1;

void fragment() {
	// Get distance from center
	vec2 center = vec2(0.5);
	float dist = distance(UV, center);

	// Create wave based on time and distance
	float wave_center = mod(TIME * wave_speed, max_distance);
	float wave_distance = abs(dist - wave_center);

	// Create smooth wave falloff
	float wave = smoothstep(wave_width, 0.0, wave_distance);

	// Fade based on distance from center
	float fade = 1.0 - (dist / max_distance);

	// Combine wave and fade
	float alpha = wave * fade;

	COLOR = vec4(1.0, 1.0, 1.0, alpha);
}
