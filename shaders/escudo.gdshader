shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled, depth_draw_never, blend_mix;
// Hexagonal force field: bright rim, plates that flicker, ripple from the last blow, dissolves in and out.
uniform float poder = 1.0; uniform vec3 golpe = vec3(0.0, 1.0, 0.0); uniform float onda = 9.0; uniform float aviso = 0.0;
varying vec3 np;
float hexa(vec2 p, out vec2 id) { const vec2 s = vec2(1.0, 1.7320508); vec4 c = floor(vec4(p, p - vec2(0.5, 1.0)) / s.xyxy) + 0.5; vec4 h = vec4(p - c.xy * s, p - (c.zw + 0.5) * s); vec2 r; if (dot(h.xy, h.xy) < dot(h.zw, h.zw)) { r = h.xy; id = c.xy; } else { r = h.zw; id = c.zw + 0.5; } r = abs(r); return max(dot(r, s * 0.5), r.x); }
void vertex() { np = normalize(VERTEX); }
void fragment() {
	vec3 n = normalize(np); vec2 uv = vec2(atan(n.x, n.z) * 2.228, n.y * 3.4) * 1.0 + vec2(TIME * 0.12, 0.0); vec2 id; float h = hexa(uv, id); float linea = smoothstep(0.42, 0.49, h);
	float f = pow(1.0 - abs(dot(NORMAL, VIEW)), 2.4); float r = fract(sin(dot(id, vec2(12.98, 78.23))) * 43758.5); float late = pow(0.5 + 0.5 * sin(TIME * 2.2 + r * 6.28), 6.0);
	float d = acos(clamp(dot(n, normalize(golpe)), -1.0, 1.0)); float o = exp(-pow((d - onda * 3.4) * 4.5, 2.0)) * exp(-onda * 2.2); float barrido = exp(-pow((n.y - (fract(TIME * 0.35) * 2.6 - 1.3)) * 7.0, 2.0));
	vec3 c = mix(vec3(0.16, 0.55, 1.0), vec3(0.65, 0.95, 1.0), clamp(f + linea * 0.4 + o, 0.0, 1.0)); c = mix(c, vec3(1.0, 0.45, 0.35), aviso);
	float a = f * 0.75 + linea * (0.16 + 0.55 * f + 0.5 * barrido + o) + late * 0.10 + o * 0.7 + 0.035;
	float dis = smoothstep(r * 0.75, r * 0.75 + 0.25, poder); ALBEDO = c * (1.0 + 0.9 * o + 0.35 * f); ALPHA = clamp(a, 0.0, 0.95) * dis;
}
