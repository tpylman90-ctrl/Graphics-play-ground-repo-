extends "res://scripts/world/drive_session.gd"

const SPAWN := Vector2(0, 265)
const FORWARD := 180.0
const SIDE := 42.0
var corridor := true
var refresh_in := 0.0
var hidden_meshes := 0

func _ready() -> void:
	var lab := not get_tree().has_meta("nfr_graphics_test")
	if lab:
		get_tree().set_meta("nfr_graphics_test", "free_drive_exotic")
	super()
	if lab:
		corridor = bool(get_tree().get_meta("playground_corridor", true))
		craft.position = Vector3(SPAWN.x, world.elevation(Vector3(SPAWN.x,0,SPAWN.y)) + 0.65, SPAWN.y)
		craft.rotation.y = PI
		craft.velocity = Vector3.ZERO
		world.update_streaming(craft.position,Vector3.ZERO)
		depot_button.text = "Restart drive"
		_update_visibility()

func _restart_at_depot() -> void:
	get_tree().set_meta("playground_corridor",corridor)
	get_tree().reload_current_scene()

func _toggle_detail_ranges() -> void:
	corridor = not corridor
	_update_visibility()
	_restart_frame_diagnostics()

func _process(delta: float) -> void:
	super(delta)
	if not driving or not exotic_free_drive:
		return
	refresh_in -= delta
	if refresh_in <= 0:
		_update_visibility()
		refresh_in = 0.1

func _update_visibility() -> void:
	var camera := get_viewport().get_camera_3d()
	if not camera: return
	var heading := Vector2(-camera.global_basis.z.x,-camera.global_basis.z.z).normalized()
	var right := Vector2(-heading.y,heading.x)
	var side_range := SIDE if corridor else FORWARD
	hidden_meshes = 0
	for host: Node3D in world.resident.values():
		var kit := host.get_node_or_null("UrbanKit")
		if kit:
			for venue: MeshInstance3D in kit.get_children():
				_range_mesh(venue,camera.global_position,heading,right,side_range)
		for node in host.get_children():
			if node is GeometryInstance3D and (str(node.name).begins_with("Sidewalk_") or node.name in [&"Street facade",&"Signs and markers",&"Street print atlas"]):
				_range_mesh(node,camera.global_position,heading,right,side_range)
	visibility_button.text = ("Corridor" if corridor else "Wide") + " · %d culled" % hidden_meshes

func _range_mesh(node: GeometryInstance3D, eye: Vector3, heading: Vector2, right: Vector2, side_range: float) -> void:
	var bounds: AABB = node.global_transform * node.get_aabb()
	var offset := Vector2(bounds.get_center().x-eye.x,bounds.get_center().z-eye.z)
	var half_span := Vector2(bounds.size.x,bounds.size.z)*0.5
	var near_forward := maxf(0.0,absf(offset.dot(heading))-half_span.dot(heading.abs()))
	var near_side := maxf(0.0,absf(offset.dot(right))-half_span.dot(right.abs()))
	var reach := FORWARD if offset.dot(heading)>=0 else side_range
	var show_mesh := (near_forward/reach)**2 + (near_side/side_range)**2 <= 1.0
	if node.visible != show_mesh: node.visible = show_mesh
	if not show_mesh: hidden_meshes += 1
