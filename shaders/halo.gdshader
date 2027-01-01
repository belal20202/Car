shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, cull_disabled, fog_disabled;

varying vec2 half_size;
varying vec2 local;
varying vec3 tint;

void vertex() {
	half_size = vec2(INSTANCE_CUSTOM.x, 0.35);
	local = VERTEX.xy * (half_size + vec2(0.9)) * 2.0;
	VERTEX.xy = local;
	tint = INSTANCE_CUSTOM.yzw;
}

void fragment() {
	// الهالة خارج اللوحة فقط حتى يبقى الاسم مقروءاً
	vec2 d = abs(local) - half_size;
	float outside = length(max(d, 0.0));
	float ring = exp(-outside * 4.0) * smoothstep(0.0, 0.06, outside) * (1.0 - smoothstep(0.6, 0.9, outside));
	ALBEDO = tint;
	ALPHA = ring * 0.55 * (1.0 - smoothstep(70.0, 200.0, length(VERTEX)));
}
