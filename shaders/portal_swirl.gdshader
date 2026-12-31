shader_type spatial;
render_mode unshaded, cull_disabled, blend_mix;

uniform vec4 portal_color : source_color = vec4(0.12, 0.67, 1.0, 1.0);

void fragment() {
	vec2 centered_uv = (UV - vec2(0.5)) * 2.0;
	float radial_distance = length(centered_uv);
	float angle = atan(centered_uv.y, centered_uv.x);
	float edge_fade = 1.0 - smoothstep(0.82, 1.0, radial_distance);
	float swirl = sin(radial_distance * 25.0 - TIME * 3.2 + angle * 4.0);
	float pulse = 0.76 + swirl * 0.14 + sin(TIME * 2.0) * 0.08;

	ALBEDO = portal_color.rgb * pulse;
	EMISSION = portal_color.rgb * (0.7 + pulse * 1.4);
	ALPHA = edge_fade * portal_color.a * 0.92;
}
