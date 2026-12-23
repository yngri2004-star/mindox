shader_type spatial;
render_mode blend_mix, depth_draw_opaque, cull_disabled;

uniform vec3 water_deep : source_color = vec3(0.06, 0.36, 0.56);
uniform vec3 water_shallow : source_color = vec3(0.14, 0.62, 0.78);
uniform vec3 foam_color : source_color = vec3(0.88, 0.96, 1.0);
uniform float speed = 0.65;

void fragment() {
	vec2 uv = UV;
	float flow = TIME * speed;
	float w1 = sin((uv.x * 26.0 + flow * 2.4) + sin(uv.y * 14.0) * 1.4);
	float w2 = sin((uv.x * 42.0 - flow * 1.7) + uv.y * 22.0);
	float ripple = (w1 * 0.55 + w2 * 0.45) * 0.5 + 0.5;
	vec3 col = mix(water_deep, water_shallow, smoothstep(0.25, 0.78, ripple));
	float crest = smoothstep(0.86, 0.98, ripple);
	col = mix(col, foam_color, crest * 0.65);
	ALBEDO = col;
	ROUGHNESS = 0.16;
	SPECULAR = 0.65;
	ALPHA = 0.92;
}
