shader_type spatial;

// Texture contenant la normal map en Object Space
uniform sampler2D os_normal_map : filter_linear_mipmap;

void fragment() {
    // 1. Lire la couleur de la texture
    vec3 tex_color = texture(os_normal_map, UV).rgb;
    
    // 2. Convertir les valeurs [0, 1] en vecteurs directionnels [-1, 1]
    vec3 os_normal = normalize(tex_color * 2.0 - 1.0);
    
    // 3. Convertir de Object Space vers World Space, puis vers View Space (Godot 4)
    vec3 vs_normal = (VIEW_MATRIX * MODEL_MATRIX * vec4(os_normal, 0.0)).xyz;
    
    // 4. Appliquer la normale calculée
    NORMAL = normalize(vs_normal);
}