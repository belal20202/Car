shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, cull_disabled, fog_disabled;

uniform vec3 edge : source_color = vec3(0.1, 0.35, 1.0);
uniform float power = 0.0;

void vertex() {
	// يواجه الكاميرا دائماً حتى يظهر وسط اللهب من الخلف
	MODELVIEW_MATRIX = VIEW_MATRIX * mat4(INV_VIEW_MATRIX[0], INV_VIEW_MATRIX[1], INV_VIEW_MATRIX[2], MODEL_MATRIX[3]);
}

void fragment() {
	float r = length(UV - 0.5) * 2.0 * (1.0 + 0.08 * sin(TIME * 53.0));
	ALBEDO = mix(vec3(4.0), edge * 2.5, smoothstep(0.15, 0.55, r));
	ALPHA = power * (1.0 - smoothstep(0.35, 1.0, r));
}
