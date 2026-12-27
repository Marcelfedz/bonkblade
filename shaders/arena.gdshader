shader_type spatial;
render_mode diffuse_burley, specular_disabled;
// Desert sand: wind ripples, big soft stains and a glint here and there. "flujo" makes it a slow whirlpool of quicksand.
uniform sampler2D ruido : repeat_enable, filter_linear_mipmap;
uniform vec3 tinte : source_color = vec3(1.0); uniform float flujo = 0.0; uniform vec2 centro = vec2(0.0);
varying vec3 wp;
void vertex() { wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }
float onda(vec2 p) { float n = texture(ruido, p * 0.018).r; float m = texture(ruido, p * 0.09 + 0.4).r; return sin((p.x * 0.85 + p.y * 0.5) * 2.6 + n * 22.0 + m * 5.0) * 0.5 * smoothstep(0.30, 0.55, n) + m * 0.8; }
void fragment() {
	vec2 p = wp.xz; if (flujo > 0.0) { vec2 d = p - centro; float r = length(d); float a = TIME * flujo * 0.35 / (1.0 + r * 0.03) + r * 0.02; p = mat2(vec2(cos(a), sin(a)), vec2(-sin(a), cos(a))) * d * (1.0 + 0.0) + centro; }
	float dist = length(CAMERA_POSITION_WORLD - wp); float e = 0.12 + dist * 0.004; float h = onda(p); float k = 0.34 * smoothstep(90.0, 12.0, dist); vec3 n = normalize(vec3((h - onda(p + vec2(e, 0.0))) * k / e, 1.0, (h - onda(p + vec2(0.0, e))) * k / e));
	vec3 g = normalize(cross(dFdy(wp), dFdx(wp))); vec3 vn = normalize((INV_VIEW_MATRIX * vec4(NORMAL, 0.0)).xyz); NORMAL = normalize((VIEW_MATRIX * vec4(normalize(vn + vec3(n.x, 0.0, n.z)), 0.0)).xyz);
	float man = texture(ruido, p * 0.011 + 0.2).r; vec3 c = COLOR.rgb * tinte * mix(0.80, 1.16, smoothstep(0.3, 0.7, man)) * (0.95 + 0.10 * h); float br = step(0.9965, fract(sin(dot(floor(wp.xz * 26.0), vec2(12.9898, 78.233))) * 43758.5453)) * smoothstep(18.0, 3.0, dist) * (0.5 + 0.5 * sin(TIME * 3.0 + wp.x * 9.0));
	ALBEDO = c; EMISSION = vec3(1.0, 0.92, 0.7) * br * 0.7; ROUGHNESS = 1.0;
}
