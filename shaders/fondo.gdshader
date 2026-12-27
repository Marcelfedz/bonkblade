shader_type spatial;
render_mode diffuse_burley, specular_disabled;
// Anything on the sea floor: vertex colours with a net of moving light on top, and the blue taking over with distance.
uniform sampler2D ruido : repeat_enable, filter_linear_mipmap; uniform sampler2D celdas : repeat_enable, filter_linear_mipmap; uniform float fuerza = 1.0;
varying vec3 wp; varying vec3 wn;
void vertex() { wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; wn = normalize(mat3(MODEL_MATRIX) * NORMAL); }
float red(vec2 p) { vec2 w = vec2(texture(ruido, p * 0.02 + TIME * 0.008).r, texture(ruido, p * 0.02 + 0.5 - TIME * 0.007).r) - 0.5; float a = texture(celdas, p * 0.033 + w * 0.22 + TIME * 0.006).r; float b = texture(celdas, p * 0.041 - w * 0.2 - TIME * 0.005).r; return pow(clamp(1.0 - min(a, b) * 2.6, 0.0, 1.0), 3.0); }
void fragment() { float up = clamp(wn.y, 0.0, 1.0); float d = length(CAMERA_POSITION_WORLD - wp); ALBEDO = COLOR.rgb * mix(0.86, 1.12, texture(ruido, wp.xz * 0.05).r); EMISSION = vec3(0.45, 0.95, 1.0) * red(wp.xz + wp.y * 0.6) * up * 0.34 * fuerza * smoothstep(120.0, 10.0, d); ROUGHNESS = 0.95; }
