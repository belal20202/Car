shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, cull_disabled, fog_disabled;

// هالة ضوء تواجه الكاميرا، ولا تظهر إلا من الجهة التي يشع إليها المصباح
uniform vec3 color : source_color;
uniform float power = 1.0;
uniform float facing = 1.0; // +1 أمامي، -1 خلفي
varying float seen;

void vertex() {
	vec3 centre = MODEL_MATRIX[3].xyz;
	vec3 dir = normalize(MODEL_MATRIX[2].xyz) * facing;
	seen = smoothstep(0.05, 0.7, dot(dir, normalize(CAMERA_POSITION_WORLD - centre)));
	float s = length(MODEL_MATRIX[0].xyz);
	MODELVIEW_MATRIX = VIEW_MATRIX * mat4(INV_VIEW_MATRIX[0] * s, INV_VIEW_MATRIX[1] * s, INV_VIEW_MATRIX[2] * s, MODEL_MATRIX[3]);
}

void fragment() {
	vec2 p = (UV - 0.5) * 2.0;
	float r = length(p);
	float core = exp(-r * r * 22.0);
	float halo = exp(-r * 3.5) * 0.35;
	float streak = exp(-p.y * p.y * 400.0) * exp(-abs(p.x) * 3.0) * 0.45; // خط العدسة الأفقي
	ALBEDO = color * (core * 2.5 + halo + streak) * power;
	ALPHA = seen * (1.0 - smoothstep(0.75, 1.0, r));
}
