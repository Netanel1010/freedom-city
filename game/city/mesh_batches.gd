extends RefCounted
# Bake rigid pieces in the coordinates of their common parent. Keep a separate
# draw for each surface state and culling region. Animated joints stay separate.
const TILE=24.
static var arrays_by_mesh={}
static var batched_materials={}

static func merge(parent:Node3D, parts:Array, tiled=false, minimum=2):
	var groups={}
	for part in parts:
		if not part is MeshInstance3D or part.get_parent()!=parent or not part.visible:continue
		if not part.mesh or part.mesh.get_surface_count()!=1:continue
		var mat=part.material_override
		if not mat is StandardMaterial3D or not mat.has_meta("paint_style"):continue
		if mat.transparency!=BaseMaterial3D.TRANSPARENCY_DISABLED:continue
		var style=mat.get_meta("paint_style")
		# Coloured emission is a material property, independent of vertex colour.
		var surface=mat.get_instance_id() if mat.emission_enabled else style
		var cell=Vector2i(floori(part.position.x/TILE),floori(part.position.z/TILE)) if tiled else Vector2i.ZERO
		var key=[cell,surface,part.cast_shadow,part.visibility_range_end]
		if not groups.has(key):groups[key]=[]
		groups[key].append(part)
	for group in groups.values():
		if group.size()>=minimum:bake(parent,group)

static func bake(parent,parts):
	var positions=PackedVector3Array()
	var normals=PackedVector3Array()
	var colours=PackedColorArray()
	var indices=PackedInt32Array()
	var first=parts[0]
	var anchor:Vector3=first.position
	for part in parts:
		var mesh:Mesh=part.mesh
		var source:Array
		if mesh is PrimitiveMesh:
			# Shared source arrays exist only while assembling the level.
			var id=mesh.get_instance_id()
			if not arrays_by_mesh.has(id):arrays_by_mesh[id]=mesh.get_mesh_arrays()
			source=arrays_by_mesh[id]
		else:source=mesh.surface_get_arrays(0)
		var verts:PackedVector3Array=source[Mesh.ARRAY_VERTEX]
		var ns:PackedVector3Array=source[Mesh.ARRAY_NORMAL]
		var idx=source[Mesh.ARRAY_INDEX]
		var offset=positions.size()
		var transform:Transform3D=part.transform
		transform.origin-=anchor
		var normal_basis=transform.basis.inverse().transposed()
		var colour:Color=part.material_override.albedo_color
		for i in verts.size():
			positions.append(transform*verts[i])
			normals.append((normal_basis*ns[i]).normalized())
			colours.append(colour)
		if idx==null or idx.is_empty():
			for i in verts.size():indices.append(offset+i)
		else:
			for i in idx:indices.append(offset+i)
	var data=[]
	data.resize(Mesh.ARRAY_MAX)
	data[Mesh.ARRAY_VERTEX]=positions
	data[Mesh.ARRAY_NORMAL]=normals
	data[Mesh.ARRAY_COLOR]=colours
	data[Mesh.ARRAY_INDEX]=indices
	var mesh=ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,data)
	var original:StandardMaterial3D=first.material_override
	var key=original.get_instance_id() if original.emission_enabled else original.get_meta("paint_style")
	if not batched_materials.has(key):
		var material:StandardMaterial3D=original.duplicate()
		material.albedo_color=Color.WHITE
		material.vertex_color_use_as_albedo=true
		material.vertex_color_is_srgb=true
		batched_materials[key]=material
	var visual=MeshInstance3D.new()
	visual.mesh=mesh
	visual.material_override=batched_materials[key]
	visual.cast_shadow=first.cast_shadow
	visual.visibility_range_end=first.visibility_range_end
	visual.position=anchor
	parent.add_child(visual)
	for part in parts:
		parent.remove_child(part)
		part.queue_free()
