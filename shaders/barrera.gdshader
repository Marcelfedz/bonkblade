shader_type spatial;
render_mode unshaded, blend_add, cull_disabled, depth_draw_never, shadows_disabled;
uniform float poder = 0.0; uniform vec3 color : source_color = vec3(0.35, 0.8, 1.0); uniform sampler2D ruido : repeat_enable, filter_linear_mipmap;
void fragment() {
	float n = texture(ruido, UV * vec2(1.2, 0.5) + vec2(TIME * 0.03, TIME * 0.09)).r;
	float v = pow(1.0 - UV.y, 0.0) * smoothstep(0.0, 0.5, UV.y) ; float l = smoothstep(0.46, 0.5, n) * (1.0 - smoothstep(0.5, 0.56, n));
	float lado = smoothstep(0.0, 0.06, UV.x) * smoothstep(0.0, 0.06, 1.0 - UV.x);
	ALBEDO = color * 0.8; ALPHA = poder * lado * v * (0.16 + l * 0.8 + pow(UV.y, 8.0) * 0.7);
}
