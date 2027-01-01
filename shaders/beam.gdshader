shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, cull_disabled, fog_disabled;

// بقعتا ضوء المصابيح الأمامية على الطريق
void fragment() {
	vec2 p = vec2((UV.x - 0.5) * 7.0, UV.y); // UV.y: صفر عند السيارة وواحد في البعيد
	float spread = 0.35 + p.y * 1.5;
	float left = exp(-pow((p.x + 0.65) / spread, 2.0) * 2.0);
	float right = exp(-pow((p.x - 0.65) / spread, 2.0) * 2.0);
	float along = smoothstep(0.0, 0.1, p.y) * pow(1.0 - p.y, 1.6);
	ALBEDO = vec3(1.0, 0.94, 0.8);
	ALPHA = clamp(left + right, 0.0, 1.0) * along * 0.3;
}
