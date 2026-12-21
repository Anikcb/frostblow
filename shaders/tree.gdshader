shader_type spatial;
// Dark bark, with snow lying on every surface that faces the sky.

uniform vec3 bark : source_color = vec3(0.17, 0.13, 0.12);
uniform vec3 snow : source_color = vec3(0.93, 0.96, 1.0);

varying vec3 world_normal;

void vertex() {
	world_normal = normalize(MODEL_NORMAL_MATRIX * NORMAL);
}

void fragment() {
	float cover = smoothstep(0.45, 0.7, normalize(world_normal).y);
	ALBEDO = mix(bark, snow, cover);
	ROUGHNESS = 0.95;
}
