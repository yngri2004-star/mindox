shader_type spatial;
render_mode unshaded;

uniform vec3 lava_dark : source_color = vec3(0.32, 0.04, 0.01);
uniform vec3 lava_mid : source_color = vec3(0.88, 0.22, 0.02);
uniform vec3 lava_hot : source_color = vec3(1.0, 0.78, 0.16);
uniform float speed = 0.35;

float hash(vec2 p) {
	return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453123);
}

float noise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	float a = hash(i);
	float b = hash(i + vec2(1.0, 0.0));
	float c = hash(i + vec2(0.0, 1.0));
	float d = hash(i + vec2(1.0, 1.0));
	return mix(mix(a, b, f.x), mix(c, d, f.x), f.y);
}

void fragment() {
	vec2 uv = UV * 9.0;
	float t = TIME * speed;
	float n1 = noise(uv + vec2(t, t * 0.6));
	float n2 = noise(uv * 2.1 - vec2(t * 0.8, -t * 0.4));
	float v = mix(n1, n2, 0.45);
	vec3 col = mix(lava_dark, lava_mid, smoothstep(0.28, 0.60, v));
	col = mix(col, lava_hot, smoothstep(0.66, 0.86, v));
	ALBEDO = col;
}
