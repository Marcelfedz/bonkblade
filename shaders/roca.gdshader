shader_type spatial;
render_mode diffuse_burley, specular_disabled;
// Cave rock: smooth shapes with relief from noise instead of facets, layered bands, and a warm glow near the lava.
global uniform vec3 heroe; global uniform float agujero;
uniform sampler2D ruido : repeat_enable, filter_linear_mipmap; uniform sampler2D celdas : repeat_enable, filter_linear_mipmap;
uniform float lava_y = -999.0; uniform vec3 lava_c : source_color = vec3(1.0, 0.32, 0.08);
varying vec3 wp; varying vec3 wn;
void vertex() { wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; wn = normalize(mat3(MODEL_MATRIX) * NORMAL); }
float tri(sampler2D s, vec3 p, vec3 b) { return texture(s, p.zy).r * b.x + texture(s, p.xz).r * b.y + texture(s, p.xy).r * b.z; }
void fragment() {
	vec3 c = CAMERA_POSITION_WORLD; vec3 hh = heroe + vec3(0.0, 1.2, 0.0); vec3 d = hh - c; float L = length(d); d /= L; float t = dot(wp - c, d); float r = length(wp - c - d * t);
	float k = (t < L - 0.6) ? smoothstep(1.6 * agujero, 3.6 * agujero, r + max(0.0, t - L + 2.0)) : 1.0; k = min(k, smoothstep(1.5, 4.0, length(wp - c))); float dit = fract(52.9829189 * fract(dot(floor(FRAGCOORD.xy), vec2(0.06711056, 0.00583715)))); if (dit > k + 0.02) discard;
	vec3 b = pow(abs(wn), vec3(3.0)); b /= b.x + b.y + b.z; float g = tri(ruido, wp * 0.043, b); float m = tri(ruido, wp * 0.15 + 0.3, b); float f = tri(ruido, wp * 0.52, b); float grieta = smoothstep(0.0, 0.13, tri(celdas, wp * 0.035 + (m - 0.5) * 0.10, b));
	float banda = sin((wp.y + (g - 0.5) * 9.0) * 1.35); float alto = g * 1.6 + m * 0.75 + f * 0.08 + grieta * 0.34 + smoothstep(-0.4, 0.5, banda) * 0.16;
	vec3 N = normalize(NORMAL); vec3 px = dFdx(VERTEX); vec3 py = dFdy(VERTEX); vec3 r1 = cross(py, N); vec3 r2 = cross(N, px); float det = dot(px, r1); vec3 gr = sign(det) * (dFdx(alto) * r1 + dFdy(alto) * r2); NORMAL = normalize(abs(det) * N - gr * 0.5);
	vec3 col = COLOR.rgb * mix(0.62, 1.34, smoothstep(0.32, 0.70, g * 0.45 + m * 0.40 + f * 0.15)) * mix(0.58, 1.0, grieta) * (1.0 + 0.10 * smoothstep(0.2, 0.9, banda)); ALBEDO = col; ROUGHNESS = 1.0;
	float cerca = exp(-max(0.0, wp.y - lava_y) * 0.075); EMISSION = lava_c * cerca * (0.055 + 0.50 * col) * (0.75 + 0.25 * sin(TIME * 0.9 + wp.x * 0.15 + wp.z * 0.11)) * mix(0.55, 1.0, grieta); 
}
