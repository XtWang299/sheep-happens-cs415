shader_type spatial;
render_mode unshaded, cull_disabled, blend_mix, depth_draw_never;

void fragment() {
	vec2 p = UV * 2.0 - 1.0;
	float radius = length(p);
	float angle = atan(p.y, p.x);
	float arm = sin(angle * 3.0 + radius * 15.0 - TIME * 4.0);
	float stream = smoothstep(-0.22, 0.85, arm);
	float rim = smoothstep(0.72, 0.91, radius) * (1.0 - smoothstep(0.94, 1.0, radius));
	vec3 blue = vec3(0.12, 0.13, 0.43);
	vec3 teal = vec3(0.26, 0.92, 0.80);
	ALBEDO = mix(blue, teal, clamp(stream * 0.7 + rim, 0.0, 1.0));
	ALPHA = (1.0 - smoothstep(0.91, 1.0, radius)) * (0.67 + stream * 0.30);
}
