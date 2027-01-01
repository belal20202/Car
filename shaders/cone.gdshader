shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, cull_disabled, fog_disabled;

varying float height;

void vertex() {
	height = VERTEX.y / 6.6 + 0.5; // 1 عند المصباح و0 عند الأرض
}

void fragment() {
	// الحواف ناعمة، والضوء أقوى قرب المصباح، ويتلاشى مع البعد وقرب الكاميرا
	float soft = pow(abs(dot(normalize(NORMAL), VIEW)), 2.0);
	float dist = length(VERTEX);
	float fade = smoothstep(2.0, 9.0, dist) * (1.0 - smoothstep(60.0, 190.0, dist));
	ALBEDO = vec3(1.0, 0.68, 0.32);
	ALPHA = soft * (0.03 + 0.17 * height * height) * smoothstep(0.0, 0.15, height) * fade;
}
