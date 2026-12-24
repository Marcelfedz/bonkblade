shader_type spatial;
render_mode cull_disabled, specular_schlick_ggx;
uniform sampler2D ruido : repeat_enable, filter_linear_mipmap;
varying vec3 wp; varying vec3 wn;
void vertex() { wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; wn = NORMAL; }
void fragment() {
	float cae = 1.0 - smoothstep(0.3, 0.8, abs(wn.y));
	vec2 a = mix(wp.xz * 0.22 + TIME * vec2(0.03, 0.02), vec2((wp.x + wp.z) * 0.35, wp.y * 0.05 + TIME * 0.42), cae);
	float n = texture(ruido, a).r * 0.6 + texture(ruido, a * 2.3 + 0.3).r * 0.4;
	float esp = smoothstep(0.54, 0.6, n) * mix(0.55, 1.0, cae);
	ALBEDO = mix(vec3(0.10, 0.52, 0.72), vec3(0.95, 1.0, 1.0), esp); ROUGHNESS = 0.12; SPECULAR = 0.6;
	EMISSION = ALBEDO * 0.12;
	ALPHA = mix(0.9, 0.9, cae) * smoothstep(-26.0, -6.0, wp.y);
}
