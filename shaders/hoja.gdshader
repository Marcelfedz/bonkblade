shader_type spatial;
render_mode cull_disabled, diffuse_burley, specular_disabled;
global uniform vec3 heroe;
global uniform float viento;
global uniform float agujero;
uniform float vaiven = 0.16;
varying vec3 wp;
void vertex() {
	vec3 w = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	float s = sin(TIME * 1.3 + w.x * 0.35 + w.z * 0.28) + 0.5 * sin(TIME * 2.9 + w.x * 0.9 + w.y);
	VERTEX.x += s * vaiven * viento; VERTEX.z += s * vaiven * 0.6 * viento;
	wp = w;
}
void fragment() {
	// Whatever stands between the camera and the hero dissolves in a dither pattern.
	vec3 c = CAMERA_POSITION_WORLD; vec3 h = heroe + vec3(0.0, 1.2, 0.0); vec3 d = h - c; float L = length(d); d /= L;
	float t = dot(wp - c, d); float r = length(wp - c - d * t);
	float k = (t < L - 0.6) ? smoothstep(1.6 * agujero, 3.6 * agujero, r + max(0.0, t - L + 2.0)) : 1.0;
	k = min(k, smoothstep(1.5, 4.0, length(wp - c)));
	float n = fract(52.9829189 * fract(dot(floor(FRAGCOORD.xy), vec2(0.06711056, 0.00583715))));
	if (n > k + 0.02) discard;
	ALBEDO = COLOR.rgb; ROUGHNESS = 1.0;
	BACKLIGHT = COLOR.rgb * 0.35;
}
