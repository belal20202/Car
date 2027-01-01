shader_type spatial;
render_mode unshaded, blend_mix, depth_draw_never, cull_disabled;

// مستوى واحد لكل سيارة: ظل ناعم للهيكل + بقعة أغمق تحت كل إطار
const vec2 SIZE = vec2(3.4, 6.0);

void fragment() {
	vec2 p = (UV - 0.5) * SIZE;
	vec2 d = abs(p) - vec2(0.55, 1.75);
	float body = 1.0 - smoothstep(-0.2, 0.75, length(max(d, 0.0)) + min(max(d.x, d.y), 0.0));
	float wheels = 0.0;
	for (int i = 0; i < 4; i++) {
		vec2 c = vec2(i % 2 == 0 ? -0.9 : 0.9, i < 2 ? 1.45 : -1.4);
		wheels = max(wheels, 1.0 - smoothstep(0.15, 1.0, length((p - c) / vec2(0.36, 0.55))));
	}
	ALBEDO = vec3(0.0);
	ALPHA = 1.0 - (1.0 - body * 0.62) * (1.0 - wheels * 0.85);
}
