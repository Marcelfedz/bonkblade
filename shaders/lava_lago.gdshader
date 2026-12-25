shader_type spatial;
render_mode specular_disabled;
// Lava lake: plates of dark crust drifting over the melt, brighter against the rock and under the falls.
uniform sampler2D ruido : repeat_enable, filter_linear_mipmap; uniform sampler2D celdas : repeat_enable, filter_linear_mipmap;
uniform sampler2D prof : hint_depth_texture, repeat_disable, filter_nearest;
uniform vec4 caidas[8];           // x, z, radius, on
varying vec3 wp;
void vertex() { wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }
vec3 rampa(float x) { vec3 c = mix(vec3(0.020, 0.006, 0.008), vec3(0.42, 0.018, 0.004), smoothstep(0.02, 0.34, x)); c = mix(c, vec3(1.25, 0.24, 0.015), smoothstep(0.28, 0.62, x)); c = mix(c, vec3(1.75, 0.80, 0.16), smoothstep(0.58, 0.92, x)); return mix(c, vec3(2.0, 1.45, 0.65), smoothstep(0.9, 1.3, x)); }
void fragment() {
	float t = TIME; vec2 p = wp.xz; float dist = length(CAMERA_POSITION_WORLD - wp);
	vec2 w = vec2(texture(ruido, p * 0.017 + t * 0.0035).r, texture(ruido, p * 0.017 + 0.41 - t * 0.003).r) - 0.5; vec2 q = p + w * 9.0 + t * vec2(0.16, 0.09); vec2 s = mat2(vec2(0.79, 0.61), vec2(-0.61, 0.79)) * (p + w * 6.0) + t * vec2(-0.11, 0.13);
	float placa = texture(celdas, q * 0.0115).r; float mini = texture(celdas, s * 0.034 + 0.2).r; float n = texture(ruido, q * 0.11).r; float zona = texture(ruido, p * 0.0085 + 0.23 + t * 0.0012).r;
	float hz = smoothstep(0.42, 0.68, zona); float g = 1.0 - smoothstep(0.0, mix(0.13, 0.42, hz), placa + (n - 0.5) * 0.12); float g2 = (1.0 - smoothstep(0.0, mix(0.10, 0.30, hz), mini + (n - 0.5) * 0.10)) * mix(0.34, 0.8, hz);
	vec4 z = INV_PROJECTION_MATRIX * vec4(SCREEN_UV * 2.0 - 1.0, texture(prof, SCREEN_UV).r, 1.0); float hay = max(0.0, VERTEX.z - z.z / z.w); float calor = max(g, g2) * (0.82 + 0.18 * sin(t * 0.7 + zona * 22.0)) + exp(-hay * 0.62) * (0.55 + n * 0.5);
	for (int i = 0; i < 8; i++) { if (caidas[i].w > 0.5) { float d = length(p - caidas[i].xy); float r = caidas[i].z; calor += smoothstep(r * 2.3, r * 0.35, d + (n - 0.5) * r) * 1.15 + smoothstep(0.62, 1.0, sin(d * 1.5 - t * 3.4 + n * 3.0)) * smoothstep(r * 3.6, r, d) * 0.4; } }
	calor += (texture(ruido, q * 0.33).r - 0.5) * 0.16 * smoothstep(90.0, 10.0, dist); vec3 e = rampa(calor);
	float bul = placa * 0.8 + n * 0.5; vec3 nn = normalize(vec3(-dFdx(bul) * 3.0, 1.0, -dFdy(bul) * 3.0)); NORMAL = normalize((VIEW_MATRIX * vec4(nn, 0.0)).xyz);
	ALBEDO = mix(vec3(0.060, 0.034, 0.042), vec3(0.125, 0.070, 0.074), n) * (1.0 - clamp(calor, 0.0, 1.0)); EMISSION = e + vec3(0.10, 0.012, 0.004) * (0.4 + n); ROUGHNESS = 0.95;
}
