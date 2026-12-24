shader_type spatial;
render_mode unshaded, blend_add, shadows_disabled, depth_draw_never;
uniform vec3 color : source_color = vec3(1.0, 0.8, 0.3); uniform float fuerza = 1.0;
void vertex() { VERTEX += NORMAL * 0.035; }
void fragment() { float f = pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), 1.6); ALBEDO = color * (0.25 + 1.5 * f) * (0.8 + 0.2 * sin(TIME * 14.0 + UV.y * 6.0)); ALPHA = fuerza * (0.18 + 0.8 * f); }
