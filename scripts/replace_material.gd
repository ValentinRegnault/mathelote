@tool
extends EditorScenePostImport

const SHADER_PATH = "res://default_material.gdshader"

func _post_import(scene: Node) -> Object:
	var shader = load(SHADER_PATH)
	if not shader:
		push_error("Impossible de charger le shader à : " + SHADER_PATH)
		return scene
		
	# Récupère le dossier où se trouve le fichier .glb importé
	var base_dir = get_source_file().get_base_dir()
		
	_process_node(scene, shader, base_dir)
	return scene

func _process_node(node: Node, shader: Shader, base_dir: String):
	if node is MeshInstance3D:
		var mesh = node.mesh
		if mesh:
			for i in range(mesh.get_surface_count()):
				var mat = mesh.surface_get_material(i)
				
				if mat == null:
					mat = node.get_surface_override_material(i)
				
				if mat is StandardMaterial3D:
					# 1. Déterminer un nom de fichier valide
					var mat_name = mat.resource_name
					if mat_name == "":
						mat_name = "mat_%s_%d" % [node.name, i]
					
					# Nettoyer le nom pour éviter les caractères invalides dans le chemin
					var safe_name = mat_name.replace(" ", "_").validate_node_name()
					var save_path = base_dir + "/" + safe_name + ".tres"
					
					# 2. Vérifier si le matériau externe existe déjà
					var shader_mat: ShaderMaterial
					if ResourceLoader.exists(save_path):
						# Si le fichier existe, on le charge pour ne pas écraser vos futures modifications manuelles
						shader_mat = load(save_path)
					else:
						# S'il n'existe pas, on le crée et on le sauvegarde
						shader_mat = _convert_material(mat, shader)
						var err = ResourceSaver.save(shader_mat, save_path)
						if err != OK:
							push_error("Erreur lors de la sauvegarde du matériau : " + save_path)
						
						# On le recharge pour s'assurer qu'il est lié au fichier externe
						shader_mat = load(save_path)
					
					# 3. Assigner le matériau externe au MeshInstance3D
					node.set_surface_override_material(i, shader_mat)
					
	for child in node.get_children():
		_process_node(child, shader, base_dir)

func _convert_material(std_mat: StandardMaterial3D, shader: Shader) -> ShaderMaterial:
	var sm = ShaderMaterial.new()
	sm.shader = shader
	sm.resource_name = std_mat.resource_name
	
	# --- COULEUR ET TEXTURE DE BASE ---
	sm.set_shader_parameter("albedo", std_mat.albedo_color)
	if std_mat.albedo_texture:
		sm.set_shader_parameter("texture_albedo", std_mat.albedo_texture)
		
	# --- ROUGHNESS & METALLIC ---
	sm.set_shader_parameter("roughness", std_mat.roughness)
	if std_mat.roughness_texture:
		sm.set_shader_parameter("texture_roughness", std_mat.roughness_texture)
		
	sm.set_shader_parameter("metallic", std_mat.metallic)
	if std_mat.metallic_texture:
		sm.set_shader_parameter("texture_metallic", std_mat.metallic_texture)
		
	sm.set_shader_parameter("specular", std_mat.metallic_specular)
	
	# --- NORMAL MAP ---
	if std_mat.normal_enabled:
		sm.set_shader_parameter("normal_scale", std_mat.normal_scale)
		if std_mat.normal_texture:
			sm.set_shader_parameter("texture_normal", std_mat.normal_texture)
	else:
		sm.set_shader_parameter("normal_scale", 1.0)
		
	# --- EMISSION ---
	if std_mat.emission_enabled:
		sm.set_shader_parameter("emission", std_mat.emission)
		sm.set_shader_parameter("emission_energy", std_mat.emission_energy_multiplier)
		if std_mat.emission_texture:
			sm.set_shader_parameter("texture_emission", std_mat.emission_texture)
	else:
		sm.set_shader_parameter("emission", Color(0, 0, 0, 1))
		sm.set_shader_parameter("emission_energy", 0.0)
		
	# --- UV SCALING ---
	sm.set_shader_parameter("uv1_scale", std_mat.uv1_scale)
	sm.set_shader_parameter("uv1_offset", std_mat.uv1_offset)
	sm.set_shader_parameter("uv2_scale", std_mat.uv2_scale)
	sm.set_shader_parameter("uv2_offset", std_mat.uv2_offset)
	
	return sm
