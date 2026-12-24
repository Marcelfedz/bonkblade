shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled, depth_draw_never;
uniform float fuerza = 0.5; uniform vec3 color : source_color = vec3(1.0);
void fragment() { float y = 1.0 - UV.y * 2.0; ALBEDO = color * 1.15; ALPHA = pow(clamp(UV.y * 2.0, 0.0, 1.0), 2.2) * fuerza * pow(abs(dot(NORMAL, VIEW)), 1.5); }
