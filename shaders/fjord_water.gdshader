shader_type spatial;

uniform sampler2D water_tex : source_color, repeat_enable, filter_linear_mipmap;
uniform float wave_speed : hint_range(0.0, 2.0) = 0.35;
uniform float wave_strength : hint_range(0.0, 0.05) = 0.012;
uniform float uv_scale : hint_range(1.0, 20.0) = 6.0;

void fragment() {
	vec2 uv = UV * uv_scale;
	uv.x += sin(uv.y * 4.0 + TIME * wave_speed * 2.0) * wave_strength;
	uv.y += cos(uv.x * 3.0 + TIME * wave_speed * 1.5) * wave_strength;
	vec4 col = texture(water_tex, uv);
	ALBEDO = col.rgb;
	ROUGHNESS = 0.35;
}
