shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, cull_disabled, fog_disabled;

uniform vec3 tint : source_color;

void fragment() {
	vec2 p = (UV - 0.5) * vec2(5.0, 8.0);
	vec2 d = abs(p) - vec2(0.6, 1.7);
	float dist = length(max(d, 0.0));
	ALBEDO = tint;
	ALPHA = exp(-dist * 2.2) * 0.6 * (1.0 - smoothstep(0.7, 1.0, max(abs(UV.x - 0.5), abs(UV.y - 0.5)) * 2.0));
}
