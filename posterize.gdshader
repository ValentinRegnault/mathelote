shader_type spatial;
uniform sampler2D albedo_texture;
render_mode blend_mix, depth_draw_opaque, cull_back, diffuse_burley, specular_schlick_ggx;
uniform float alpha_scissor_threshold : hint_range(0.0, 1.0, 0.001);
// Palette (modifiable dans l'inspecteur)
uniform vec4 palette[5]: source_color;
uniform float point_size = 1.0;

void fragment()
{ 
	vec4 tex = texture(albedo_texture, UV * point_size);

	// Image supposée noir/blanc donc on prend un canal
	float gray = tex.r;

	// Découpage en bandes
	float step_size = 1.0 / float(palette.length());

	int index = int(floor(gray / step_size));

	// évite de sortir du tableau
	index = clamp(index, 0, palette.length() - 1);

	vec4 color = palette[index];

	ALBEDO = color.rgb;
	ALPHA = 1.0;
	ALPHA_SCISSOR_THRESHOLD = alpha_scissor_threshold;
}