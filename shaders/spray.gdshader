shader_type spatial;
render_mode unshaded, blend_mix, depth_draw_never, cull_disabled;

uniform float amount = 0.0; // يتبع سرعة السيارة

void vertex() {
	vec4 r = INSTANCE_CUSTOM;
	float t = fract(TIME * (2.0 + r.w) + r.x);
	float side = r.y < 0.5 ? -0.92 : 0.92;
	vec3 local = vec3(side + (r.z - 0.5) * 0.8 * t, 0.12 + t * (0.5 + r.w * 0.7) - t * t * 0.55, -1.7 - t * (1.2 + amount * 2.0));
	vec3 centre = (MODEL_MATRIX * vec4(local, 1.0)).xyz;
	float size = (0.08 + t * 0.35) * step(0.02, amount);
	vec3 p = centre + (INV_VIEW_MATRIX[0].xyz * VERTEX.x + INV_VIEW_MATRIX[1].xyz * VERTEX.y) * size;
	POSITION = PROJECTION_MATRIX * VIEW_MATRIX * vec4(p, 1.0);
	COLOR.a = (1.0 - t) * amount;
}

void fragment() {
	ALBEDO = vec3(0.55, 0.6, 0.7);
	ALPHA = COLOR.a * 0.12 * (1.0 - smoothstep(0.1, 0.5, length(UV - 0.5)));
}
