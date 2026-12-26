shader_type spatial;
render_mode unshaded, blend_mix, cull_disabled, depth_draw_never, shadows_disabled;
// Slash: a crescent with a white edge and a coloured body that thins out behind it. UV.x = time along the swing, UV.y = inside (0) to edge (1).
uniform float cabeza = 0.0; uniform float cola = 0.55; uniform float vida = 1.0; uniform vec3 color : source_color = vec3(0.6, 0.85, 1.0);
uniform sampler2D ruido : repeat_enable, filter_linear_mipmap;
void fragment() {
	float edad = cabeza - UV.x; if (edad < 0.0) discard;
	float m = 1.0 - clamp(edad / cola, 0.0, 1.0);
	// Both ends are pointed: the inner side closes on the edge at the head and along the tail.
	float cuerpo = sqrt(smoothstep(0.0, 0.3, edad)) * smoothstep(0.0, 0.75, m); float dentro = 1.0 - cuerpo;
	float q = clamp((UV.y - dentro) / max(cuerpo, 0.001), 0.0, 1.0); float aa = fwidth(UV.y) * 1.5;
	float veta = texture(ruido, vec2(UV.x * 0.22 + 0.1, UV.y * 1.3)).r;
	float fuera = 1.0 - smoothstep(1.0 - aa, 1.0, UV.y); float relleno = smoothstep(0.0, 0.85, q); relleno *= mix(0.6, 1.1, veta);
	float filo = smoothstep(0.80, 0.93, q);
	vec3 vivo = color * color * 1.05 + color * 0.15;
	ALBEDO = mix(vivo, vec3(1.35), clamp(filo * (0.35 + 0.65 * m) + relleno * 0.18, 0.0, 1.0));
	ALPHA = clamp((relleno * 1.05 + filo * 0.6) * fuera * step(dentro, UV.y) * smoothstep(0.0, 0.22, m) * vida, 0.0, 0.97);
}
