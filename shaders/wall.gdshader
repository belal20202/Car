shader_type spatial;
render_mode cull_disabled;

uniform sampler2D albedo_tex : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D normal_tex : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D noise_tex : filter_linear_mipmap_anisotropic, repeat_enable;

varying vec3 wpos;
varying vec3 wnorm;
varying flat vec3 lnorm;

void vertex() {
	wpos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	lnorm = NORMAL;
	wnorm = normalize((MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz);
}

uniform bool interiors = false;
uniform float win_cell = 3.0;
uniform float win_side = 0.2;
uniform float win_low = 0.8;
uniform float win_high = 2.6;
uniform bool win_arch = false;
uniform float brick_amount = 0.6;

float hash(vec3 p) {
	p = fract(p * vec3(0.1031, 0.1030, 0.0973));
	p += dot(p, p.yxz + 33.33);
	return fract((p.x + p.y) * p.z);
}

vec3 palette(float h) {
	return 0.5 + 0.45 * cos(6.2831 * (h + vec3(0.0, 0.33, 0.67)));
}

// p: نقطة دخول الشعاع على الزجاج، rd: اتجاهه (z إلى الداخل)، size: أبعاد الغرفة
vec3 room(vec2 p, vec3 rd, vec3 size, vec3 id, bool shop, float detail) {
	float h1 = hash(id);
	float h2 = hash(id + 17.3);
	float h3 = hash(id + 41.7);
	rd = mix(vec3(0.0001), rd, step(vec3(0.0001), abs(rd)));
	float tx = ((rd.x > 0.0 ? size.x : 0.0) - p.x) / rd.x;
	float ty = ((rd.y > 0.0 ? size.y : 0.0) - p.y) / rd.y;
	float tz = size.z / max(rd.z, 0.001);
	float hit = min(min(tx, ty), tz);
	vec3 q = vec3(p, 0.0) + rd * hit;

	vec3 paint = mix(vec3(0.55, 0.42, 0.3), palette(h2) * 0.55 + 0.1, 0.45);
	vec3 col = paint;
	bool shelves = false;
	vec2 su = vec2(0.0);
	if (hit == ty) {
		col = rd.y > 0.0 ? vec3(0.6) : vec3(0.16, 0.09, 0.05);
		if (rd.y > 0.0 && length((q.xz - size.xz * 0.5) * vec2(1.0, 1.4)) < 0.35) col = vec3(2.0, 1.8, 1.4);
	} else if (hit == tx) {
		col = paint * 0.7;
		shelves = shop;
		su = q.zy;
	} else {
		shelves = shop;
		su = q.xy;
		// أثاث ولوحة على الجدار الخلفي
		if (!shop && q.y < 0.9 && abs(q.x - size.x * (0.3 + 0.4 * h3)) < 0.7) col = palette(h3) * 0.25;
		if (!shop && abs(q.y - 1.8) < 0.3 && abs(q.x - size.x * (0.7 - 0.4 * h3)) < 0.4) col = palette(h1) * 0.5;
	}
	if (shelves && q.y < 2.7) {
		vec2 cell = vec2(su.x / 0.28, su.y / 0.65);
		float item = hash(vec3(floor(cell), h1 * 91.0));
		vec2 f = fract(cell);
		vec3 goods = paint * 0.3;
		if (f.y < 0.12) goods = vec3(0.3, 0.2, 0.11);
		else if (f.y < 0.35 + item * 0.55 && abs(f.x - 0.5) < 0.38) goods = mix(palette(item * 3.0 + h2), vec3(0.45, 0.32, 0.18), 0.55) * 0.7;
		col = mix(vec3(0.3, 0.24, 0.18), goods, detail);
	}
	// تعتيم خفيف في الزوايا والعمق
	col *= mix(1.0, 0.55, clamp(q.z / size.z, 0.0, 1.0));

	// شخص واقف: مستوى وهمي في منتصف الغرفة
	float zp = size.z * 0.4;
	float tp = zp / max(rd.z, 0.001);
	if (h3 > 0.7 && tp < hit) {
		vec2 m = p + rd.xy * tp - vec2(size.x * (0.25 + 0.5 * h2), 0.0);
		bool head = length(m - vec2(0.0, 1.62)) < 0.14;
		bool body = m.y < 1.45 && m.y > 0.75 && abs(m.x) < 0.26 - max(m.y - 1.25, 0.0) * 0.6;
		bool legs = m.y <= 0.75 && m.y > 0.0 && abs(abs(m.x) - 0.1) < 0.075;
		if (head || body || legs) col = head ? vec3(0.22, 0.12, 0.07) : (body ? palette(h1 + 0.4) * 0.2 : vec3(0.025));
	}
	return col;
}

void fragment() {
	vec3 wn = normalize(wnorm) * (FRONT_FACING ? 1.0 : -1.0);
	vec3 a = abs(wn);
	// إسقاط حسب اتجاه الوجه
	vec3 t = vec3(1.0, 0.0, 0.0);
	vec3 b = vec3(0.0, 0.0, 1.0);
	if (a.y < 0.7) {
		t = normalize(cross(vec3(0.0, 1.0, 0.0), wn));
		b = vec3(0.0, -1.0, 0.0);
	}
	vec2 uv = vec2(dot(wpos, t), dot(wpos, b));
	float near = 1.0 - smoothstep(20.0, 90.0, length(VERTEX));

	float rough_noise = texture(noise_tex, uv * 0.3).r - 0.5;
	vec3 col = texture(albedo_tex, uv * 0.25).rgb * (1.0 + rough_noise * 0.45 * near);
	float blot = texture(noise_tex, uv * 0.045).r;
	col *= 1.0 - smoothstep(0.55, 0.8, blot) * 0.18;

	float dust = (1.0 - smoothstep(0.1, 3.5, wpos.y + (blot - 0.5) * 3.0)) * (1.0 - a.y);
	ALBEDO = mix(col, vec3(0.19, 0.14, 0.075), dust * 0.75);
	ROUGHNESS = clamp(0.85 + rough_noise * 0.15 * near + dust * 0.1, 0.0, 1.0);

	vec2 n = texture(normal_tex, uv * 0.3).xy * 2.0 - 1.0;
	// Y في خريطة OpenGL يشير للأعلى، وb يشير للأسفل
	vec3 world_n = normalize(wn + (t * n.x - b * n.y) * 0.6 * near);
	NORMAL = normalize((VIEW_MATRIX * vec4(world_n, 0.0)).xyz);

	if (interiors) {
		vec3 base = textureLod(albedo_tex, vec2(0.05), 0.0).rgb;
		vec3 wall_col = base * (1.0 + rough_noise * 0.45 * near) * (1.0 - smoothstep(0.55, 0.8, blot) * 0.18);
		ALBEDO = mix(wall_col, vec3(0.19, 0.14, 0.075), dust * 0.75);
		if (a.y < 0.7) {
			vec3 origin = MODEL_MATRIX[3].xyz;
			// عرض الواجهة وارتفاع المبنى من موضع المجسّم نفسه
			float width = 2.0 * abs(dot(wpos - origin, wn));
			float height = 2.0 * origin.y;
			float u = dot(wpos - origin, t) + width * 0.5;
			bool shop = wpos.y < 4.0;
			float cols = max(1.0, floor(width / (shop ? 4.8 : win_cell)));
			float cw = width / cols;
			float base_y = shop ? 0.0 : 4.4;
			float fh = shop ? 4.0 : 3.2;
			float row = floor((wpos.y - base_y) / fh);
			vec2 p = vec2(mod(u, cw), wpos.y - base_y - row * fh);
			bool valid = shop || (wpos.y > 4.4 && base_y + (row + 1.0) * fh < height - 0.5);
			vec2 lo = shop ? vec2(0.3, 0.15) : vec2(cw * win_side, win_low);
			vec2 hi = shop ? vec2(cw - 0.3, 3.0) : vec2(cw * (1.0 - win_side), win_high);
			vec2 aa = max(fwidth(vec2(u, wpos.y)), vec2(0.001));
			vec2 m2 = smoothstep(lo - aa, lo + aa, p) * (1.0 - smoothstep(hi - aa, hi + aa, p));
			float glass = valid ? m2.x * m2.y : 0.0;
			if (win_arch && !shop) {
				float radius = (hi.x - lo.x) * 0.5;
				vec2 q = p - vec2(cw * 0.5, hi.y - radius);
				if (q.y > 0.0) glass *= 1.0 - smoothstep(radius - 0.05, radius + 0.05, length(q));
			}
			// تفاصيل الحجر: مداميك وأفاريز وإطارات وعتبات النوافذ
			float fine = 1.0 - smoothstep(18.0, 55.0, length(VERTEX));
			float course = floor(wpos.y / 0.3);
			vec2 brick = vec2(u / 0.6 + mod(course, 2.0) * 0.5, wpos.y / 0.3);
			float mortar = max(step(fract(brick.y), 0.09), step(fract(brick.x), 0.045));
			ALBEDO *= 1.0 + ((hash(vec3(floor(brick), origin.x)) - 0.5) * 0.22 - mortar * 0.28) * fine * brick_amount;
			float corner = smoothstep(0.0, 0.55, min(u, width - u));
			ALBEDO = mix(min(base * 1.35, vec3(1.0)), ALBEDO, corner);
			float ledge = mod(wpos.y - 4.4, 3.2);
			if (wpos.y > 3.95 && (ledge > 3.0 || wpos.y < 4.4)) ALBEDO = min(base * 1.4, vec3(1.0));
			else if (wpos.y > 4.4 && ledge > 2.85) ALBEDO *= 0.6;
			if (valid && !shop) {
				bool frame = p.x > lo.x - 0.13 && p.x < hi.x + 0.13 && p.y > lo.y - 0.13 && p.y < hi.y + 0.13;
				bool sill = p.x > lo.x - 0.25 && p.x < hi.x + 0.25 && p.y > lo.y - 0.25 && p.y < lo.y;
				bool under = p.x > lo.x - 0.2 && p.x < hi.x + 0.2 && p.y > lo.y - 0.45 && p.y <= lo.y - 0.25;
				if (frame) ALBEDO = vec3(0.55, 0.52, 0.46);
				if (sill) ALBEDO = vec3(0.68, 0.65, 0.58);
				if (under) ALBEDO *= mix(1.0, 0.55, fine);
			}
			// شريط اللافتة فوق كل محل
			if (shop && wpos.y > 3.15 && wpos.y < 3.85 && p.x > 0.2 && p.x < cw - 0.2) {
				// نفس المعادلة في track.gd حتى يطابق الضوء لون اللوحة
				float n_id = floor(u / cw) + round(origin.x) * 3.0 + round(origin.z) * 5.0 + round(lnorm.x * 2.0 + lnorm.z) * 7.0;
				int ci = int(mod(n_id, 6.0));
				vec3 neon[6] = {vec3(1.0, 0.05, 0.35), vec3(0.0, 0.65, 1.0), vec3(1.0, 0.5, 0.02), vec3(0.1, 1.0, 0.3), vec3(0.55, 0.1, 1.0), vec3(1.0, 0.08, 0.04)};
				// خلفية اللوحة داكنة قليلاً وإطارها ساطع؛ الاسم الحقيقي يضاف بـ Label3D
				float frame = max(step(0.27, abs(wpos.y - 3.5)), step(cw * 0.5 - 0.32, abs(p.x - cw * 0.5)));
				ALBEDO = neon[ci] * 0.1;
				EMISSION = neon[ci] * mix(0.35, 1.7, frame);
			}
			if (glass > 0.0) {
				vec3 id = vec3(floor(u / cw), shop ? -1.0 : row, 0.0) + floor(vec3(origin.x, origin.z, wn.x * 5.0 + wn.z * 11.0));
				float kind = hash(id + 5.1);
				vec3 ray = normalize(wpos - CAMERA_POSITION_WORLD);
				vec3 rd = vec3(dot(ray, t), ray.y, -dot(ray, wn));
				float detail = 1.0 - smoothstep(45.0, 110.0, length(VERTEX));
				vec3 inside = room(p, rd, vec3(cw, fh - 0.2, shop ? 4.5 : 3.5), id, shop, detail);
				bool lit = shop || hash(id + 2.9) > 0.5;
				inside *= lit ? (shop ? 1.15 : 0.9) : 0.015;
				vec3 glass_albedo = vec3(0.01);
				float rough = 0.04;
				float metal = 0.0;
				if (!shop && kind < 0.3) {
					// ستارة بطيات، من جهة أو من الجهتين
					float x = (p.x - lo.x) / (hi.x - lo.x);
					float open = 0.15 + 0.3 * hash(id + 8.8);
					if (x < open || (kind < 0.15 && x > 1.0 - open)) {
						float fold = 0.75 + 0.25 * sin(p.x * 28.0) * detail;
						inside = palette(kind * 6.0) * fold * (lit ? 0.45 : 0.08);
					}
				}
				if (shop && kind < 0.3) {
					// محل مغلق بباب حديد مضلّع
					float slat = fract(p.y / 0.16);
					inside = vec3(0.0);
					glass_albedo = vec3(0.22, 0.23, 0.24) * mix(1.0, 0.55 + 0.6 * slat, detail) * (0.8 + rough_noise * 0.5);
					rough = 0.45;
					metal = 0.7;
				} else if (shop && (abs(p.x - cw * 0.5) < 0.05 || abs(p.y - 2.45) < 0.04)) {
					inside = vec3(0.02);
					glass_albedo = vec3(0.03);
				} else if (!shop && abs(p.x - cw * 0.5) < 0.035) {
					inside = vec3(0.02);
				}
				ALBEDO = mix(ALBEDO, glass_albedo, glass);
				EMISSION = inside * glass;
				ROUGHNESS = mix(ROUGHNESS, rough, glass);
				METALLIC = metal * glass;
				NORMAL = normalize(mix(NORMAL, normalize((VIEW_MATRIX * vec4(wn, 0.0)).xyz), glass));
			}
		}
	}
}
