shader_type spatial;
render_mode specular_disabled;
uniform sampler2D ruido : repeat_enable, filter_linear_mipmap; uniform sampler2D celdas : repeat_enable, filter_linear_mipmap;
uniform float escala = 0.12; uniform float fuerza = 1.0; uniform vec3 c1 : source_color = vec3(0.93, 0.36, 0.06); uniform vec3 c2 : source_color = vec3(1.0, 0.81, 0.38);
varying vec3 wp;
void vertex() { wp = VERTEX; }
void fragment() {
	// Cooler skin with bright cracks, drifting slowly.
	vec2 p = wp.xz + wp.y * vec2(0.55, 0.35); vec2 w = vec2(texture(ruido, p * 0.09 + TIME * 0.011).r, texture(ruido, p * 0.09 + 0.4 - TIME * 0.009).r) - 0.5; float n = texture(ruido, p * escala + w * 0.25 + TIME * 0.018).r;
	float g = 1.0 - smoothstep(0.0, 0.34, texture(celdas, p * 0.085 + w * 0.35).r + (n - 0.5) * 0.25); float k = clamp(g + smoothstep(0.50, 0.72, n) * 0.75, 0.0, 1.0);
	vec3 c = mix(c1 * vec3(0.42, 0.22, 0.25), c1, smoothstep(0.0, 0.45, k)); c = mix(c, c2, smoothstep(0.45, 1.0, k));
	ALBEDO = c * 0.25; EMISSION = c * (0.75 + 1.5 * k) * fuerza; ROUGHNESS = 1.0;
}
