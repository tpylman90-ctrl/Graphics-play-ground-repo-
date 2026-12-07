extends Node3D

const URBAN := preload("res://scripts/world/urban_assembly.gd")
const TREES := preload("res://scripts/world/landscape_assets.gd")
const PLANTS := preload("res://scripts/world/library_landscape.gd")
const CITY := "res://assets/city/"
const LOTS := ["Dispatch Yard", "Garden Arcade", "Canal Market", "Skyline Court"]
const PRINT_MODELS := ["Dispatch","PressHall","RowHouse","MeridianCourt","GlassArcade","ParkSteps","GardenRow","ExchangeTower","BondedStores","Tidegate","CanalOffice","SkylineRise","Cloudline","NightSignal","ParcelTower","FoundryExchange"]
const VENUES := [[0,1],[2,3],[6,7],[8,9]]
var materials := {}
var district := preload("res://courtyard/density.gd").new()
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
	env.ambient_light_energy = 0.52
	env.tonemap_exposure = 0.90
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	world.environment = env
	add_child(world)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-32,-42,0)
	sun.light_color = Color("#ffe4bd")
	sun.light_energy = 0.82
	sun.shadow_enabled = true
	sun.directional_shadow_max_distance = 42
	add_child(sun)
	var road := surface("asphalt",Color.WHITE,"v45_art/surfaces/asphalt_aged/base_color.jpg","v45_art/surfaces/asphalt_aged/normal.png",4)
	slab(self,Vector3(0,-0.16,0),Vector3(260,0.32,260),road,true)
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
	district.surround(self)

func build_lot(i: int) -> void:
	var sx := -1 if i%2==0 else 1
	var sz := -1 if i<2 else 1
	var lot := Node3D.new()
	lot.name = LOTS[i]
	lot.position = Vector3(22*sx,0,22*sz)
	add_child(lot)
	var curb := surface("curb",Color.WHITE,"v45_art/surfaces/sidewalk_broom/base_color.jpg","v45_art/surfaces/sidewalk_broom/normal.png",2.5)
	var tile_tones := [Color("#827970"),Color("#8b8778"),Color("#777f80"),Color("#898784")]
	slab(lot,Vector3(0,0.035,0),Vector3(32,0.07,32),curb,true)
	slab(lot,Vector3(0,0.078,0),Vector3(29.4,0.016,29.4),surface("walk"+str(i),tile_tones[i],"v45_art/surfaces/sidewalk_broom/base_color.jpg","v45_art/surfaces/sidewalk_broom/normal.png",2.8))
	var rows := []
	for j in 4:
		var row: Array = URBAN.SITES[VENUES[i][j] if j<2 else 10+(2*i+j-2)%7].duplicate()
		row[3] = (-7.35 if j%2==0 else 7.35)
		row[4] = sz*(8.5 if j<2 else -5.2)
		row[5] = PI if (sz>0)==(j>=2) else 0.0
		rows.append(row)
		collider(lot,Vector3(row[3],3.25,row[4]),Vector3(12.8,6.5,10.4))
	var platform := Node3D.new()
	platform.position.y = 0.085
	lot.add_child(platform)
	URBAN.mount(platform,rows)
	var kit := platform.get_node("UrbanKit")
	for index in kit.get_child_count():
		var venue := kit.get_child(index) as MeshInstance3D
		var model_name: String = PRINT_MODELS[i*4+index]
		venue.mesh = load("res://courtyard/models/"+model_name+".obj") as Mesh
		var row: Array = rows[index]
		for prop: Node3D in venue.get_children():
			prop.position.z += 5.2-float(row[9])
			if prop is Label3D:
				prop.position.y = 4.3
		venue.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_building_shadow(venue, i*4+index)
		for k in venue.mesh.get_surface_count():
			var original := venue.mesh.surface_get_material(k) as StandardMaterial3D
			if original and original.resource_name == "glass":
				venue.set_surface_override_material(k,window_glass())
			elif original and original.resource_name in ["brick","stone","concrete"]:
				var face := original.duplicate() as StandardMaterial3D
				var tex := "urban_assembly/Urban_Venues_Bricks059_1K-JPG_Color.jpg" if original.resource_name=="brick" else "v45_art/surfaces/sidewalk_broom/base_color.jpg"
				face.albedo_texture = load(CITY+tex)
				face.uv1_triplanar = true
				face.uv1_world_triplanar = true
				face.uv1_scale = Vector3.ONE * 0.45
				venue.set_surface_override_material(k, face)
	var tree_id: String = ["oak_full","oak_split","pine_bent","oak_full"][i]
	var trees := []
	var groups := {}
	var rng := RandomNumberGenerator.new()
	rng.seed = 5418+i
	var soil := surface("soil",Color("#b8ac92"),"landscape/woodland.jpg","",2.1)
	for x in [-9,8]:
		var center := Vector3(x,0.09,-sz*13.25)
		slab(lot,center+Vector3.UP*0.07,Vector3(5.4,0.14,3.5),curb,true)
		slab(lot,center+Vector3.UP*0.153,Vector3(5.15,0.026,3.25),soil)
		var tree_at := center+Vector3.UP*0.17
		trees.append([Transform3D(Basis(Vector3.UP,rng.randf()*TAU).scaled_local(Vector3.ONE*rng.randf_range(1.03,1.27)),tree_at),Color.WHITE])
		collider(lot,tree_at+Vector3.UP*1.35,Vector3(0.42,2.7,0.42))
		for j in 13:
			var pos := tree_at+Vector3(rng.randf_range(-2.3,2.3),0,rng.randf_range(-1.45,1.45))
			var species: String = ["little-bluestem","black-eyed-susans","bracken-fern"][j%3]
			PLANTS.place(groups,species,pos,rng.randf()*TAU,Vector3.ONE*rng.randf_range(0.75,1.12))
	TREES.mount(lot,{tree_id:trees})
	lot.get_node(tree_id).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
	for species: String in groups:
		var mesh: ArrayMesh = PLANTS.source(species)
		for k in mesh.get_surface_count():
			var mat := mesh.surface_get_material(k) as StandardMaterial3D
			mat.vertex_color_use_as_albedo = true
	PLANTS.mount(lot,groups)

func _process(delta: float) -> void:
	timer += delta
	if timer >= 0.5:
		$FPS.text = "%d FPS" % Engine.get_frames_per_second()
		timer = 0.0

func window_glass() -> StandardMaterial3D:
	if materials.has("window"): return materials["window"]
	var pane := StandardMaterial3D.new()
	pane.albedo_color = Color("#304751")
	pane.roughness = 0.27
	pane.metallic = 0.12
	pane.metallic_specular = 0.58
	materials["window"] = pane
	return pane

# Match the miniature generator's setbacks. A closed shadow hull prevents thin
# trim and individual window reveals from projecting disconnected outlines.
func add_building_shadow(venue: MeshInstance3D, style: int) -> void:
	var floors := 4 + style%4 + (2 if style/4 == 3 else 0)
	var box := BoxMesh.new()
	box.size = Vector3.ONE
	var builder := SurfaceTool.new()
	builder.begin(Mesh.PRIMITIVE_TRIANGLES)
	var width := 12.45
	var depth := 10.25
	var shoulder := (2.7 + 20.0 + 2.35 + (floors-2)*16.85)*0.2
	var roof := shoulder + 16.85*0.2
	var lower := Vector3(width,shoulder,depth)
	builder.append_from(box,0,Transform3D(Basis.from_scale(lower),Vector3.UP*shoulder*0.5))
	if style%3 == 1:
		width -= 1.2
		depth -= 0.8
	var top := Vector3(width,roof-shoulder,depth)
	builder.append_from(box,0,Transform3D(Basis.from_scale(top),Vector3.UP*(shoulder+roof)*0.5))
	var cap_height := venue.mesh.get_aabb().end.y - roof
	var cap := Vector3(width*.48,cap_height,depth*.53)
	builder.append_from(box,0,Transform3D(Basis.from_scale(cap),Vector3((style%3-1)*0.8,roof+cap_height*.5,0)))
	var hull := MeshInstance3D.new()
	hull.name = "BuildingShadow"
	hull.mesh = builder.commit()
	hull.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY
	venue.add_child(hull)
