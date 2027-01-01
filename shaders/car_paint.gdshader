shader_type spatial;
render_mode cull_disabled;

uniform vec4 paint : source_color;
uniform int stripe = 0; // 1 خطان في الوسط، 2 خطان جانبيان
uniform vec4 stripe_color : source_color;
// أقرب اللوحات والمصابيح (تُحدَّث كل إطار من gloss.gd)
uniform vec4 sign_pos[8];    // xyz الموضع، w نصف العرض
uniform vec3 sign_normal[8];
uniform vec3 sign_color[8];  // مضروب بوزن التلاشي
uniform vec4 lamp_pos[6];    // w وزن التلاشي

varying vec3 wpos;

void vertex() {
	wpos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

vec2 hash2(vec2 p) {
	return fract(sin(vec2(dot(p, vec2(127.1, 311.7)), dot(p, vec2(269.5, 183.3)))) * 43758.5453);
}

void fragment() {
	vec3 n = normalize((INV_VIEW_MATRIX * vec4(NORMAL, 0.0)).xyz);
	// قطرات ماء على الأسطح المتجهة للأعلى فقط. UV2 = موضع النقطة على السيارة
	float top = smoothstep(0.72, 0.9, n.y) * step(0.0001, abs(UV2.x) + abs(UV2.y));
	float near = 1.0 - smoothstep(7.0, 18.0, length(VERTEX));
	vec2 g = UV2 * 16.0;
	vec2 cell = floor(g);
	vec2 h = hash2(cell);
	float radius = 0.16 + 0.24 * hash2(cell + 9.7).x;
	vec2 d = (fract(g) - (0.5 + (h - 0.5) * 0.3)) / radius;
	float drop = (1.0 - smoothstep(0.75, 1.0, length(d))) * step(0.45, hash2(cell + 3.1).y) * top * near;
	vec3 wn = normalize(n + vec3(d.x, 0.0, d.y) * 0.9 * drop);

	// نقشات السباق: z طول السيارة، x عرضها، y ارتفاعها
	float ax = abs(UV2.x);
	float z = UV2.y;
	float y = wpos.y;
	float up = smoothstep(0.45, 0.6, n.y);
	float side = 1.0 - smoothstep(0.35, 0.55, abs(n.y));
	float band = 0.0;
	if (stripe == 1) band = step(0.1, ax) * step(ax, 0.3) * up;                 // خطان وسطيان
	else if (stripe == 2) band = step(ax, 0.34) * up;                           // خط عريض
	else if (stripe == 3) band = step(0.55, ax) * step(ax, 0.68) * up;          // خطان جانبيان
	else if (stripe == 4) band = step(0.2, UV2.x) * step(UV2.x, 0.52) * up;     // خط السائق
	else if (stripe == 5) band = step(0.98, y);                                 // لونان: علوي
	else if (stripe == 6) band = step(y, 0.5) * side;                           // حزام سفلي
	else if (stripe == 7) band = step(fract((z + y * 1.6) * 1.5), 0.45) * step(-1.3, z) * step(z, 0.2) * side; // شرطات مائلة
	else if (stripe == 8) band = step(abs(z - 1.75 + ax * 0.6), 0.14) * up;     // سهم الغطاء
	else if (stripe == 9) band = step(z, -1.25) * mod(floor(UV2.x * 5.0) + floor(z * 5.0), 2.0) * up; // مربعات النهاية
	else if (stripe == 10) band = step(z + y * 0.7, 0.35);                      // نصفان
	band *= step(0.0001, ax + abs(z));
	ALBEDO = mix(paint.rgb, stripe_color.rgb, band) * (1.0 - drop * 0.25);
	METALLIC = 0.65;
	ROUGHNESS = mix(0.38, 0.03, drop);
	CLEARCOAT = 1.0;
	CLEARCOAT_ROUGHNESS = 0.02;
	NORMAL = normalize((VIEW_MATRIX * vec4(wn, 0.0)).xyz);

	// انعكاس مرآة: نتتبع الشعاع المنعكس إلى اللوحات والمصابيح نفسها
	vec3 ray = normalize(wpos - CAMERA_POSITION_WORLD);
	vec3 r = reflect(ray, wn);
	vec3 mirror = vec3(0.0);
	for (int i = 0; i < 8; i++) {
		vec3 sn = sign_normal[i];
		float facing = dot(r, sn);
		if (facing < -0.02) {
			float t = dot(sign_pos[i].xyz - wpos, sn) / facing;
			if (t > 0.0) {
				vec3 q = wpos + r * t - sign_pos[i].xyz;
				float x = abs(dot(q, vec3(sn.z, 0.0, -sn.x)));
				float m = (1.0 - smoothstep(sign_pos[i].w - 0.15, sign_pos[i].w + 0.15, x)) * (1.0 - smoothstep(0.3, 0.55, abs(q.y)));
				// توهج خافت حول اللوحة وواجهة المحل المضيئة تحتها
				float shop = (1.0 - smoothstep(sign_pos[i].w - 0.3, sign_pos[i].w, x)) * (1.0 - smoothstep(1.2, 1.45, abs(q.y + 1.9)));
				mirror += sign_color[i] * m * 2.2 + vec3(1.0, 0.75, 0.45) * shop * 0.3 * step(0.001, dot(sign_color[i], vec3(1.0)));
			}
		}
	}
	for (int i = 0; i < 6; i++) {
		vec3 to = lamp_pos[i].xyz - wpos;
		float along = dot(to, r);
		if (along > 0.0) {
			float miss = length(to - r * along);
			mirror += vec3(1.0, 0.78, 0.45) * lamp_pos[i].w * (3.5 * (1.0 - smoothstep(0.3, 0.65, miss)) + 0.25 * exp(-miss * 0.8));
		}
	}
	float fresnel = 0.35 + 0.65 * pow(1.0 - clamp(dot(-ray, wn), 0.0, 1.0), 4.0);
	float rim = drop * smoothstep(0.55, 0.95, length(d)) * 0.05;
	EMISSION = mirror * fresnel * (1.0 + drop) + vec3(rim);
}
