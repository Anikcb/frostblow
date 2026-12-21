shader_type spatial;
render_mode cull_back;
// Fluffy fur: the same shape is drawn many times, each time a little bigger,
// and every layer keeps only small dots. Together the dots look like hairs.

uniform vec3 color : source_color = vec3(0.95);
uniform float hair_length = 0.035;
uniform float layers = 32.0;
uniform float density = 120.0;
uniform float comb = 1.0; // below 1 makes long strands that run downwards
uniform float curl = 0.0;
uniform float droop = 0.35;

varying vec3 root;
varying float height;

float hash(vec3 p) {
	p = fract(p * vec3(0.1031, 0.1030, 0.0973));
	p += dot(p, p.yxz + 33.33);
	return fract((p.x + p.y) * p.z);
}

void vertex() {
	height = float(INSTANCE_ID) / (layers - 1.0);
	root = VERTEX;
	float clump = 0.75 + 0.25 * sin(VERTEX.x * 61.0 + VERTEX.y * 47.0) * sin(VERTEX.z * 53.0 - VERTEX.y * 29.0);
	VERTEX += NORMAL * hair_length * height * clump;
	VERTEX.y -= droop * hair_length * height * height;
}

void fragment() {
	vec3 p = root;
	p.x += curl * height * sin(root.y * 95.0 + root.x * 30.0);
	p.y += curl * height * cos(root.x * 85.0 + root.z * 40.0);
	p *= density * vec3(1.0, comb, 1.0);
	// Shift every column of hairs, so they never line up in rows.
	p.y += 9.0 * hash(vec3(floor(p.x), 3.0, floor(p.z)));
	vec3 cell = floor(p);
	float random = hash(cell);
	vec3 middle = 0.5 + 0.35 * (vec3(random, hash(cell + 7.1), hash(cell + 3.7)) - 0.5);
	float away = length(fract(p) - middle);
	if (height > 0.0 && (away > 0.62 * (1.0 - height * 0.75) || height > 0.45 + 0.55 * random)) {
		discard;
	}
	float shade = mix(0.5, 1.0, pow(height, 0.6)) * mix(0.86, 1.06, random);
	float rim = pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), 3.0);
	ALBEDO = min(color * shade + color * rim * 0.15, vec3(1.0));
	ROUGHNESS = 0.75;
	SPECULAR = 0.25;
}
