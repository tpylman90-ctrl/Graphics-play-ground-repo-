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
	game._update_visibility()
	var narrow: int = game.hidden_meshes
	game.visibility_button.pressed.emit()
	var wide: int = game.hidden_meshes
	var venues := 0
	for host in game.world.resident.values():
		var kit = host.get_node_or_null("UrbanKit")
		if kit: venues += kit.get_child_count()
	ok = ok and venues > 0 and narrow > wide and not game.corridor
	game.throttle_finger = 1
	for i in 420: await physics_frame
	ok = ok and game.craft.position.z > 348.0
	print("Drive test: venues=",venues," corridor culled=",narrow," wide culled=",wide," start=",start," finish=",game.craft.position)
	game.depot_button.pressed.emit()
	await process_frame
	await process_frame
	ok = ok and not current_scene.corridor and current_scene.craft.position.distance_to(start)<1.0
	print("REAL_DRIVE_SMOKE: ", "PASS" if ok else "FAIL")
	quit(0 if ok else 1)
