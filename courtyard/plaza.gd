extends Node3D

const URBAN := preload("res://scripts/world/urban_assembly.gd")
const TREES := preload("res://scripts/world/landscape_assets.gd")
const PLANTS := preload("res://scripts/world/library_landscape.gd")
const CITY := "res://assets/city/"
const LOTS := ["Dispatch Yard", "Garden Arcade", "Canal Market", "Skyline Court"]
const VENUES := [[0,1],[2,3],[6,7],[8,9]]
var materials := {}
var timer := 0.0

func surface(id: String, color: Color, texture := "", normal := "", repeat := 1.0) -> Material:
	if materials.has(id): return materials[id]
	var mat := StandardMaterial3D.new()
	mat.albedo_color = color
	mat.roughness = 0.88
	if texture != "":
		mat.albedo_texture = load(CITY+texture)
		mat.uv1_triplanar = true
		mat.uv1_world_triplanar = true
		mat.uv1_scale = Vector3.ONE / repeat
		mat.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
	if normal != "":
		mat.normal_enabled = true
		mat.normal_texture = load(CITY+normal)
		mat.normal_scale = 0.65
	materials[id] = mat
	return mat

func collider(parent: Node3D, at: Vector3, size: Vector3) -> void:
	var body := StaticBody3D.new()
	body.position = at
	var node := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = size
	node.shape = shape
	body.add_child(node)
	parent.add_child(body)

func slab(parent: Node3D, at: Vector3, size: Vector3, mat: Material, solid := false) -> void:
	var box := BoxMesh.new()
	box.size = size
	var node := MeshInstance3D.new()
	node.mesh = box
	node.position = at
	node.material_override = mat
	parent.add_child(node)
	if solid: collider(parent,at,size)

func _ready() -> void:
	var world := WorldEnvironment.new()
	var env := Environment.new()
	var sky := Sky.new()
	var panorama := PanoramaSkyMaterial.new()
	panorama.panorama = preload("res://assets/city/landscape/foundry_day.jpg")
	sky.sky_material = panorama
	env.sky = sky
	env.background_mode = Environment.BG_SKY
	env.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
	env.ambient_light_energy = 0.75
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	world.environment = env
	add_child(world)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-32,-42,0)
	sun.light_color = Color("#ffe4bd")
	sun.light_energy = 1.1
	sun.shadow_enabled = true
	sun.directional_shadow_max_distance = 42
	add_child(sun)
	var road := surface("asphalt",Color.WHITE,"v45_art/surfaces/asphalt_aged/base_color.jpg","v45_art/surfaces/asphalt_aged/normal.png",4)
	slab(self,Vector3(0,-0.16,0),Vector3(92,0.32,92),road,true)
	var stripe := surface("crossing",Color("#d1c9ab"))
	for i in range(-3,4):
		for side in [-1,1]:
			slab(self,Vector3(i*1.45,0.006,side*7.2),Vector3(0.64,0.012,2.2),stripe)
			slab(self,Vector3(side*7.2,0.006,i*1.45),Vector3(2.2,0.012,0.64),stripe)
	for side in [-1,1]:
		collider(self,Vector3(side*46,2,0),Vector3(0.2,4,92))
		collider(self,Vector3(0,2,side*46),Vector3(92,4,0.2))
	URBAN.prime()
	for i in 4: build_lot(i)

func build_lot(i: int) -> void:
	var sx := -1 if i%2==0 else 1
	var sz := -1 if i<2 else 1
	var lot := Node3D.new()
	lot.name = LOTS[i]
	lot.position = Vector3(22*sx,0,22*sz)
	add_child(lot)
	var curb := surface("curb",Color.WHITE,"v45_art/surfaces/sidewalk_broom/base_color.jpg","v45_art/surfaces/sidewalk_broom/normal.png",2.5)
	var tiles := ["foundry_brick","garden_path","quay_paving","plaza_tiles"]
	slab(lot,Vector3(0,0.035,0),Vector3(32,0.07,32),curb,true)
	slab(lot,Vector3(0,0.078,0),Vector3(29.4,0.016,29.4),surface(tiles[i],Color.WHITE,"district_materials/"+tiles[i]+".png","",3))
	var rows := []
	for j in 2:
		var row: Array = URBAN.SITES[VENUES[i][j]].duplicate()
		row[3] = (-7.35 if j==0 else 7.35)
		row[4] = sz*7.8
		row[5] = PI if sz>0 else 0.0
		rows.append(row)
		collider(lot,Vector3(row[3],3.25,row[4]),Vector3(row[6]-0.5,6.5,row[7]-0.5))
	var platform := Node3D.new()
	platform.position.y = 0.085
	lot.add_child(platform)
	URBAN.mount(platform,rows)
	var tree_id: String = ["oak_full","oak_split","pine_bent","oak_full"][i]
	var trees := []
	var groups := {}
	var rng := RandomNumberGenerator.new()
	rng.seed = 5418+i
	var soil := surface("soil",Color("#b8ac92"),"landscape/woodland.jpg","",2.1)
	for x in [-9,8]:
		var center := Vector3(x,0.09,-sz*8.8)
		slab(lot,center+Vector3.UP*0.07,Vector3(6.4,0.14,5.2),curb,true)
		slab(lot,center+Vector3.UP*0.153,Vector3(6.05,0.026,4.85),soil)
		var tree_at := center+Vector3.UP*0.17
		trees.append([Transform3D(Basis(Vector3.UP,rng.randf()*TAU).scaled_local(Vector3.ONE*rng.randf_range(1.03,1.27)),tree_at),Color.WHITE])
		collider(lot,tree_at+Vector3.UP*1.35,Vector3(0.42,2.7,0.42))
		for j in 13:
			var pos := tree_at+Vector3(rng.randf_range(-2.6,2.6),0,rng.randf_range(-2,2))
			var species: String = ["little-bluestem","black-eyed-susans","bracken-fern"][j%3]
			PLANTS.place(groups,species,pos,rng.randf()*TAU,Vector3.ONE*rng.randf_range(0.75,1.12))
	TREES.mount(lot,{tree_id:trees})
	lot.get_node(tree_id).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
	PLANTS.mount(lot,groups)

func _process(delta: float) -> void:
	timer += delta
	if timer >= 0.5:
		$FPS.text = "%d FPS" % Engine.get_frames_per_second()
		timer = 0.0
