shader_type spatial;
// depth_draw_never est crucial : il empêche l'eau d'écrire sa propre profondeur
render_mode blend_mix, depth_draw_never;

// Couleurs de l'eau
uniform vec4 surface_color : source_color = vec4(0.0, 0.4, 0.8, 0.5);
uniform vec4 depth_color : source_color = vec4(0.0, 0.1, 0.3, 1.0);
uniform float depth_distance : hint_range(0.1, 50.0, 0.1) = 5.0;

// Paramètres de la bordure (Intersection avec les objets)
uniform vec4 edge_color : source_color = vec4(1.0, 1.0, 1.0, 1.0); // Couleur de la bordure
uniform float edge_scale : hint_range(0.01, 3.0, 0.01) = 0.5;      // Taille de la bordure

// Paramètres de la mousse (Foam de surface)
uniform sampler3D foam_texture : hint_default_white, filter_linear_mipmap, repeat_enable;
uniform float foam_threshold : hint_range(0.0, 1.0, 0.01) = 0.95;
uniform vec4 foam_color : source_color = vec4(1.0, 1.0, 1.0, 1.0);
uniform vec2 foam_scale = vec2(1.0, 1.0);
uniform vec2 foam_speed = vec2(0.005, 0.002);

// Paramètres des vagues (Normal Map)
uniform sampler2D normal_map : hint_normal, filter_linear_mipmap, repeat_enable;
uniform vec2 wave_scale = vec2(2.0, 2.0);
uniform vec2 wave_speed = vec2(0.02, 0.01);
uniform float wave_strength : hint_range(0.0, 5.0, 0.01) = 0.8;

// Nouveaux paramètres pour le fondu sur les bords du plan (Plane)
uniform float plane_fade_edge : hint_range(0.0, 0.5, 0.01) = 0.1; // Largeur de la zone de fondu
uniform float plane_fade_power : hint_range(0.1, 5.0, 0.1) = 1.0; // Courbe de transition

// Buffer de profondeur
uniform sampler2D DEPTH_TEXTURE : hint_depth_texture, filter_nearest;

void fragment() {
    // --- 1. CALCUL DE LA PROFONDEUR ---
    float depth_raw = texture(DEPTH_TEXTURE, SCREEN_UV).r;
    
    // CORRECTION COMPATIBILITY (OpenGL) : 
    // On convertit la profondeur de [0.0 , 1.0] vers [-1.0 , 1.0] pour OpenGL
    float ndc_z = depth_raw * 2.0 - 1.0;
    
    // Conversion en espace de vue
    vec3 ndc = vec3(SCREEN_UV * 2.0 - 1.0, ndc_z);
    vec4 view = INV_PROJECTION_MATRIX * vec4(ndc, 1.0);
    view.xyz /= view.w;
    float linear_depth = -view.z;
    
    // Profondeur réelle de l'eau (distance entre la surface et l'objet en dessous)
    float water_depth = max(0.0, linear_depth + VERTEX.z);
    
    // --- 2. BORDURE D'INTERSECTION (EDGE FOAM) ---
    float animated_edge_scale = edge_scale * (1.0 + 0.6 * sin(TIME * 2.0));
    float edge_blend = 1.0 - pow(smoothstep(0.0, animated_edge_scale, water_depth), 1.5);
    
    // Ratio pour le dégradé de la profondeur de l'eau
    float depth_blend = clamp(water_depth / depth_distance, 0.0, 1.0);
    
    // --- 3. COULEUR DE BASE ---
    vec4 base_color = mix(surface_color, depth_color, depth_blend);
    vec4 computed_base_color = mix(surface_color, depth_color, depth_blend);
    
    // --- 4. MOUSSE (FOAM) EN SURFACE ---
    vec2 foam_uv = UV * foam_scale + TIME * foam_speed;
    float noise_val = texture(foam_texture, vec3(foam_uv, TIME * 0.05) ).r;
    float foam = smoothstep(foam_threshold - 0.1, foam_threshold + 0.1, noise_val);
    
    // --- 5. APPLICATION DES COULEURS ET OPACITÉS ---
    vec3 final_color = mix(computed_base_color.rgb, foam_color.rgb, foam);
    float final_alpha = mix(computed_base_color.a, foam_color.a, foam);
    
    // Ajout de la bordure par-dessus tout le reste
    vec3 mixed_albedo = mix(final_color, edge_color.rgb, edge_blend);
    float mixed_alpha = mix(final_alpha, edge_color.a, edge_blend);
    
    // --- NOUVEAU : FONDU RADIAL DEPUIS LE CENTRE (0.5, 0.5) ---
    // Calcul de la distance par rapport au centre (0.5, 0.5)
    float dist_from_center = distance(UV, vec2(0.5));
    // Le bord maximal d'un plan carré centré est de 0.5 (aux coins ou bords)
    // On inverse pour avoir 1.0 au centre et 0.0 sur les bords extérieurs
    float radial_fade = 1.0 - smoothstep(0.5 - plane_fade_edge, 0.5, dist_from_center);
    radial_fade = pow(radial_fade, plane_fade_power);
    
    // Application finale sur l'alpha
    ALBEDO = mixed_albedo;
    ALPHA = mixed_alpha * radial_fade;
    
    // --- 6. VAGUES (NORMAL MAP ANIMÉ) ---
    vec2 wave_uv = UV * wave_scale + TIME * wave_speed;
    
    NORMAL_MAP = texture(normal_map, wave_uv).rgb;
    NORMAL_MAP_DEPTH = wave_strength * abs(sin(TIME * 1.0));
    
    // Propriétés physiques de l'eau
    ROUGHNESS = 1.0;
    METALLIC = 0.9;
}