shader_type sky;

uniform vec3 sky_zenith : source_color = vec3(0.08, 0.16, 0.38);
uniform vec3 sky_mid : source_color = vec3(0.18, 0.46, 0.78);
uniform vec3 sky_horizon : source_color = vec3(0.62, 0.86, 0.98);
uniform vec3 aurora_violet : source_color = vec3(0.82, 0.34, 0.96);
uniform vec3 aurora_cyan : source_color = vec3(0.24, 0.88, 0.96);

float hash(vec2 p) {
	return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453123);
}

void sky() {
	vec3 dir = normalize(EYEDIR);
	float h = clamp(dir.y, 0.0, 1.0);
	vec3 col = mix(sky_horizon, sky_mid, smoothstep(0.0, 0.28, h));
	col = mix(col, sky_zenith, smoothstep(0.22, 0.85, h));

	// Soft magenta/cyan aurora ribbons
	float wave = sin(dir.x * 4.5 + dir.z * 2.2 + TIME * 0.15) * 0.12 + cos(dir.x * 8.0 - TIME * 0.1) * 0.05;
	float band1 = exp(-pow((h - (0.48 + wave)) * 7.5, 2.0));
	float band2 = exp(-pow((h - (0.34 - wave * 0.7)) * 8.5, 2.0));
	col += aurora_violet * band1 * 0.65;
	col += aurora_cyan * band2 * 0.45;

	// Subtle twinkling stars in upper sky
	vec2 star_uv = floor(dir.xz / max(0.15, dir.y + 0.3) * 85.0);
	float s = hash(star_uv);
	if (s > 0.986 && h > 0.18) {
		float tw = 0.65 + 0.35 * sin(TIME * 2.5 + s * 100.0);
		vec3 star_col = (s > 0.996) ? vec3(1.0, 0.86, 0.48) : vec3(0.92, 0.96, 1.0);
		col += star_col * tw * smoothstep(0.18, 0.50, h) * 0.9;
	}

	COLOR = col;
}
