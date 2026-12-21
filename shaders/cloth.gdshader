shader_type spatial;
render_mode cull_disabled;
// Velvet that glows softly at its edges, with optional woven patterns.

uniform vec3 color : source_color = vec3(0.6, 0.02, 0.03);
uniform vec3 sheen : source_color = vec3(1.0, 0.35, 0.3);
uniform vec3 thread : source_color = vec3(0.95, 0.75, 0.35);
uniform int pattern = 0; // 0 plain, 1 silver brocade, 2 marbled, 3 gold diamonds, 4 nordic band
uniform vec2 repeat = vec2(10.0, 8.0);

float hash(vec2 p) {
	vec3 q = fract(vec3(p.xyx) * 0.1031);
	q += dot(q, q.yzx + 33.33);
	return fract((q.x + q.y) * q.z);
}

float noise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = smoothstep(vec2(0.0), vec2(1.0), fract(p));
	return mix(mix(hash(i), hash(i + vec2(1, 0)), f.x), mix(hash(i + vec2(0, 1)), hash(i + vec2(1, 1)), f.x), f.y);
}

void fragment() {
	vec2 p = UV * repeat;
	float mask = 0.0;
	float glitter = hash(floor(UV * vec2(700.0, 420.0)));
	if (pattern == 1) {
		float wave = sin(TAU * p.x + 1.3 * sin(p.y * 2.1) + 0.7 * sin(p.y * 5.3));
		mask = smoothstep(0.35, 0.5, wave) * smoothstep(0.25, 0.4, noise(p * vec2(2.0, 1.6)));
		mask *= 0.45 + 0.55 * step(0.35, glitter);
	} else if (pattern == 2) {
		float line = sin(TAU * (p.x + 1.6 * noise(p * 0.9) + 0.6 * p.y));
		mask = smoothstep(-0.15, 0.15, line);
	} else if (pattern == 3) {
		vec2 cell = fract(vec2(p.x + p.y, p.x - p.y)) - 0.5;
		float edge = max(abs(cell.x), abs(cell.y));
		float flower = length(cell) - 0.13 - 0.05 * cos(4.0 * atan(cell.y, cell.x));
		mask = max(smoothstep(0.462, 0.478, edge), 1.0 - smoothstep(0.0, 0.02, flower));
	} else if (pattern == 4) {
		float zig = abs(fract(UV.x * repeat.x) - 0.5) * 2.0;
		float high = (UV.y - 0.6) * repeat.y;
		mask = 1.0 - smoothstep(0.1, 0.16, abs(high - zig));
		mask = max(mask, 1.0 - smoothstep(0.1, 0.16, abs(high - zig - 0.55)));
		mask = max(mask, 1.0 - smoothstep(0.05, 0.1, min(abs(high + 0.35), abs(high - 1.9))));
	}
	float nap = (0.92 + 0.16 * noise(UV * vec2(120.0, 60.0))) * (0.72 + 0.5 * noise(UV * vec2(26.0, 3.5)));
	float rim = pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), 2.5);
	ALBEDO = mix(color * nap + sheen * rim * 0.28, thread, mask);
	bool shiny = pattern == 1 || pattern == 3;
	METALLIC = shiny ? mask * 0.75 : 0.0;
	ROUGHNESS = mix(0.85, shiny ? 0.28 : 0.6, mask);
	SPECULAR = 0.25;
}
