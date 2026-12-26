shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled, depth_draw_never;
// Hole in the ground: black heart, matter swirling in, burning uneven rim.
uniform sampler2D ruido : repeat_enable, filter_linear_mipmap;
uniform vec3 color : source_color = vec3(0.6, 0.3, 1.0);
uniform float abre = 1.0; uniform float semilla = 0.0;
void fragment() {
	vec2 p = (UV - 0.5) * 2.0; float r = length(p); float a = atan(p.y, p.x) / 6.28318;
	float borde = texture(ruido, vec2(a * 2.0 + semilla, TIME * 0.18)).r - 0.5;
	float R = abre * (0.78 + borde * 0.32);
	float giro = texture(ruido, vec2(a * 3.0 + r * 1.6 + TIME * 0.35 + semilla, r * 0.7 + TIME * 0.5)).r;
	float dentro = 1.0 - smoothstep(R - 0.03, R, r); float q = r / max(R, 0.001);
	float brasa = smoothstep(0.62, 1.0, q) * dentro; float halo = (1.0 - smoothstep(R, R + 0.26, r)) * (1.0 - dentro);
	vec3 c = vec3(0.012, 0.0, 0.03) + color * smoothstep(0.5, 0.72, giro) * smoothstep(0.2, 0.9, q) * 0.75;
	c = mix(c, color * 1.7 + 0.18, pow(brasa, 2.5)); c = mix(c, color * 1.2, halo);
	ALBEDO = c; ALPHA = max(dentro, halo * halo * 0.7) * smoothstep(0.0, 0.12, abre);
}
