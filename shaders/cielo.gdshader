shader_type sky;
uniform vec3 alto : source_color = vec3(0.16, 0.42, 0.85); uniform vec3 medio : source_color = vec3(0.55, 0.8, 0.97); uniform vec3 bajo : source_color = vec3(0.92, 0.95, 0.98); uniform vec3 sol_c : source_color = vec3(1.0, 0.93, 0.75);
uniform float estrellas = 0.0; uniform float aurora = 0.0; uniform float luna = 0.0; uniform vec3 aurora_c : source_color = vec3(0.2, 1.0, 0.65); uniform sampler2D ruido : repeat_enable, filter_linear_mipmap;
void sky() {
	float y = EYEDIR.y; vec3 c = mix(medio, alto, smoothstep(0.08, 0.75, y)); c = mix(bajo, c, smoothstep(-0.12, 0.26, y));
	float d = max(0.0, dot(EYEDIR, LIGHT0_DIRECTION));
	c += sol_c * (pow(d, 9.0) * 0.28 + pow(d, 90.0) * 0.4); c = mix(c, sol_c * 2.2, smoothstep(0.9975, 0.9985, d) * (1.0 - luna));
	if (luna > 0.01) { float md = smoothstep(0.9905, 0.9912, d); float cr = texture(ruido, EYEDIR.xy * 2.6 + 0.2).r; c = mix(c, vec3(0.98, 0.95, 0.86) * mix(0.82, 1.15, smoothstep(0.35, 0.6, cr)), md * luna); c += luna * vec3(0.35, 0.38, 0.6) * pow(d, 60.0) * 0.5; }
	if (y > 0.02 && !AT_CUBEMAP_PASS) {
		vec2 p = EYEDIR.xz / (y + 0.18); float n = texture(ruido, p * 0.09 + TIME * 0.0012).r * 0.65 + texture(ruido, p * 0.27 - TIME * 0.0016).r * 0.35;
		float m = smoothstep(0.52, 0.72, n) * smoothstep(0.02, 0.25, y); c = mix(c, mix(bajo, sol_c, 0.35) * 1.05, m * 0.6);
		if (aurora > 0.01) {
			float o = texture(ruido, vec2(p.x * 0.10 + TIME * 0.004, 0.3)).r; float banda = p.y * 0.55 + (o - 0.5) * 3.2; float rayas = 0.55 + 0.45 * texture(ruido, vec2(p.x * 0.9 + TIME * 0.01, p.y * 0.02)).r;
			float b1 = exp(-pow((banda + 0.9) * 2.6, 2.0)) + 0.7 * exp(-pow((banda - 0.5) * 3.2, 2.0)) + 0.5 * exp(-pow((banda + 2.2) * 2.8, 2.0));
			c += aurora * b1 * rayas * mix(aurora_c, vec3(0.55, 0.35, 1.0), smoothstep(0.25, 0.8, y)) * smoothstep(0.04, 0.3, y) * 0.75;
		}
		vec3 g = floor(EYEDIR * 160.0); float h = fract(sin(dot(g, vec3(12.9, 78.2, 37.7))) * 43758.5);
		c += estrellas * step(0.9965, h) * (0.5 + 0.5 * sin(TIME * 2.0 + h * 900.0)) * smoothstep(0.1, 0.4, y) * (1.0 - m);
	}
	COLOR = c;
}
