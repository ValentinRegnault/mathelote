// NOTE: Shader automatically converted from Godot Engine 4.6.stable's StandardMaterial3D.

shader_type spatial;
render_mode blend_mix, depth_draw_always, cull_back, diffuse_burley, specular_schlick_ggx;

group_uniforms grey_remapping;
uniform float input_min_grey : hint_range(0.0, 255.0) = 200.0;
uniform float input_max_grey : hint_range(0.0, 255.0) = 255.0;
uniform float output_min_grey : hint_range(0.0, 255.0) = 240.0;
uniform float output_max_grey : hint_range(0.0, 255.0) = 255.0;

group_uniforms default_material_params;
uniform vec4 albedo : source_color;
uniform sampler2D texture_albedo : source_color, filter_linear_mipmap, repeat_enable;
uniform ivec2 albedo_texture_size;
uniform float point_size : hint_range(0.1, 128.0, 0.1);

uniform float roughness : hint_range(0.0, 1.0);
uniform sampler2D texture_metallic : hint_default_white, filter_linear_mipmap, repeat_enable;
uniform vec4 metallic_texture_channel;
uniform sampler2D texture_roughness : hint_roughness_r, filter_linear_mipmap, repeat_enable;

uniform float specular : hint_range(0.0, 1.0, 0.01);
uniform float metallic : hint_range(0.0, 1.0, 0.01);

uniform sampler2D texture_emission : source_color, hint_default_black, filter_linear_mipmap, repeat_enable;
uniform vec4 emission : source_color;
uniform float emission_energy : hint_range(0.0, 100.0, 0.01);

uniform sampler2D texture_refraction : filter_linear_mipmap, repeat_enable;
uniform float refraction : hint_range(-1.0, 1.0, 0.001);
uniform vec4 refraction_texture_channel;
uniform sampler2D screen_texture : hint_screen_texture, repeat_disable, filter_linear_mipmap;
uniform sampler2D depth_texture : hint_depth_texture, repeat_disable, filter_nearest;

uniform sampler2D texture_normal : hint_roughness_normal, filter_linear_mipmap, repeat_enable;
uniform float normal_scale : hint_range(-16.0, 16.0);

uniform sampler2D texture_bent_normal : hint_roughness_normal, filter_linear_mipmap, repeat_enable;

uniform float rim : hint_range(0.0, 1.0, 0.01);
uniform float rim_tint : hint_range(0.0, 1.0, 0.01);
uniform sampler2D texture_rim : hint_default_white, filter_linear_mipmap, repeat_enable;

uniform float clearcoat : hint_range(0.0, 1.0, 0.01);
uniform float clearcoat_roughness : hint_range(0.0, 1.0, 0.01);
uniform sampler2D texture_clearcoat : hint_default_white, filter_linear_mipmap, repeat_enable;

uniform float anisotropy_ratio : hint_range(0.0, 1.0, 0.01);
uniform sampler2D texture_flowmap : hint_anisotropy, filter_linear_mipmap, repeat_enable;

uniform sampler2D texture_ambient_occlusion : hint_default_white, filter_linear_mipmap, repeat_enable;
uniform vec4 ao_texture_channel;
uniform float ao_light_affect : hint_range(0.0, 1.0, 0.01);

uniform sampler2D texture_detail_albedo : source_color, filter_linear_mipmap, repeat_enable;
uniform sampler2D texture_detail_normal : hint_normal, filter_linear_mipmap, repeat_enable;
uniform sampler2D texture_detail_mask : hint_default_white, filter_linear_mipmap, repeat_enable;

uniform float subsurface_scattering_strength : hint_range(0.0, 1.0, 0.01);
uniform sampler2D texture_subsurface_scattering : hint_default_white, filter_linear_mipmap, repeat_enable;

uniform vec4 backlight : source_color;
uniform sampler2D texture_backlight : hint_default_black, filter_linear_mipmap, repeat_enable;

uniform sampler2D texture_heightmap : hint_default_black, filter_linear_mipmap, repeat_enable;
uniform float heightmap_scale : hint_range(-16.0, 16.0, 0.001);
uniform int heightmap_min_layers : hint_range(1, 64);
uniform int heightmap_max_layers : hint_range(1, 64);
uniform vec2 heightmap_flip;

uniform vec3 uv1_scale;
uniform vec3 uv1_offset;
uniform vec3 uv2_scale;
uniform vec3 uv2_offset;

void vertex() {
	UV = UV * uv1_scale.xy + uv1_offset.xy;
}

void fragment() {
	vec2 base_uv = UV;

	{
		// Height: Enabled
		vec3 view_dir = normalize(normalize(-VERTEX + EYE_OFFSET) * mat3(TANGENT * heightmap_flip.x, -BINORMAL * heightmap_flip.y, NORMAL));
		float depth = 1.0 - texture(texture_heightmap, base_uv).r;
		vec2 ofs = base_uv - view_dir.xy * depth * heightmap_scale * 0.01;
		base_uv = ofs;
	}

    float albedo_tex = texture(texture_albedo, base_uv).r;
    float in_min = input_min_grey / 255.0;
    float in_max = input_max_grey / 255.0;
    float out_min = output_min_grey / 255.0;
    float out_max = output_max_grey / 255.0;

    float t = 0.0;
    if (in_max != in_min) {
        t = (albedo_tex - in_min) / (in_max - in_min);
    }
    t = clamp(t, 0.0, 1.0);
    float remapped_grey = mix(out_min, out_max, t);
	ALBEDO = albedo.rgb * remapped_grey;

	float metallic_tex = dot(texture(texture_metallic, base_uv), metallic_texture_channel);
	METALLIC = metallic_tex * metallic;
	SPECULAR = specular;

	vec4 roughness_texture_channel = vec4(1.0, 0.0, 0.0, 0.0);
	float roughness_tex = dot(texture(texture_roughness, base_uv), roughness_texture_channel);
	ROUGHNESS = roughness_tex * roughness;

	// Normal Map: Enabled
	NORMAL_MAP = texture(texture_normal, base_uv).rgb;
	NORMAL_MAP_DEPTH = normal_scale;
//
	//// Bent Normal Map: Enabled
	//BENT_NORMAL_MAP = texture(texture_bent_normal, base_uv).rgb;
//
	//// Emission: Enabled
	//vec3 emission_tex = texture(texture_emission, base_uv).rgb;
	//// Emission Operator: Add
	//EMISSION = (emission.rgb + emission_tex) * emission_energy;
//
	//// Refraction: Enabled (with normal map texture)
	//vec3 unpacked_normal = NORMAL_MAP;
	//unpacked_normal.xy = unpacked_normal.xy * 2.0 - 1.0;
	//unpacked_normal.z = sqrt(max(0.0, 1.0 - dot(unpacked_normal.xy, unpacked_normal.xy)));
	//vec3 ref_normal = normalize(mix(
			//NORMAL,
			//TANGENT * unpacked_normal.x + BINORMAL * unpacked_normal.y + NORMAL * unpacked_normal.z,
			//NORMAL_MAP_DEPTH));
	//vec2 ref_ofs = SCREEN_UV - ref_normal.xy * dot(texture(texture_refraction, base_uv), refraction_texture_channel) * refraction;
//
	//float ref_amount = 1.0 - albedo.a * 1.0;
//
	//float refraction_depth_tex = textureLod(depth_texture, ref_ofs, 0.0).r;
	//vec4 ndc = OUTPUT_IS_SRGB ? vec4(vec3(SCREEN_UV, refraction_depth_tex) * 2.0 - 1.0, 1.0) : vec4(SCREEN_UV * 2.0 - 1.0, refraction_depth_tex, 1.0);
	//vec4 refraction_view_pos = INV_PROJECTION_MATRIX * ndc;
	//refraction_view_pos.xyz /= refraction_view_pos.w;
//
	//// If the depth buffer is lower then the model's Z position, use the refracted UV, otherwise use the normal screen UV.
	//// At low depth differences, decrease refraction intensity to avoid sudden discontinuities.
	//EMISSION += textureLod(screen_texture, mix(SCREEN_UV, ref_ofs, smoothstep(0.0, 1.0, VERTEX.z - refraction_view_pos.z)), ROUGHNESS * 8.0).rgb * ref_amount * EXPOSURE;
	//ALBEDO *= 1.0 - ref_amount;
	//// Force transparency on the material (required for refraction).
	//ALPHA = 1.0;
//
	//// Rim: Enabled
	//vec2 rim_tex = texture(texture_rim, base_uv).xy;
	//RIM = rim * rim_tex.x;
	//RIM_TINT = rim_tint * rim_tex.y;
//
	//// Clearcoat: Enabled
	//vec2 clearcoat_tex = texture(texture_clearcoat, base_uv).xy;
	//CLEARCOAT = clearcoat * clearcoat_tex.x;
	//CLEARCOAT_ROUGHNESS = clearcoat_roughness * clearcoat_tex.y;
//
	//// Anisotropy: Enabled
	//vec3 anisotropy_tex = texture(texture_flowmap, base_uv).rga;
	//ANISOTROPY = anisotropy_ratio * anisotropy_tex.b;
	//ANISOTROPY_FLOW = anisotropy_tex.rg * 2.0 - 1.0;
//
	//// Ambient Occlusion: Enabled
	//AO = dot(texture(texture_ambient_occlusion, base_uv), ao_texture_channel);
	//AO_LIGHT_AFFECT = ao_light_affect;
//
	//// Subsurface Scattering: Enabled
	//float sss_tex = texture(texture_subsurface_scattering, base_uv).r;
	//SSS_STRENGTH = subsurface_scattering_strength * sss_tex;
//
	//// Backlight: Enabled
	//vec3 backlight_tex = texture(texture_backlight, base_uv).rgb;
	//BACKLIGHT = (backlight.rgb + backlight_tex);
//
	//// Detail: Enabled
	//vec4 detail_tex = texture(texture_detail_albedo, base_uv);
	//vec4 detail_norm_tex = texture(texture_detail_normal, base_uv);
	//vec4 detail_mask_tex = texture(texture_detail_mask, base_uv);
}

