extends SceneTree

func _initialize() -> void:
	run.call_deferred()

func run() -> void:
	change_scene_to_file("res://courtyard/Plaza.tscn")
	await process_frame
	await process_frame
	var scene = current_scene
	var ok := true
	for name_ in scene.LOTS:
		var lot = scene.get_node(name_)
		var kit = lot.find_child("UrbanKit",true,false)
		ok = ok and kit != null and kit.get_child_count()==4 and lot.find_child("Library_bracken-fern",true,false)!=null
		for species in ["little-bluestem","bracken-fern","black-eyed-susans"]:
			var mesh = lot.get_node("Library_"+species).multimesh.mesh
			for k in mesh.get_surface_count():
				ok = ok and mesh.surface_get_material(k).vertex_color_use_as_albedo
		if kit:
			for venue in kit.get_children():
				ok = ok and venue.cast_shadow == GeometryInstance3D.SHADOW_CASTING_SETTING_OFF and venue.get_node("BuildingShadow").cast_shadow == GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY
				var panes := 0
				for k in venue.mesh.get_surface_count():
					if venue.mesh.surface_get_name(k)=="glass":
						panes += 1
						var pane = venue.get_active_material(k)
						ok = ok and pane.roughness < 0.30 and pane.transparency == BaseMaterial3D.TRANSPARENCY_DISABLED
				ok = ok and panes == 1
				ok = ok and venue.mesh != null and venue.mesh.resource_path.begins_with("res://courtyard/models/")
	ok = ok and scene.district.count == 80
	var player = scene.get_node("Player")
	var start: Vector3 = player.position
	scene.get_node("TouchControls").movement = Vector2(0,-1)
	for i in 120: await physics_frame
	ok = ok and player.is_on_floor() and player.position.distance_to(start)>3
	print("PLAZA CHECK ", "PASS" if ok else "FAIL", "   walked ",player.position.distance_to(start)," m")
	quit(0 if ok else 1)
