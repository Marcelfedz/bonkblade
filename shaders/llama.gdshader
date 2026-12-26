shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled, depth_draw_never;
// One tongue of flame on a camera-facing quad. COLOR.a = age (1 new, 0 old).
uniform sampler2D ruido : repeat_enable, filter_linear_mipmap;
uniform vec3 color : source_color = vec3(1.0, 0.5, 0.15);
varying float edad; varying float azar;
void vertex() {
	edad = 1.0 - COLOR.a; azar = INSTANCE_CUSTOM.x + float(INSTANCE_ID) * 0.37;
	mat4 b = mat4(normalize(INV_VIEW_MATRIX[0]), normalize(INV_VIEW_MATRIX[1]), normalize(INV_VIEW_MATRIX[2]), MODEL_MATRIX[3]);
	float s = length(MODEL_MATRIX[0].xyz); float g = azar * 6.28 + TIME * (fract(azar * 7.1) - 0.5) * 5.0; mat2 r = mat2(vec2(cos(g), sin(g)), vec2(-sin(g), cos(g))); VERTEX.xy = r * VERTEX.xy * s; MODELVIEW_MATRIX = VIEW_MATRIX * b;
}
void fragment() {
	vec2 p = (UV - 0.5) * 2.0; float r = length(p); float n = texture(ruido, UV * 0.55 + vec2(azar, azar * 1.7 - TIME * 0.5)).r;
	float cuerpo = 1.0 - r + (n - 0.5) * 1.1 - edad * 0.62; if (cuerpo < 0.06) discard;
	float nucleo = smoothstep(0.25, 0.75, cuerpo) * (1.0 - smoothstep(0.25, 0.75, edad)); vec3 frio = color * color * 0.55;
	vec3 c = mix(color * 1.35, frio, smoothstep(0.45, 1.0, edad)); c = mix(c, mix(color, vec3(1.0), 0.7) * 1.5, nucleo);
	ALBEDO = c; ALPHA = smoothstep(0.06, 0.2, cuerpo) * (0.92 - 0.5 * smoothstep(0.55, 1.0, edad));
}
