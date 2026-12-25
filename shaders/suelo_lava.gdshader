shader_type spatial;
render_mode specular_disabled;
// Volcanic ground: melt showing through cracks, drawn per pixel so its edges follow the rock and not the triangles.
uniform sampler2D ruido : repeat_enable, filter_linear_mipmap; uniform sampler2D celdas : repeat_enable, filter_linear_mipmap;
uniform vec3 c1 : source_color; uniform vec3 c2 : source_color; uniform vec3 roca : source_color = vec3(0.16, 0.10, 0.15);
uniform bool fijo = false;        // faces painted as lava in the model: use plain rock underneath
uniform vec2 centro = vec2(0.0);  // the paved middle stays cold
varying vec3 wp; varying vec3 wn;
void vertex() { wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; wn = normalize(mat3(MODEL_MATRIX) * NORMAL); }
void fragment() {
	vec2 p = abs(wn.y) > 0.5 ? wp.xz : vec2(wp.x + wp.z, wp.y * 1.4); vec2 w = vec2(texture(ruido, p * 0.06 + TIME * 0.004).r, texture(ruido, p * 0.06 + 0.4 - TIME * 0.003).r) - 0.5;
	float n = texture(ruido, p * 0.13).r; float zona = texture(ruido, p * 0.021 + 0.61).r; float c = texture(celdas, p * 0.050 + w * 0.22).r; float m = smoothstep(0.49, 0.64, zona) * smoothstep(4.2, 7.5, length(wp.xz - centro));
	if (abs(wn.y) <= 0.5) m = smoothstep(0.50, 0.60, zona);
	float ancho = mix(0.02, 0.17, m) * m; float g = m * (1.0 - smoothstep(ancho * 0.35, ancho + 0.03, c + (n - 0.5) * 0.09)); float halo = m * (1.0 - smoothstep(0.0, ancho + 0.26, c)) * 0.55; float pulso = 0.85 + 0.15 * sin(TIME * 1.1 + zona * 30.0);
	vec3 base = fijo ? roca : COLOR.rgb; ALBEDO = base * mix(0.82, 1.12, n) * (1.0 - halo * 0.7) * (1.0 - g); EMISSION = (mix(c1 * 0.8, c2, smoothstep(0.45, 1.0, g)) * g * 1.2 + c1 * halo * 0.42) * pulso; ROUGHNESS = 0.95;
}
