shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, cull_disabled, fog_disabled;

uniform vec3 edge : source_color = vec3(0.1, 0.35, 1.0);
uniform float power = 0.0;
varying float along; // 0 عند العادم و1 عند طرف اللهب

void vertex() {
	along = VERTEX.y + 0.5;
	float flicker = sin(TIME * 47.0 + VERTEX.x * 60.0) * 0.5 + sin(TIME * 31.0 + VERTEX.z * 80.0) * 0.5;
	VERTEX.xz *= 1.0 + flicker * 0.18 * along;
}

void fragment() {
	float core = pow(abs(dot(normalize(NORMAL), VIEW)), 3.0) * (1.0 - along);
	ALBEDO = mix(edge * 2.5, vec3(3.5), core);
	ALPHA = power * (1.0 - smoothstep(0.35, 1.0, along)) * 0.85;
}
