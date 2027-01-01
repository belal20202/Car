shader_type spatial;
render_mode unshaded, blend_mix, depth_draw_never, cull_disabled; // cull_disabled = DoubleSide

const vec3 BOX = vec3(36.0, 16.0, 36.0);
const vec3 VEL = vec3(1.2, -17.0, 0.6);
const float LENGTH = 0.32;
const float WIDTH = 0.007;
const float MIN_DIST = 3.0;
varying float fade;

void vertex() {
	// INSTANCE_CUSTOM: موضع عشوائي ثابت؛ الحركة كلها هنا على كرت الشاشة
	vec3 cam = CAMERA_POSITION_WORLD;
	vec3 centre = mod(INSTANCE_CUSTOM.xyz * BOX + VEL * TIME * (0.85 + INSTANCE_CUSTOM.w * 0.3) - cam + BOX * 0.5, BOX) - BOX * 0.5 + cam;
	vec3 axis = normalize(VEL);
	vec3 side = normalize(cross(axis, centre - cam)) * WIDTH;
	vec3 p = centre + side * VERTEX.x + axis * VERTEX.y * LENGTH;
	float d = length(centre - cam);
	fade = 1.0 - smoothstep(12.0, 18.0, d);
	// لا قطرة أقرب من 3 أمتار، ولا تحت الأرض
	if (d < MIN_DIST + LENGTH || centre.y < 0.2) p = cam;
	POSITION = PROJECTION_MATRIX * VIEW_MATRIX * vec4(p, 1.0);
}

void fragment() {
	ALBEDO = vec3(0.6, 0.7, 0.85);
	ALPHA = 0.3 * fade * (1.0 - abs(UV.y - 0.5) * 1.4);
}
