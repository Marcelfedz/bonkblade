shader_type spatial;
render_mode cull_disabled, specular_schlick_ggx;
// Lakes, pools and waterfalls. Waves come from three layers turned against each other, so nothing repeats in sight.
uniform sampler2D ruido : repeat_enable, filter_linear_mipmap;
uniform sampler2D prof : hint_depth_texture, repeat_disable, filter_nearest;
uniform vec3 hondo : source_color = vec3(0.03, 0.17, 0.33); uniform vec3 claro : source_color = vec3(0.10, 0.52, 0.66); uniform vec3 cielo : source_color = vec3(0.6, 0.75, 0.9);
uniform float orilla = 0.0;       // 1 = a lake: foam wherever something stands in it
uniform float ola = 1.0;
varying vec3 wp; varying vec3 wn;
void vertex() { wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; wn = normalize(mat3(MODEL_MATRIX) * NORMAL); }
float alt(vec2 p) {
	float t = TIME; vec2 q = mat2(vec2(0.80, 0.60), vec2(-0.60, 0.80)) * p; vec2 s = mat2(vec2(0.31, -0.95), vec2(0.95, 0.31)) * p;
	return texture(ruido, p * 0.021 + t * vec2(0.006, 0.004)).r * 0.5 + texture(ruido, q * 0.053 - t * vec2(0.010, 0.007)).r * 0.32 + texture(ruido, s * 0.17 + t * vec2(0.021, -0.016)).r * 0.18;
}
void fragment() {
	float cae = 1.0 - smoothstep(0.3, 0.8, abs(wn.y));
	if (cae > 0.5) {
		vec2 a = vec2((wp.x + wp.z) * 0.22, wp.y * 0.022 + TIME * 0.34); float n = texture(ruido, a).r * 0.55 + texture(ruido, a * vec2(3.1, 2.2) + 0.3).r * 0.45; float e = smoothstep(0.42, 0.66, n);
		ALBEDO = mix(claro * 0.9, vec3(0.93, 0.98, 1.0), e); EMISSION = ALBEDO * 0.16; ROUGHNESS = 0.35; ALPHA = mix(0.62, 0.95, e) * smoothstep(-26.0, -6.0, wp.y);
	} else {
		float dist = length(CAMERA_POSITION_WORLD - wp); float e = 0.35 + dist * 0.004; float h = alt(wp.xz); float hx = alt(wp.xz + vec2(e, 0.0)); float hz = alt(wp.xz + vec2(0.0, e));
		float k = 3.4 * ola * mix(1.0, 0.45, smoothstep(30.0, 220.0, dist)); vec3 n = normalize(vec3((h - hx) / e * k, 1.0, (h - hz) / e * k)); vec3 v = normalize(CAMERA_POSITION_WORLD - wp);
		float fr = 0.03 + 0.97 * pow(1.0 - clamp(dot(n, v), 0.0, 1.0), 5.0); float hay = 6.0;
		if (orilla > 0.5) { vec4 q = INV_PROJECTION_MATRIX * vec4(SCREEN_UV * 2.0 - 1.0, texture(prof, SCREEN_UV).r, 1.0); hay = max(0.0, VERTEX.z - q.z / q.w) * abs(dot(v, vec3(0.0, 1.0, 0.0)) * 0.8 + 0.2); }
		float somero = exp(-hay * 0.28) * orilla; vec3 c = mix(hondo, claro, clamp(somero + smoothstep(0.47, 0.72, h) * 0.55, 0.0, 1.0));
		float m = texture(ruido, wp.xz * 0.19 + TIME * 0.012).r; float borde = orilla * smoothstep(0.02, 0.14, (1.0 - hay / mix(0.85, 0.22, smoothstep(35.0, 140.0, dist))) + (m - 0.5) * 1.5 - 0.28); float anillo = orilla * smoothstep(0.80, 0.97, sin(hay * 3.4 - TIME * 1.1 + m * 5.0)) * smoothstep(2.2, 0.4, hay) * 0.4 * smoothstep(80.0, 30.0, dist);
		float cresta = smoothstep(0.615, 0.66, h + (m - 0.5) * 0.10) * 0.22 * smoothstep(150.0, 20.0, dist); float esp = clamp(max(max(borde, anillo), cresta), 0.0, 1.0);
		ALBEDO = mix(c, vec3(0.9, 0.96, 1.0), esp); EMISSION = cielo * fr * 0.75 * (1.0 - esp) + c * 0.10; ROUGHNESS = mix(0.13, 0.7, esp); SPECULAR = 0.55; NORMAL = normalize((VIEW_MATRIX * vec4(n, 0.0)).xyz); ALPHA = mix(1.0, smoothstep(0.0, 0.22, hay), orilla) * 0.96;
	}
}
