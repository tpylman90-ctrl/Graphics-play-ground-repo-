extends Node3D

const STREAM_MODES = ["Resident", "Whole block", "Sliced"]
const START = 135.0
const FINISH = -135.0
const SPEED = 24.0
const ROWS = 34
const FORWARD_RANGE = 180.0
const SIDE_RANGE = 42.0
const PER_ROW = 8

var cam := Camera3D.new()
var buildings := Node3D.new()
var facade := ShaderMaterial.new()
var hud := Label.new()
var modes := ["Wide", "Corridor"]
var direction_test := true
var last_visibility_z := INF
var results := {}
var mode := 0
var cursor := 0
var last_us := 0
var samples: Array[float] = []
var previous := "First pass"
var cooling := 0.0
var passes := 0

func box(parent: Node3D, size: Vector3, at: Vector3, material: Material) -> void:
	var shape := BoxMesh.new()
	shape.size = size
	shape.material = material
	var instance := MeshInstance3D.new()
	instance.mesh = shape
	instance.position = at
	parent.add_child(instance)

func paint(color: String) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = Color(color)
	return material

func _ready() -> void:
	direction_test = not "--streaming" in OS.get_cmdline_user_args()
	if not direction_test:
		modes.assign(STREAM_MODES)
	facade.shader = preload("res://facade.gdshader")
	var world := WorldEnvironment.new()
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color("#9c8794")
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color("#adb9d0")
	env.fog_enabled = true
	env.fog_density = 0.003
	env.fog_light_color = Color("#aa98a4")
	world.environment = env
	add_child(world)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-28,-37,0)
	sun.light_color = Color("#ffdbac")
	sun.shadow_enabled = true
	sun.directional_shadow_max_distance = 80
	add_child(sun)
	add_child(cam)
	cam.current = true
	cam.far = FORWARD_RANGE if direction_test else 92.0
	var asphalt := paint("#414650")
	var curb := paint("#96908a")
	var stripe := paint("#f6d193")
	box(self, Vector3(800,.2,840), Vector3(0,-.16,0), asphalt)
	for side in [-1,1]:
		for half in [-1,1]:
			box(self,Vector3(70,.3,390),Vector3(side*45,.1,half*205),curb)
	for i in range(-50,51):
		if absi(i) > 1:
			box(self,Vector3(.16,.02,3),Vector3(0,.01,i*8),stripe)
			box(self,Vector3(3,.02,.16),Vector3(i*8,.01,0),stripe)
	for i in range(-4,5):
		for side in [-1,1]:
			box(self,Vector3(1,.02,2.6),Vector3(i*2,.01,side*12),curb)
	add_child(buildings)
	var layer := CanvasLayer.new()
	add_child(layer)
	layer.add_child(hud)
	hud.position = Vector2(16,12)
	hud.add_theme_constant_override("outline_size",5)
	start_pass()

func add_building() -> void:
	var row := floori(float(cursor) / PER_ROW)
	var slot := cursor % PER_ROW
	var z := 168.0 - row*16.0
	var side := -1 if slot % 2 == 0 else 1
	var depth := slot >> 1
	var height := 11 + (row*13+slot*17)%39
	if absf(z) > 12:
		box(buildings,Vector3(12,height,13),Vector3(side*(21+depth*19),height*.5,z),facade)
	cursor += 1

func stream_ahead() -> void:
	var budget := 1 if mode == 2 else ROWS*PER_ROW
	while cursor < ROWS*PER_ROW and budget > 0:
		var z := 168.0 - floori(float(cursor)/PER_ROW)*16.0
		if mode != 0 and z < cam.position.z-110:
			break
		add_building()
		budget -= 1

# Test building footprints against a camera-aligned ellipse. Include the footprint
# so a large facade stays visible while its near edge is inside the corridor.
func update_visibility() -> void:
	last_visibility_z = cam.position.z
	var lateral_range := SIDE_RANGE if mode == 1 else FORWARD_RANGE
	var forward := -cam.global_basis.z
	var heading := Vector2(forward.x,forward.z).normalized()
	var right := Vector2(-heading.y,heading.x)
	var length_margin := 6.0*absf(heading.x)+6.5*absf(heading.y)
	var width_margin := 6.0*absf(right.x)+6.5*absf(right.y)
	for building: Node3D in buildings.get_children():
		var offset := Vector2(building.position.x-cam.position.x, building.position.z-cam.position.z)
		var along := offset.dot(heading)
		var distance_forward := maxf(along-length_margin,0.0)/FORWARD_RANGE
		var distance_side := maxf(absf(offset.dot(right))-width_margin,0.0)/lateral_range
		var visible_here := along >= -20.0-length_margin and distance_forward**2+distance_side**2 <= 1.0
		if building.visible != visible_here:
			building.visible = visible_here

func start_pass() -> void:
	for child in buildings.get_children():
		buildings.remove_child(child)
		child.free()
	cursor = 0
	cam.position = Vector3(3,2.8,START)
	cam.rotation_degrees.x = -2
	# Fill the initial visible corridor before timing begins in all modes.
	while cursor < ROWS*PER_ROW and (direction_test or mode == 0 or 168-floori(float(cursor)/PER_ROW)*16 >= START-110):
		add_building()
	if direction_test:
		update_visibility()
	cooling = 1.0
	samples.clear()
	last_us = 0
	hud.text = "%s  |  60 FPS target\n%s" % [modes[mode],previous]

func _process(delta: float) -> void:
	if cooling > 0:
		cooling -= delta
		return
	var now := Time.get_ticks_usec()
	if last_us:
		samples.append((now-last_us)/1000.0)
	last_us = now
	cam.position.z -= SPEED * delta
	if direction_test:
		if absf(cam.position.z-last_visibility_z) >= 2.0:
			update_visibility()
	else:
		stream_ahead()
	if cam.position.z <= FINISH and not samples.is_empty():
		samples.sort()
		var p99 := samples[ceili(samples.size()*.99)-1]
		var slow := samples.size()-samples.bsearch(25.0,false)
		previous = "%s   p99 %.1f ms   worst %.1f ms   >25 ms %d/%d" % [modes[mode],p99,samples.back(),slow,samples.size()]
		print(previous)
		if direction_test:
			results[modes[mode]] = previous
			previous = "\n".join(results.values())
		passes += 1
		mode = (mode+1)%modes.size()
		if passes == modes.size() and "--smoke" in OS.get_cmdline_user_args():
			get_tree().quit()
			return
		start_pass()
