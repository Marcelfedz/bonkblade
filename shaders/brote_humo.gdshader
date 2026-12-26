shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled, depth_draw_never;
// Wall of dark flames around the hole.
uniform sampler2D ruido : repeat_enable, filter_linear_mipmap;
uniform vec3 color : source_color = vec3(0.6, 0.3, 1.0);
uniform float abre = 1.0; uniform float semilla = 0.0;
void fragment() {
	float h = 1.0 - UV.y; float n = texture(ruido, vec2(UV.x * 3.0 + semilla, UV.y * 0.55 + TIME * 0.85)).r * 0.7 + texture(ruido, vec2(UV.x * 7.0 - semilla, UV.y * 1.1 + TIME * 1.4)).r * 0.3;
	float llama = n + 0.5 - h * 1.0; float a = smoothstep(0.2, 0.34, llama); float filo = 1.0 - smoothstep(0.24, 0.46, llama);
	ALBEDO = mix(vec3(0.03, 0.005, 0.07), color * 2.0 + 0.16, filo * 0.85); ALPHA = a * abre * 0.92;
}
