shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled, depth_draw_never;
// Fire whirl: streaks of noise winding up a cone.
uniform sampler2D ruido : repeat_enable, filter_linear_mipmap;
uniform vec3 color : source_color = vec3(1.0, 0.5, 0.15); uniform float semilla = 0.0; uniform float alto = 6.4;
varying float alt;
void vertex() { float h = VERTEX.y / alto + 0.5; alt = h; VERTEX.x += sin(TIME * 5.0 + h * 5.0 + semilla * 9.0) * 0.28 * h; VERTEX.z += cos(TIME * 4.3 + h * 4.0) * 0.28 * h; }
void fragment() {
	float h = alt; float n = texture(ruido, vec2(UV.x * 2.0 + h * 1.1 + semilla, h * 0.55 - TIME * 0.75)).r * 0.65 + texture(ruido, vec2(UV.x * 5.0 + h * 2.0, h * 1.3 - TIME * 1.2 + semilla)).r * 0.35;
	float a = smoothstep(0.34, 0.46, n - smoothstep(0.7, 1.0, h) * 0.35); float q = smoothstep(0.5, 0.68, n);
	ALBEDO = mix(color * color * 0.9 + color * 0.25, mix(color, vec3(1.0, 0.95, 0.7), 0.4) * 1.45, q); ALPHA = a * 0.88;
}
