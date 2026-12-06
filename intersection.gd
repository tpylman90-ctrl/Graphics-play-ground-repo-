extends Node3D

const MODES = ["Resident", "Whole block", "Sliced"]
const START = 135.0
const FINISH = -135.0
const SPEED = 24.0
const ROWS = 22
const PER_ROW = 8

var cam := Camera3D.new()
var buildings := Node3D.new()
var facade := ShaderMaterial.new()
var hud := Label.new()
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
	cam.far = 92.0
	var asphalt := paint("#414650")
	var curb := paint("#96908a")
	var stripe := paint("#f6d193")
	box(self, Vector3(650,.2,600), Vector3(0,-.16,0), asphalt)
	for side in [-1,1]:
		for half in [-1,1]:
			box(self,Vector3(70,.3,190),Vector3(side*45,.1,half*105),curb)
	for i in range(-22,23):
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

func start_pass() -> void:
	for child in buildings.get_children():
		buildings.remove_child(child)
		child.free()
	cursor = 0
	cam.position = Vector3(3,2.8,START)
	cam.rotation_degrees.x = -2
	# Fill the initial visible corridor before timing begins in all modes.
	while cursor < ROWS*PER_ROW and (mode == 0 or 168-floori(float(cursor)/PER_ROW)*16 >= START-110):
		add_building()
	cooling = 1.0
	samples.clear()
	last_us = 0
	hud.text = "%s  |  60 FPS target\n%s" % [MODES[mode],previous]

func _process(delta: float) -> void:
	if cooling > 0:
		cooling -= delta
		return
	var now := Time.get_ticks_usec()
	if last_us:
		samples.append((now-last_us)/1000.0)
	last_us = now
	cam.position.z -= SPEED * delta
	stream_ahead()
	if cam.position.z <= FINISH and not samples.is_empty():
		samples.sort()
		var p99 := samples[ceili(samples.size()*.99)-1]
		var slow := samples.size()-samples.bsearch(25.0,false)
		previous = "%s   p99 %.1f ms   worst %.1f ms   >25 ms %d/%d" % [MODES[mode],p99,samples.back(),slow,samples.size()]
		print(previous)
		passes += 1
		mode = (mode+1)%MODES.size()
		if passes == 3 and "--smoke" in OS.get_cmdline_user_args():
			get_tree().quit()
			return
		start_pass()
