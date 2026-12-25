shader_type spatial;
render_mode cull_disabled, unshaded, shadows_disabled;
// A sheet of falling lava. UV.x across, UV.y in metres from the lip. "abre" parts it like a curtain below "dintel".
uniform sampler2D ruido : repeat_enable, filter_linear_mipmap;
uniform float ancho = 6.0; uniform float capa = 0.0; uniform float abre = 0.0; uniform float dintel = 0.0; uniform float base = -35.0; uniform float tubo = 0.0;   // 1 = a jet shooting up, UV.y from its top
varying vec3 wp;
void vertex() { wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; float l = sin(TIME * 3.1 + UV.y * 0.55 + UV.x * 7.0 + capa * 2.0) * 0.10 * smoothstep(0.0, 6.0, UV.y); VERTEX += NORMAL * l; }
vec3 rampa(float x) { vec3 c = mix(vec3(0.10, 0.008, 0.004), vec3(0.72, 0.05, 0.006), smoothstep(0.05, 0.35, x)); c = mix(c, vec3(1.35, 0.33, 0.02), smoothstep(0.3, 0.6, x)); c = mix(c, vec3(1.9, 0.98, 0.24), smoothstep(0.58, 0.9, x)); return mix(c, vec3(2.1, 1.65, 0.85), smoothstep(0.9, 1.25, x)); }
void fragment() {
	float x = UV.x * ancho; float v = mix(UV.y, (1.0 - UV.y) * 5.0, tubo); float t = TIME * (1.0 + capa * 0.25) * mix(1.0, 2.6, tubo); float curva = (texture(ruido, vec2(x * 0.03 + capa * 0.37, v * 0.012 - t * 0.05)).r - 0.5) * 2.0;
	float hebra = texture(ruido, vec2((x + curva) * 0.115 + capa * 0.41, v * 0.013 - t * 0.21)).r; float fina = texture(ruido, vec2((x + curva * 1.6) * 0.41, v * 0.034 - t * 0.47)).r; float costra = texture(ruido, vec2(x * 0.17 + 0.5, v * 0.055 - t * 0.33 + capa)).r;
	float lado = mix(min(UV.x, 1.0 - UV.x) * 2.0, smoothstep(5.2, 2.2, v), tubo); float filo = lado + (fina - 0.5) * 0.75 + (hebra - 0.5) * 0.6; if (filo < 0.13 + capa * 0.30) discard;
	float calor = hebra * 0.95 + fina * 0.55 - 0.10 + lado * 0.18; calor -= smoothstep(0.56, 0.68, costra) * 0.50 * smoothstep(1.0, 9.0, v); calor += smoothstep(6.0, 0.0, wp.y - base) * 0.55 * (1.0 - tubo) + smoothstep(2.5, 0.0, v) * 0.25;
	if (abre > 0.001 && wp.y < dintel + (hebra - 0.5) * 1.8) { float c = abs(UV.x - 0.5) + (fina - 0.5) * 0.10; float hueco = abre * 0.36 * smoothstep(dintel + 0.4, dintel - 1.6, wp.y); if (c < hueco) discard; calor += smoothstep(hueco + 0.09, hueco, c) * 0.6; }
	ALBEDO = rampa(calor);
}
