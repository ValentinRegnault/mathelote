shader_type spatial;
render_mode unshaded; // Important : "unshaded" évite que la lumière de la scène n'affecte l'overlay

group_uniforms ConcentricCircles;
uniform vec3 center_point = vec3(0.0, 0.0, 0.0);
uniform float circle_spacing : hint_range(0.1, 50.0, 0.1) = 8.0;
uniform float line_thickness : hint_range(0.01, 2.0, 0.01) = 0.4;

group_uniforms RemapSettings;
// Valeurs d'entrée (le gris d'origine du pixel, de 0 à 255)
uniform float in_min : hint_range(0.0, 255.0) = 200.0;
uniform float in_max : hint_range(0.0, 255.0) = 255.0;
// Valeurs de sortie (ce qu'il va devenir, de 0 à 255)
uniform float out_min : hint_range(0.0, 255.0) = 240.0;
uniform float out_max : hint_range(0.0, 255.0) = 255.0;

// Permet de lire ce qui est rendu "derrière" le shader
uniform sampler2D screen_texture : hint_screen_texture, filter_linear_mipmap;

varying vec3 world_pos;

void vertex() {
    world_pos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
    // 1. Calcul du masque du cercle (inchangé)
    float dist = distance(world_pos, center_point);
    float dist_to_line = abs(fract(dist / circle_spacing + 0.5) - 0.5) * circle_spacing;
    float aa = fwidth(dist); 
    float half_thickness = line_thickness * 0.5;
    float circle_mask = smoothstep(half_thickness + aa, half_thickness - aa, dist_to_line);

    // 2. Récupérer la couleur de l'écran en dessous
    vec3 screen_color = texture(screen_texture, SCREEN_UV).rgb;
    
    // On suppose que l'image est en niveaux de gris, on prend juste la couche rouge
    float gray = screen_color.r;

    // 3. Convertir tes paramètres 0-255 en échelle Shader 0.0-1.0
    float i_min = in_min / 255.0;
    float i_max = in_max / 255.0;
    float o_min = out_min / 255.0;
    float o_max = out_max / 255.0;

    // 4. Calcul du Remap
    // Formule classique de remapping : OutMin + (Valeur - InMin) * (OutMax - OutMin) / (InMax - InMin)
    // Le max() sert à éviter une division par zéro si in_min == in_max
    float remapped_gray = o_min + (gray - i_min) * (o_max - o_min) / max(i_max - i_min, 0.00001);
    
    // On s'assure que le remapping ne déborde pas si on tombe sur un pixel en dehors de ta plage (ex: pixel à 100)
    remapped_gray = clamp(remapped_gray, min(o_min, o_max), max(o_min, o_max));

    // 5. Optionnel : Appliquer le remap UNIQUEMENT si le pixel de base est dans la fourchette (ex: 200-255)
    // Si tu veux que les pixels plus sombres que 200 ne soient pas affectés :
    float is_in_range = step(i_min, gray) * step(gray, i_max);
    float final_gray = mix(gray, remapped_gray, is_in_range);
    
    // 6. Application
    ALBEDO = vec3(final_gray); // La nouvelle couleur remappée
    
    // En assignant l'ALPHA au masque de cercle, Godot va automatiquement faire un mix 
    // entre l'ALBEDO (notre pixel remappé) et l'écran de base là où il n'y a pas de cercle.
    ALPHA = circle_mask; 
}