extends Node3D
const MeshBatches=preload("res://city/mesh_batches.gd")
# Static district props share a MultiMesh per primitive and surface. Articulated
# props use individual instances so wheels and limbs can be animated.
var batch = false
var groups = {}
var lit = []
var frame = Transform3D.IDENTITY
var base:Node3D
static var primitives = {}
static var paints = {}

func primitive(kind):
	if primitives.has(kind):
		return primitives[kind]
	var mesh
	if kind == "box":
		mesh = BoxMesh.new()
	elif kind == "orb" or kind == "leaf":
		mesh = SphereMesh.new()
		mesh.radial_segments = 12 if kind == "orb" else 7
		mesh.rings = 7 if kind == "orb" else 4
	else:
		mesh = CylinderMesh.new()
		mesh.height = 1.0
		mesh.radial_segments = 16 if kind != "stem" else 8
		mesh.top_radius = 0.34 if kind == "stem" else 0.5
	primitives[kind] = mesh
	return mesh

func paint(tint,style,instanced):
	var key = style if instanced else style+str(tint)
	if paints.has(key):
		return paints[key]
	var m = StandardMaterial3D.new()
	m.vertex_color_use_as_albedo = instanced
	m.albedo_color = Color.WHITE if instanced else Color(tint)
	if style == "glass" or style == "metal":
		m.metallic = 0.44 if style == "glass" else 0.32
		m.roughness = 0.17 if style == "glass" else 0.29
	elif style in ["lit","glow"]:
		m.emission_enabled = true
		m.emission = Color("ffbf66") if instanced else Color(tint)
		m.emission_energy_multiplier = 0.0 if style=="lit" else 1.3
	elif style == "dark":
		m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	else:
		m.roughness = 0.87
	if not instanced:m.set_meta("paint_style",style)
	paints[key] = m
	return m

func part(kind, pos, dims, tint, rot=Vector3.ZERO, style=""):
	var tr = frame * Transform3D(Basis.from_euler(rot).scaled_local(dims),pos)
	if batch:
		var key = kind+":"+style
		if not groups.has(key):
			groups[key] = [kind,style,[],[]]
		groups[key][2].append(tr)
		groups[key][3].append(Color(tint).srgb_to_linear())
		return
	var piece = MeshInstance3D.new()
	piece.mesh = primitive(kind)
	piece.material_override = paint(tint,style,false)
	piece.transform = tr
	if style == "dark":
		piece.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	(base if base else self).add_child(piece)
	return piece

func finish_batch():
	for group in groups.values():
		var mm = MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.use_colors = true
		mm.mesh = primitive(group[0])
		mm.instance_count = group[2].size()
		for n in mm.instance_count:
			mm.set_instance_transform(n,group[2][n])
			mm.set_instance_color(n,group[3][n])
		var mi = MultiMeshInstance3D.new()
		mi.multimesh = mm
		mi.set_meta("kind",group[0])
		mi.material_override = paint("",group[1],true)
		if group[1] == "lit":
			lit.append(mi.material_override)
		if group[1] == "dark":
			mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(mi)
	groups.clear()

func box(p,s,t,r=Vector3.ZERO,style=""):
	return part("box",p,s,t,r,style)

func tube(p,d,h,t,r=Vector3.ZERO,style=""):
	return part("tube",p,Vector3(d,h,d),t,r,style)

func ball(p,s,t,r=Vector3.ZERO,style=""):
	return part("orb",p,s,t,r,style)

func joint(p,parent=null):
	var j = Node3D.new()
	(parent if parent else self).add_child(j)
	j.position = p
	return j

func solid(p,s,ang=0.0):
	var node = StaticBody3D.new()
	node.transform = frame * Transform3D(Basis(Vector3.UP,ang),p)
	var shape = CollisionShape3D.new()
	shape.shape = BoxShape3D.new()
	shape.shape.size = s
	node.add_child(shape)
	add_child(node)
	return node

func block(p,s,t,r=0.0):
	box(p,s,t,Vector3(0,r,0))
	return solid(p,s,r)

func sign_text(words,p,size,t,angle=0.0):
	var l = Label3D.new()
	l.text = words
	l.font_size = 84
	l.pixel_size = size/68.0
	l.modulate = Color(t)
	l.outline_size = 0
	l.double_sided = false
	l.alpha_cut = Label3D.ALPHA_CUT_OPAQUE_PREPASS
	l.transform = frame * Transform3D(Basis(Vector3.UP,angle),p)
	add_child(l)
	return l

func reference(p,angle=0.0):
	frame = Transform3D(Basis(Vector3.UP,angle),p)
