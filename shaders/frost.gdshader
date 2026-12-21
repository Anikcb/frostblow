shader_type canvas_item;
// Frost that creeps in from the screen edges when a snowman is close.

uniform float amount : hint_range(0.0, 1.0) = 0.0;
uniform sampler2D noise : repeat_enable;

void fragment() {
	vec2 from_middle = abs(UV - 0.5) * 2.0;
	float edge = max(pow(from_middle.x, 3.0), pow(from_middle.y, 3.0));
	float crystals = texture(noise, UV * vec2(3.0, 1.7)).r;
	float ice = smoothstep(1.0 - amount * 0.75, 1.25 - amount * 0.35, edge + crystals * 0.35);
	COLOR = vec4(mix(vec3(0.35, 0.65, 0.95), vec3(0.9, 0.97, 1.0), crystals), ice * 0.85 * step(0.001, amount));
}
