extends "res://scripts/world/drive_session.gd"

const SPAWN := Vector2(0, 265)
var occlusion := true

func _ready() -> void:
	var lab := not get_tree().has_meta("nfr_graphics_test")
	if lab:
		get_tree().set_meta("nfr_graphics_test", "free_drive_exotic")
	super()
	if lab:
		occlusion = bool(get_tree().get_meta("playground_occlusion", true))
		near_shadow_range = true
		_apply_shadow_range()
		world.region.metro.set_depot_staged(true,true)
		_update_depot_stream_button()
		craft.position = Vector3(SPAWN.x, world.elevation(Vector3(SPAWN.x,0,SPAWN.y)) + 0.65, SPAWN.y)
		craft.rotation.y = PI
		craft.velocity = Vector3.ZERO
		world.update_streaming(craft.position,Vector3.ZERO)
		depot_button.text = "Restart drive"
		_update_visibility()

func _restart_at_depot() -> void:
	get_tree().set_meta("playground_occlusion",occlusion)
	get_tree().reload_current_scene()

func _toggle_detail_ranges() -> void:
	occlusion = not occlusion
	_update_visibility()
	_restart_frame_diagnostics()

func _update_visibility() -> void:
	get_viewport().use_occlusion_culling = occlusion
	visibility_button.text = "Occlusion: On" if occlusion else "Occlusion: Off"
