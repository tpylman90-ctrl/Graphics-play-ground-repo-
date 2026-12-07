extends SceneTree

func _initialize() -> void:
	capture.call_deferred()

func capture() -> void:
	change_scene_to_file("res://courtyard/Plaza.tscn")
	await process_frame
	await process_frame
	var camera := root.get_camera_3d()
	current_scene.get_node("Controls").hide()
	current_scene.get_node("FPS").hide()
	current_scene.get_node("Player").set_physics_process(false)
	for view in ["street","planting-and-panes","overview"]:
		if view == "planting-and-panes":
			camera.top_level = true
			camera.position = Vector3(9.8,1.65,-5.6)
			camera.look_at(Vector3(14,1.1,-10))
		if view == "overview":
			camera.top_level = true
			camera.position = Vector3(64,85,70)
			camera.look_at(Vector3.ZERO)
		for i in 10: await RenderingServer.frame_post_draw
		var frame := root.get_texture().get_image()
		if frame == null or frame.is_empty() or frame.save_png(OS.get_environment("PLAZA_PREVIEW")+"/"+view+".png") != OK:
			quit(1)
			return
	quit()
