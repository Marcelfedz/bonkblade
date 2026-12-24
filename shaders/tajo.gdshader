shader_type spatial;
render_mode unshaded, blend_mix, cull_disabled, depth_draw_never, shadows_disabled;
// Slash = streak texture x fading mask. UV.x = time along the swing, UV.y = hilt (0) to tip (1).
uniform float cabeza = 0.0; uniform float cola = 0.55; uniform float vida = 1.0; uniform vec3 color : source_color = vec3(0.6, 0.85, 1.0);
uniform sampler2D ruido : repeat_enable, filter_linear_mipmap;
void fragment() {
	float edad = cabeza - UV.x; if (edad < 0.0) discard;
	float mascara = pow(1.0 - clamp(edad / cola, 0.0, 1.0), 1.1);
	float veta = smoothstep(0.36, 0.64, texture(ruido, vec2(UV.x * 0.16 + 0.1, UV.y * 1.9)).r);
	// The tail also gets thinner: it retreats towards the tip.
	float dentro = mix(0.72, 0.08, mascara); float filo = smoothstep(dentro, dentro + 0.35, UV.y) * (1.0 - smoothstep(0.975, 1.0, UV.y));
	float borde = smoothstep(0.84, 0.95, UV.y); float frente = 1.0 - smoothstep(0.0, 0.14, edad);
	float a = filo * smoothstep(0.0, 0.35, mascara) * (0.38 + 0.5 * veta + borde + frente * 0.6) * vida;
	vec3 vivo = color * color * 1.05 + color * 0.12;
	ALBEDO = mix(vivo, vec3(1.3), clamp(borde * 0.85 * mascara + frente * 0.55 + veta * 0.35 * mascara, 0.0, 1.0)); ALPHA = clamp(a, 0.0, 0.97);
}
