shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, shadows_disabled, blend_mix;
// modo 0: shockwave ring. modo 1: danger zone that fills up. modo 2: danger cone.
uniform int modo = 0; uniform float t = 0.0; uniform vec3 color : source_color = vec3(1.0); uniform float medio = 3.14159;
void fragment() {
	vec2 p = (UV - 0.5) * 2.0; float r = length(p); float a = 0.0; vec3 c = color;
	if (modo == 0) { float w = mix(0.35, 0.05, t); a = smoothstep(t - w, t, r) * (1.0 - smoothstep(t, t + 0.02, r)) * (1.0 - t) * 1.3; }
	else {
		float ang = abs(atan(p.x, p.y)); float en = modo == 2 ? 1.0 - smoothstep(medio - 0.02, medio, ang) : 1.0;
		float lleno = 1.0 - smoothstep(t - 0.015, t, r); float aro = smoothstep(0.94, 0.955, r) * (1.0 - smoothstep(0.985, 1.0, r));
		a = en * (1.0 - smoothstep(0.985, 1.0, r)) * (0.16 + lleno * 0.34) + aro * en * 0.85; c = mix(color, vec3(1.0, 0.9, 0.7), aro * 0.4);
	}
	ALBEDO = c * 1.5; ALPHA = clamp(a, 0.0, 1.0);
}
