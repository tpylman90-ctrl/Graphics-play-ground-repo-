extends SceneTree

func _initialize() -> void:
	run.call_deferred()

func run() -> void:
	change_scene_to_file("res://scenes/garage/Walkthrough.tscn")
	await process_frame
	await process_frame
	var game = current_scene
	var start: Vector3 = game.craft.position
	var ok: bool = game.driving and game.chase.current and game.craft_visual.has_meta("hull") and game.profile.craft == "axiom_codex_helix"
	var blockers = game.world.find_children("*","OccluderInstance3D",true,false).size()
	var groups := 0
	for host in game.world.resident.values():
		groups += host.find_children("Street facade *","MultiMeshInstance3D",false,false).size()
	ok = ok and game.near_shadow_range and game.world.region.metro.depot_sliced
	ok = ok and game.get_viewport().use_occlusion_culling and blockers > 0 and groups > game.world.resident.size()
	game.visibility_button.pressed.emit()
	ok = ok and not game.get_viewport().use_occlusion_culling
	var venues := 0
	for host in game.world.resident.values():
		var kit = host.get_node_or_null("UrbanKit")
		if kit: venues += kit.get_child_count()
	ok = ok and venues > 0
	game.throttle_finger = 1
	for i in 420: await physics_frame
	ok = ok and game.craft.position.z > 348.0
	print("Drive test: venues=",venues," building occluders=",blockers," facade groups=",groups," start=",start," finish=",game.craft.position)
	game.depot_button.pressed.emit()
	await process_frame
	await process_frame
	ok = ok and not current_scene.occlusion and current_scene.craft.position.distance_to(start)<1.0
	print("REAL_DRIVE_SMOKE: ", "PASS" if ok else "FAIL")
	quit(0 if ok else 1)
