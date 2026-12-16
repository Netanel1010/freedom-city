extends RefCounted
# One bounded feedback loop. Render choices never change physics or save data.
var g
var elapsed=0.
var frames=0
var good=0
var samples=0
var last=0
var cheap=false
var sea
var water
var compact=[]
var statics=[]
var styles={}

func init(game):
	g=game
	sea=g.city.sea.mesh
	water=PlaneMesh.new()
	water.size=sea.size
	water.subdivide_width=11
	water.subdivide_depth=17
	for node in g.find_children("*","MultiMeshInstance3D",true,false):
		if node.has_meta("kind"): statics.append(node)
	for label in g.find_children("*","Label3D",true,false):
		compact.append(label)
	for root in g.adv.art.pickups+g.adv.art.critters:
		compact.append_array(root.find_children("*","MeshInstance3D",true,false))
	for bird in g.city.seagulls:
		compact.append_array(bird.find_children("*","MeshInstance3D",true,false))

func economical(on):
	if cheap==on:return
	cheap=on
	g.city.sea.mesh=water if on else sea
	g.city.sky.set_shader_parameter("simple",on)
	for m in g.city.grounds: m.set_shader_parameter("simple",on)
	g.city.env.adjustment_enabled=not on
	g.city.env.reflected_light_source=Environment.REFLECTION_SOURCE_DISABLED if on else Environment.REFLECTION_SOURCE_BG
	g.city.economy=on
	g.folks.economy=on
	g.adv.art.economy=on
	for original in statics:
		if on and not original.has_meta("tiles"):
			original.set_meta("tiles",tiles(original))
		original.visible=not on
		for piece in original.get_meta("tiles",[]): piece.visible=on
	for prop in compact:
		prop.visibility_range_end=39. if on else 0.
	if not on:g.folks.restore_models()

# A small shared mesh per primitive, with separate bounds for each district cell.
func tiles(source):
	var mm=source.multimesh
	var kind=source.get_meta("kind")
	var mesh=g.city.primitive(kind)
	if not styles.has(kind):
		var low=mesh.duplicate()
		if low is SphereMesh:
			low.radial_segments=6
			low.rings=3
		if low is CylinderMesh: low.radial_segments=7
		styles[kind]=low
	var cells={}
	for i in mm.instance_count:
		var tr=mm.get_instance_transform(i)
		var extent=tr.basis.get_scale().abs()
		if kind=="leaf" and i%3==1 and extent.length()<6.: continue
		if mm.instance_count>50 and extent.length()<.34:continue
		var small=extent.length()<1.9
		var k=Vector3i(floori(tr.origin.x/48.),int(small),floori(tr.origin.z/48.))
		if not cells.has(k): cells[k]=[]
		cells[k].append(i)
	var result=[]
	for k in cells:
		var tile=MultiMeshInstance3D.new()
		var batch=MultiMesh.new()
		batch.transform_format=MultiMesh.TRANSFORM_3D
		batch.use_colors=true
		batch.mesh=styles[kind]
		batch.instance_count=cells[k].size()
		for j in batch.instance_count:
			var i=cells[k][j]
			batch.set_instance_transform(j,mm.get_instance_transform(i))
			batch.set_instance_color(j,mm.get_instance_color(i))
		tile.multimesh=batch
		tile.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		tile.material_override=source.material_override
		tile.visibility_range_end=42. if k.y else 0.
		source.get_parent().add_child(tile)
		result.append(tile)
	return result

func select(grade):
	var c=g.input.cfg
	c.quality=grade
	c.shadow=maxi(0,grade)
	c.scale=[.5,.67,.85,1.,1.,1.][grade+2]

func reset():
	samples=0
	elapsed=0.
	frames=0
	good=0
	last=0

func tick():
	var c=g.input.cfg
	if g.mode!="play" or c.auto_mode==0 or c.target==0 or g.qa or g.web.bench:
		reset()
		return
	var now=Time.get_ticks_usec()
	if last==0:
		last=now
		return
	var delta=(now-last)*.000001
	last=now
	if delta>1.:return
	elapsed+=delta
	frames+=1
	if elapsed<5.:return
	samples+=1
	var fps=frames/elapsed
	elapsed=0.
	frames=0
	var goal=mini(c.target,c.limit) if c.limit>0 else c.target
	if not g.web.WEB and c.sync:
		var refresh=DisplayServer.screen_get_refresh_rate()
		if refresh>0: goal=minf(goal,refresh)
	var old=[c.quality,c.scale]
	if fps<goal*.82:
		good=0
		if c.quality>-2:
			select(maxi(-2,c.quality-(2 if fps<goal*.5 else 1)))
		elif c.scale>.375:c.scale=.375
	elif fps>goal*1.30:
		good+=1
		if good>=3 and c.quality<2:
			good=0
			select(c.quality+1)
	else:good=0
	if c.auto_mode==1 and samples>=6:
		c.auto_mode=0
		g.input.save_options()
	if old!=[c.quality,c.scale]:
		g.graphics()
		g.input.save_options()
		last=0
	elif c.auto_mode==1 and (good==0 or c.quality>=2):
		c.auto_mode=0
		g.input.save_options()
