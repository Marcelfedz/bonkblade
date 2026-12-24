shader_type spatial;
// Dark suit with a glowing outline that drifts from cyan to pink.
void fragment() {
	float f = pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), 2.2); vec3 c = mix(vec3(0.05, 0.95, 0.9), vec3(1.0, 0.15, 0.75), 0.5 + 0.5 * sin(TIME * 1.4 + (INV_VIEW_MATRIX * vec4(VERTEX, 1.0)).y * 2.6));
	ALBEDO = vec3(0.07, 0.05, 0.15); ROUGHNESS = 0.35; EMISSION = c * (0.06 + 1.5 * f);
}
