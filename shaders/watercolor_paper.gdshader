shader_type canvas_item;

uniform sampler2D screen_texture : hint_screen_texture, filter_linear_mipmap;
uniform sampler2D paper_texture : repeat_enable, filter_linear;
uniform float paper_strength : hint_range(0.0, 0.4) = 0.10;
uniform float tile_scale = 3.0;
uniform float vignette_strength : hint_range(0.0, 0.5) = 0.15;

void fragment() {
	vec4 screen_col = texture(screen_texture, SCREEN_UV);
	vec4 paper_col = texture(paper_texture, SCREEN_UV * tile_scale);
	vec3 blended = mix(screen_col.rgb, screen_col.rgb * paper_col.rgb, paper_strength);
	float dist = distance(UV, vec2(0.5));
	float vignette = smoothstep(0.45, 0.88, dist) * vignette_strength;
	blended *= (1.0 - vignette);
	COLOR = vec4(blended, 1.0);
}
