shader_type spatial;
render_mode unshaded, shadows_disabled, blend_mix, depth_draw_opaque;
uniform vec3 luz : source_color = vec3(1.0); uniform vec3 sombra : source_color = vec3(0.7, 0.78, 0.92); uniform vec3 sol = vec3(0.4, 0.8, 0.3); uniform vec3 lejos : source_color = vec3(0.8);
varying vec3 wn; varying float dist;
void vertex() {
	vec3 o = MODEL_MATRIX[3].xyz;
	VERTEX += NORMAL * 0.18 * sin(TIME * 0.35 + VERTEX.x + o.x);
	VERTEX.x += 1.2 * sin(TIME * 0.08 + o.z * 0.1);
	wn = normalize(mat3(MODEL_MATRIX) * NORMAL); dist = length((VIEW_MATRIX * MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz);
}
void fragment() {
	float l = smoothstep(-0.55, 0.85, dot(normalize(wn), normalize(sol)));
	vec3 c = mix(sombra, luz, l);
	ALBEDO = mix(c, lejos, smoothstep(50.0, 230.0, dist) * 0.8);
	ALPHA = smoothstep(4.0, 14.0, dist);
}
