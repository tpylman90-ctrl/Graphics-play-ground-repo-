extends RefCounted

const SKIN := preload("res://courtyard/city_skin.gdshader")
const TONES := [Color("#796453"),Color("#938678"),Color("#64737a"),Color("#814f42"),Color("#707974")]
var mesh := BoxMesh.new()
var material := ShaderMaterial.new()
var count := 0

func _init() -> void:
	mesh.size = Vector3.ONE
	material.shader = SKIN
	mesh.material = material

func piece(rows: Array, at: Vector3, size: Vector3, tone: Color) -> void:
	rows.append([Transform3D(Basis.from_scale(size),at),tone])

func batch(host: Node3D, rows: Array) -> void:
	var data := MultiMesh.new()
	data.transform_format = MultiMesh.TRANSFORM_3D
	data.use_colors = true
	data.mesh = mesh
	data.instance_count = rows.size()
	for i in rows.size():
		data.set_instance_transform(i,rows[i][0])
		data.set_instance_color(i,rows[i][1])
	var view := MultiMeshInstance3D.new()
	view.multimesh = data
	host.add_child(view)

func tower(rows: Array, x: float,z: float,w: float,d: float,h: float,base: float, style: int) -> void:
	var tone: Color = TONES[style%TONES.size()]
	piece(rows,Vector3(x,base+h/2,z),Vector3(w,h,d),tone)
	piece(rows,Vector3(x,base+h+0.22,z),Vector3(w+.32,.44,d+.32),tone.darkened(.25))
	var crown := 3.05*(1+style%3)
	piece(rows,Vector3(x,base+h+.44+crown/2,z),Vector3(w*.70,crown,d*.72),tone.darkened(.12))
	count+=1

func surround(host: Node3D) -> void:
	# Three street grids beyond the walking boundary; each district culls as a unit.
	var rng := RandomNumberGenerator.new()
	rng.seed = 90317
	for gx in range(-3,4):
		for gz in range(-3,4):
			if absi(gx)<=1 and absi(gz)<=1: continue
			var rows := []
			for side: int in [-1,1]:
				var x := gx*34.0 + side*7.7
				var z := gz*34.0 + rng.randf_range(-4,4)
				var height := 3.05*rng.randi_range(4,12)
				if maxi(absi(gx),absi(gz))==3: height += 3.05*rng.randi_range(2,9)
				tower(rows,x,z,rng.randf_range(11,14),rng.randf_range(17,25),height,0,rng.randi_range(0,99))
			batch(host,rows)
