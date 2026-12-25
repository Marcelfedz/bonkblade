shader_type spatial;
render_mode unshaded, shadows_disabled, blend_mix, depth_prepass_alpha;
uniform vec3 luz : source_color = vec3(1.0); uniform vec3 sombra : source_color = vec3(0.7, 0.78, 0.92); uniform vec3 sol = vec3(0.4, 0.8, 0.3); uniform vec3 lejos : source_color = vec3(0.8);
uniform sampler2D ruido : repeat_enable, filter_linear_mipmap;
varying vec3 wn; varying vec3 lp; varying float dist;
void vertex() {
	vec3 o = MODEL_MATRIX[3].xyz;
	VERTEX += NORMAL * 0.07 * sin(TIME * 0.35 + VERTEX.x * 1.3 + o.x);
	VERTEX.x += 1.2 * sin(TIME * 0.08 + o.z * 0.1);
	lp = VERTEX + o * 0.13; wn = normalize(mat3(MODEL_MATRIX) * NORMAL); dist = length((MODELVIEW_MATRIX * vec4(VERTEX, 1.0)).xyz);
}
float copos(vec2 p) { return texture(ruido, p * 0.11).r * 0.62 + texture(ruido, p * 0.33 + 0.4).r * 0.38 - 0.5; }
void fragment() {
	// Cotton relief: noise from two sides bends the normal, no triangle keeps its own flat colour.
	vec3 n = normalize(wn); float a = copos(lp.xy + TIME * 0.02), b = copos(lp.zy + 3.7), c1 = copos(lp.xz + 8.1);
	n = normalize(n + 1.5 * vec3(b, c1 * 0.7, a)); vec3 s = normalize(sol);
	float l = smoothstep(-0.65, 0.95, dot(n, s) + 0.18 * n.y);
	vec3 v = normalize(mat3(INV_VIEW_MATRIX) * VIEW); float cara = clamp(dot(normalize(wn), v), 0.0, 1.0);
	vec3 c = mix(sombra, luz, l); c += luz * 0.16 * pow(1.0 - cara, 2.5) * (0.4 + 0.6 * l);
	ALBEDO = mix(c, lejos, smoothstep(50.0, 260.0, dist) * 0.72);
	// Wispy outline instead of a hard polygon edge.
	ALPHA = smoothstep(4.0, 14.0, dist) * smoothstep(0.02, 0.42, cara + 0.55 * (a + b));
}
