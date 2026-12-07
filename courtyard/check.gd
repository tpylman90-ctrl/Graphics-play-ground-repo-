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
	ok = ok and scene.district.count == 96
	var player = scene.get_node("Player")
	var start: Vector3 = player.position
	scene.get_node("TouchControls").movement = Vector2(0,-1)
	for i in 120: await physics_frame
	ok = ok and player.is_on_floor() and player.position.distance_to(start)>3
	print("PLAZA CHECK ", "PASS" if ok else "FAIL", "   walked ",player.position.distance_to(start)," m")
	quit(0 if ok else 1)
