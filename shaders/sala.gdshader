shader_type spatial;
render_mode unshaded, cull_front, shadows_disabled, fog_disabled;
// Inside of the ball a secret room floats in: deep colour, drifting veils and slow stars.
uniform sampler2D ruido : repeat_enable, filter_linear_mipmap; uniform vec3 color : source_color = vec3(0.4, 0.6, 1.0); uniform vec3 fondo : source_color = vec3(0.05, 0.04, 0.12);
varying vec3 d;
void vertex() { d = normalize(VERTEX); }
void fragment() {
	vec2 u = vec2(atan(d.z, d.x) * 0.3183, d.y); float t = TIME * 0.01; float v = texture(ruido, vec2(u.x + t, u.y * 0.35 + texture(ruido, u * 0.5 - t).r * 0.4)).r; float w = texture(ruido, vec2(u.x * 2.0 - t * 1.6, u.y * 0.8 + 0.3)).r;
	vec3 c = mix(fondo, color * 0.55, smoothstep(0.42, 0.72, v) * 0.8) + color * pow(smoothstep(0.55, 0.75, w), 2.0) * 0.35; c += color * 0.35 * smoothstep(0.0, -0.8, d.y);
	vec2 g = vec2(u.x * 60.0, u.y * 38.0); vec2 k = floor(g); float h = fract(sin(dot(k, vec2(127.1, 311.7))) * 43758.5453); float s = smoothstep(0.12, 0.0, length(fract(g) - 0.5 - 0.3 * vec2(sin(h * 40.0), cos(h * 70.0)))) * step(0.86, h) * (0.5 + 0.5 * sin(TIME * (1.0 + h * 3.0) + h * 50.0)); ALBEDO = c + s * 1.4;
}
