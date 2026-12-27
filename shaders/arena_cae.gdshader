shader_type spatial;
render_mode cull_disabled, shadows_disabled, specular_disabled;
// Sand pouring out of a wall. UV.x across, UV.y in metres from the lip.
uniform sampler2D ruido : repeat_enable, filter_linear_mipmap; uniform vec3 color : source_color = vec3(0.92, 0.72, 0.42); uniform float alto = 40.0;
void fragment() {
	float t = TIME; float a = texture(ruido, vec2(UV.x * 0.9, UV.y * 0.012 - t * 0.26)).r; float b = texture(ruido, vec2(UV.x * 3.3 + 0.4, UV.y * 0.03 - t * 0.55)).r;
	float lado = min(UV.x, 1.0 - UV.x) * 2.0; float d = lado * 1.5 + (a - 0.5) * 1.5 + (b - 0.5) * 0.9 - smoothstep(0.0, alto, UV.y) * 0.25; if (d < 0.22 + 0.3 * fract(52.9829189 * fract(dot(floor(FRAGCOORD.xy), vec2(0.06711056, 0.00583715))))) discard;
	ALBEDO = color * mix(0.72, 1.18, a * 0.6 + b * 0.5); EMISSION = color * 0.10; ROUGHNESS = 1.0;
}
