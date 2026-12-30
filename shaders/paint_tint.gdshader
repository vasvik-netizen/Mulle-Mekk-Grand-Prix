shader_type spatial;
render_mode cull_disabled, depth_prepass_alpha;

uniform sampler2D albedo_tex : source_color, filter_linear_mipmap_anisotropic;
uniform vec4 paint_color : source_color = vec4(1.0, 1.0, 1.0, 1.0);
uniform float ink_threshold : hint_range(0.0, 0.5) = 0.22;

void fragment() {
	vec4 tex = texture(albedo_tex, UV);
	if (tex.a < 0.5) {
		discard;
	}
	float luma = dot(tex.rgb, vec3(0.299, 0.587, 0.114));
	float mask = smoothstep(ink_threshold, ink_threshold + 0.12, luma);
	ALBEDO = mix(tex.rgb, tex.rgb * paint_color.rgb, mask);
}
