shader_type spatial;
render_mode cull_disabled, specular_disabled;
global uniform vec3 heroe;
global uniform float viento;
uniform vec3 base : source_color; uniform vec3 punta : source_color;
varying float alto; varying float tono;
void vertex() {
	vec3 o = MODEL_MATRIX[3].xyz; alto = UV.y; tono = fract(sin(dot(o.xz, vec2(12.98, 78.2))) * 43758.5);
	float g = sin(TIME * 1.7 + o.x * 0.45 + o.z * 0.3) * 0.5 + sin(TIME * 3.7 + o.x * 1.3) * 0.2;
	vec3 off = vec3(0.16 * g * viento, 0.0, 0.1 * g * viento);
	vec2 d = o.xz - heroe.xz; float l = length(d);
	float p = (1.0 - smoothstep(0.2, 1.1, l)) * step(abs(o.y - heroe.y), 2.0);
	off.xz += normalize(d + 0.001) * p * 0.45; off.y -= p * 0.22;
	VERTEX += (inverse(mat3(MODEL_MATRIX)) * off) * alto * alto;
	NORMAL = vec3(0.0, 1.0, 0.0);
}
void fragment() { ALBEDO = mix(base, punta, alto) * (0.86 + 0.28 * tono); ROUGHNESS = 1.0; if (!FRONT_FACING) NORMAL = -NORMAL; }
