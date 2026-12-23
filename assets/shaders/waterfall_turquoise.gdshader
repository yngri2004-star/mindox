shader_type spatial;
render_mode blend_mix, cull_disabled, unshaded;

uniform vec4 water_deep : source_color = vec4(0.08, 0.68, 0.86, 0.88);
uniform vec4 water_foam : source_color = vec4(0.84, 0.98, 1.0, 0.95);
uniform float speed = 1.65;

void fragment() {
	vec2 uv = UV;
	float flow = uv.y - TIME * speed;
	float wave1 = sin(uv.x * 18.0 + flow * 9.0) * 0.5 + 0.5;
	float wave2 = sin(uv.x * 31.0 - flow * 14.0) * 0.5 + 0.5;
	float streak = smoothstep(0.58, 0.92, wave1 * 0.6 + wave2 * 0.4);
	float edge_foam = smoothstep(0.75, 1.0, uv.y) * 0.55 + (1.0 - smoothstep(0.0, 0.16, uv.y)) * 0.5;
	float foam = clamp(streak * 0.7 + edge_foam, 0.0, 1.0);
	vec4 col = mix(water_deep, water_foam, foam);
	ALBEDO = col.rgb;
	ALPHA = col.a;
}
