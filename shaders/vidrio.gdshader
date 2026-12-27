shader_type spatial;
render_mode cull_disabled, shadows_disabled, blend_add, unshaded, depth_draw_never;
// Glass seen mostly at its edges, with slow light running over it. "cupula": the dome also draws its brass grid.
uniform sampler2D ruido : repeat_enable, filter_linear_mipmap; uniform float cupula = 0.0; uniform vec3 color : source_color = vec3(0.45, 0.85, 1.0);
varying vec3 wp; varying vec3 wn;
void vertex() { wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; wn = normalize(mat3(MODEL_MATRIX) * NORMAL); }
void fragment() {
	float f = pow(1.0 - abs(dot(normalize(NORMAL), VIEW)), 3.0); float n = texture(ruido, wp.xz * 0.03 + vec2(wp.y * 0.02 + TIME * 0.012, 0.0)).r; float ray = smoothstep(0.60, 0.66, n) * 0.10;
	float reja = 0.0; if (cupula > 0.5) { vec2 g = vec2(UV.x * 18.0, UV.y * 12.0); vec2 d = abs(fract(g) - 0.5); vec2 w = fwidth(g); reja = max(smoothstep(0.5 - 0.020 - w.x, 0.5 - 0.020, d.x), smoothstep(0.5 - 0.015 - w.y, 0.5 - 0.015, d.y)); }
	ALBEDO = color * (f * 0.55 + ray + 0.015) + vec3(0.95, 0.72, 0.34) * reja * 0.20; ALPHA = smoothstep(2.5, 6.0, length(CAMERA_POSITION_WORLD - wp));
}
