shader_type spatial;
render_mode cull_disabled;

// --- Couleurs et Ombrage ---
uniform sampler2D gradient: source_color;

// --- Paramètres du Vent (Bruit 2D) ---
uniform sampler2D wind_noise;
uniform vec2 wind_direction = vec2(1.0, 0.5); // Direction du vent en X et Z
uniform float wind_speed = 0.1;               // Vitesse de défilement du bruit
uniform float wind_strength = 0.5;            // Force de la déformation
uniform float wind_scale = 0.05;              // Taille du bruit sur le terrain

vec2 rotate_uv(vec2 uv, vec2 pivot, float angle) {
    mat2 rotation = mat2(
        vec2(sin(angle), -cos(angle)),
        vec2(cos(angle), sin(angle))
    );
    uv -= pivot;
    uv = uv * rotation;
    uv += pivot;
    return uv;
}

void vertex() {
    //// 1. Récupérer la position dans le monde de l'instance actuelle
    //// MODEL_MATRIX[3].xyz donne la position de la racine du brin d'herbe
    //vec3 world_pos = MODEL_MATRIX[3].xyz;
//
    //// 2. Calculer les coordonnées UV pour lire la texture de bruit
    //// On combine la position XZ, l'échelle globale, et le temps pour animer
    //vec2 noise_uv = (world_pos.xz * wind_scale) + (wind_direction * TIME * wind_speed);
//
    //// 3. Lire la valeur du bruit (on utilise .r pour récupérer un float entre 0.0 et 1.0)
    //float noise_val = texture(wind_noise, noise_uv).r;
//
    //// 4. Créer un masque de hauteur pour ne pas bouger la base du brin
    //// À ajuster selon l'orientation de tes UVs (ici, 0.0 est la base, 1.0 est la pointe)
    //float height_mask = 1.0 - UV.y; 
//
    //// 5. Appliquer le déplacement sur les axes X et Z
    //// On déplace les sommets dans la direction du vent, proportionnellement au bruit
    //vec2 wind_offset = wind_direction * noise_val * wind_strength * height_mask;
    //
    //VERTEX.x += wind_offset.x;
    //VERTEX.z += wind_offset.y;
	
	
}

void fragment() {
    ALBEDO = texture(gradient, rotate_uv(UV, vec2(0.5, 0.5), PI) ).rgb; //mix(color_bottom, color_top, 1.0 - UV.y);
	// Force la normale de l'herbe à pointer vers le haut, ce qui fait qu'il a la même luminosité partout
	// et evite d'avoir une face a l'ombre
    NORMAL = vec3(0.0, 1.0, 0.0); 
	
	
    ROUGHNESS = 0.8;
    SPECULAR = 0.0;
}
