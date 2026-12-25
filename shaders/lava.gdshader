shader_type spatial;
render_mode specular_disabled;
uniform sampler2D ruido : repeat_enable, filter_linear_mipmap;
uniform float escala = 0.12; uniform float fuerza = 1.0; uniform vec3 c1 : source_color = vec3(0.93, 0.36, 0.06); uniform vec3 c2 : source_color = vec3(1.0, 0.81, 0.38);
varying vec3 wp;
void vertex() { wp = VERTEX; }
void fragment() {
	float n = texture(ruido, wp.xz * escala + wp.y * 0.07 + TIME * 0.025).r;
	vec3 c = mix(c1, c2, smoothstep(0.35, 0.68, n));
	ALBEDO = c * 0.3; EMISSION = c * (1.1 + 1.6 * n) * fuerza; ROUGHNESS = 1.0;
}
