shader_type spatial;
render_mode blend_mul;

group_uniforms ConcentricCircles;
// Le point central dans le monde (World Space)
uniform vec3 center_point = vec3(0.0, 0.0, 0.0);
// Espace entre chaque cercle
uniform float circle_spacing : hint_range(0.1, 50.0, 0.1) = 8;
// Épaisseur de la ligne du cercle
uniform float line_thickness : hint_range(0.01, 2.0, 0.01) = 4;

group_uniforms Colors;
// Couleur de base de l'objet
// Pourcentage d'assombrissement sur les cercles (0.0 = invisible, 1.0 = noir total)
uniform float darken_percentage : hint_range(0.0, 1.0, 0.01) = 0.1;
uniform vec3 color: source_color = vec3(0, 0, 0);

// Variable pour faire passer la position mondiale du vertex function au fragment function
varying vec3 world_pos;

void vertex() {
	// Récupère la position absolue du pixel dans la scène
	world_pos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	// 1. Calcul de la distance entre le pixel actuel et le point central.
	// NOTE : Ici c'est une distance 3D (ça crée des sphères d'assombrissement). 
	// Si tu veux des cercles plats projetés sur le sol, remplace par :
	// float dist = distance(world_pos.xz, center_point.xz);
	float dist = distance(world_pos, center_point);
	
	// 2. Calcul de la distance par rapport à l'anneau le plus proche
	// On divise par l'espacement, on prend la fraction, et on recentre à 0
	float dist_to_line = abs(fract(dist / circle_spacing + 0.5) - 0.5) * circle_spacing;
	
	// 3. Anti-aliasing (lissage des bords)
	// fwidth calcule automatiquement à quel point la géométrie s'éloigne de la caméra
	float aa = fwidth(dist); 
	float half_thickness = line_thickness * 0.5;
	
	// 4. Masque du cercle (1.0 = on est pile sur la ligne, 0.0 = on est dans le vide)
	float circle_mask = smoothstep(half_thickness + aa, half_thickness - aa, dist_to_line);
	
	// 5. Application de l'assombrissement
	// Si mask = 0 (vide), multiplicateur = 1.0 (couleur de base à 100%)
	// Si mask = 1 (ligne), multiplicateur = (1.0 - darken_percentage)
	float light_multiplier = mix(1.0, 1.0 - darken_percentage, circle_mask);
	
	ALBEDO = color * light_multiplier;
	NORMAL = NORMAL;
}