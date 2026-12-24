shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled, depth_draw_never;
uniform sampler2D ruido : repeat_enable, filter_linear_mipmap;
void fragment() {
	vec2 p = (UV - 0.5) * 2.0; float r = length(p); float a = atan(p.y, p.x) / 6.28318;
	float n = texture(ruido, vec2(a * 2.0 + r * 0.9 - TIME * 0.12, r * 0.5 - TIME * 0.25)).r;
	vec3 c = mix(vec3(0.10, 0.12, 0.55), vec3(0.35, 0.95, 1.0), smoothstep(0.38, 0.62, n)); c = mix(c, vec3(1.3), smoothstep(0.35, 0.0, r) * 0.8 + smoothstep(0.66, 0.72, n));
	ALBEDO = c * 1.1; ALPHA = (1.0 - smoothstep(0.93, 1.0, r)) * 0.95;
}
