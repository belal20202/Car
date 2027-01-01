shader_type spatial;
render_mode unshaded, depth_test_disabled, depth_draw_never, cull_disabled, fog_disabled;

uniform sampler2D screen_tex : hint_screen_texture, filter_linear, repeat_disable;
uniform sampler2D depth_tex : hint_depth_texture, filter_nearest, repeat_disable;
uniform mat4 current_vp;
uniform mat4 previous_vp;
uniform mat4 car_inv[6];   // لاستثناء السيارات
uniform int car_count = 0;
uniform float scale = 0.0; // زمن الغالق ÷ زمن الإطار

void vertex() {
	POSITION = vec4(VERTEX.xy, 1.0, 1.0);
}

vec3 world_at(vec2 uv, mat4 inv_proj, mat4 inv_view) {
	vec4 v = inv_proj * vec4(uv * 2.0 - 1.0, texture(depth_tex, uv).r, 1.0);
	return (inv_view * vec4(v.xyz / v.w, 1.0)).xyz;
}

bool is_car(vec3 w) {
	for (int i = 0; i < car_count; i++) {
		vec3 p = (car_inv[i] * vec4(w, 1.0)).xyz;
		if (abs(p.x) < 1.35 && abs(p.z) < 2.85 && p.y > 0.09 && p.y < 2.3) return true;
	}
	return false;
}

vec2 project(mat4 vp, vec3 w) {
	vec4 c = vp * vec4(w, 1.0);
	return c.xy / max(c.w, 0.05) * vec2(0.5, -0.5) + 0.5;
}

void fragment() {
	vec3 sharp = textureLod(screen_tex, SCREEN_UV, 0.0).rgb;
	ALBEDO = sharp;
	vec3 w = world_at(SCREEN_UV, INV_PROJECTION_MATRIX, INV_VIEW_MATRIX);
	if (scale > 0.0 && !is_car(w)) {
		vec2 velocity = (project(current_vp, w) - project(previous_vp, w)) * scale;
		float len = length(velocity);
		if (len > 0.0015) {
			velocity *= min(len, 0.045) / len;
			vec3 sum = sharp;
			float total = 1.0;
			for (int i = 0; i < 10; i++) {
				vec2 uv = clamp(SCREEN_UV + velocity * (float(i) / 9.0 - 0.5), vec2(0.001), vec2(0.999));
				// لا نسحب لون سيارة إلى الخلفية
				if (!is_car(world_at(uv, INV_PROJECTION_MATRIX, INV_VIEW_MATRIX))) {
					sum += textureLod(screen_tex, uv, 0.0).rgb;
					total += 1.0;
				}
			}
			ALBEDO = sum / total;
		}
	}
}
