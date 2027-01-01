shader_type spatial;
render_mode cull_disabled;

uniform sampler2D normal_tex : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D noise_tex : filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D reflection_tex : filter_linear, repeat_disable;

varying vec3 wpos;

void vertex() {
	wpos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

// حلقة ماء صغيرة في كل خلية، بتوقيت وموضع عشوائيين. تعيد (ميل السطح، شدة الحلقة)
vec3 ripple(vec2 p) {
	vec2 cell = floor(p);
	vec3 h = fract(sin(vec3(dot(cell, vec2(127.1, 311.7)), dot(cell, vec2(269.5, 183.3)), dot(cell, vec2(419.2, 371.9)))) * 43758.5453);
	float t = fract(TIME * 1.4 + h.z);
	vec2 d = fract(p) - (0.3 + h.xy * 0.4);
	float len = length(d);
	float x = (len - t * 0.28) / 0.025;
	float ring = exp(-x * x) * (1.0 - t);
	return vec3(d / max(len, 0.001) * ring * clamp(-x, -1.0, 1.0), ring);
}

void fragment() {
	// التفاصيل الدقيقة تتلاشى مع البعد حتى لا يرتجف المشهد
	float near = 1.0 - smoothstep(12.0, 60.0, length(VERTEX));
	float grain = texture(noise_tex, wpos.xz * 0.45).r - 0.5;
	float patches = smoothstep(0.52, 0.72, texture(noise_tex, wpos.xz * 0.018).r);
	float stains = smoothstep(0.6, 0.78, texture(noise_tex, wpos.zx * 0.055 + vec2(0.37)).r);
	float edge = smoothstep(0.75, 1.5, abs(UV.x - 1.5));
	float dust = edge * texture(noise_tex, wpos.xz * 0.07).r;
	// برك الماء: مناطق واسعة من الضجيج، وتتجمع أكثر قرب الحافة
	float puddle = smoothstep(0.54, 0.6, texture(noise_tex, wpos.xz * 0.028 + vec2(0.71, 0.13)).r + edge * 0.05);

	vec3 col = vec3(0.028, 0.028, 0.031) * (1.0 + grain * 1.3 * near);
	col = mix(col, col * 0.62, patches);
	col = mix(col, col * 0.5, stains);
	col = mix(col, vec3(0.11, 0.082, 0.045), dust * 0.4);
	ALBEDO = col * mix(0.7, 0.35, puddle);
	ROUGHNESS = mix(0.38, 0.04, puddle);
	SPECULAR = 0.25;

	vec2 n = texture(normal_tex, wpos.xz * 0.45).xy * 2.0 - 1.0;
	float bump = 0.45 * near * (1.0 - puddle);
	float ripple_fade = 1.0 - smoothstep(10.0, 35.0, length(VERTEX));
	vec3 rp = (ripple(wpos.xz * 1.7) + ripple(wpos.xz * 2.3 + vec2(17.3, 5.1))) * ripple_fade;
	vec3 world_n = normalize(vec3(n.x * bump + rp.x * 1.2, 1.0, n.y * bump + rp.y * 1.2));
	NORMAL = normalize((VIEW_MATRIX * vec4(world_n, 0.0)).xyz);

	// انعكاس أقوى كلما كانت النظرة مائلة (البعيد)
	float ndv = clamp(dot(VIEW, normalize((VIEW_MATRIX * vec4(0.0, 1.0, 0.0, 0.0)).xyz)), 0.0, 1.0);
	float fresnel = pow(1.0 - ndv, 4.0);
	vec2 uv = vec2(SCREEN_UV.x, 1.0 - SCREEN_UV.y);
	uv += n * 0.007 * near * (1.0 - puddle);
	uv += rp.xy * 0.012;
	vec3 sharp = textureLod(reflection_tex, uv, 0.0).rgb;
	// خارج البرك: عينات ممدودة رأسياً بأوزان متدرجة
	vec3 soft = vec3(0.0);
	float total = 0.0;
	float shift = fract(sin(dot(floor(wpos.xz * 9.0), vec2(12.9898, 78.233))) * 43758.5453) - 0.5;
	for (int i = -5; i <= 5; i++) {
		float k = (float(i) + shift * 0.35 * near) / 5.0;
		float w = 1.0 - abs(k) * 0.75;
		soft += textureLod(reflection_tex, uv + vec2(n.x * 0.004, k * 0.09), 0.0).rgb * max(w, 0.0);
		total += max(w, 0.0);
	}
	vec3 reflected = mix(soft / total, sharp, puddle);
	float strength = mix(mix(0.1, 0.28, puddle), mix(0.65, 0.95, puddle), fresnel);
	EMISSION = reflected * strength * (1.0 - dust * 0.5) + (reflected * 0.8 + vec3(0.02, 0.025, 0.035)) * rp.z * mix(0.5, 1.0, puddle);
}
