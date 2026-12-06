extends RefCounted

# Boxes in the permanent opaque skyline batch use a unit BoxMesh. Reuse the
# actual rendered transform, inset slightly to protect openings and edges.
static func install_occluders(host: Node3D, solids: Array) -> void:
	var unit := BoxOccluder3D.new()
	unit.size = Vector3.ONE * 0.96
	for item in solids:
		var pose: Transform3D = item[0]
		var size := pose.basis.get_scale().abs()
		if size.x < 5 or size.y < 5 or size.z < 5:
			continue
		var blocker := OccluderInstance3D.new()
		blocker.occluder = unit
		blocker.transform = pose
		host.add_child(blocker)

# Group facade pieces once at world construction so streamed blocks do not
# repeatedly repartition rows. Preserve their original materials and transforms.
static func partition(items: Array) -> Dictionary:
	var groups := {}
	for row in items:
		var p: Vector3 = row[0].origin
		var cell := Vector2i(floori(p.x/48),floori(p.z/48))
		if not groups.has(cell): groups[cell] = []
		groups[cell].append(row)
	return groups
