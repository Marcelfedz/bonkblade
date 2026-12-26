shader_type spatial;
render_mode unshaded, shadows_disabled;
// Black orb: boils, with a burning rim, and tears itself apart at the end (rompe 0..1).
uniform sampler2D ruido : repeat_enable, filter_linear_mipmap;
uniform vec3 color : source_color = vec3(0.6, 0.3, 1.0);
uniform float rompe = 0.0; uniform float semilla = 0.0;
varying vec3 q;
void vertex() { q = NORMAL; float n = textureLod(ruido, NORMAL.xy * 0.45 + NORMAL.z * 0.3 + vec2(TIME * 0.35 + semilla, TIME * 0.2), 1.0).r - 0.5; VERTEX += NORMAL * (n * 0.42 + rompe * 0.5); }
void fragment() {
	float f = pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), 2.2); float n = texture(ruido, q.xy * 0.5 + q.z * 0.35 + vec2(-TIME * 0.3, TIME * 0.22 + semilla)).r;
	float corte = mix(-0.1, 0.85, rompe); if (n < corte) discard;
	float filo = rompe > 0.0 ? 1.0 - smoothstep(corte, corte + 0.09, n) : 0.0;
	ALBEDO = vec3(0.012, 0.0, 0.03) + color * (f * 1.7 + smoothstep(0.6, 0.72, n) * 0.55) + (color + 0.35) * filo * 1.6;
}
