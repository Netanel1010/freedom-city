extends Node3D
const Person=preload("res://actors/person.gd")
const Auto=preload("res://actors/car_model.gd")
var people=[]
var cars=[]
var economy=false

# Distant actors keep their live physics and route. One coloured surface replaces
# the many articulated parts until they approach the player.
func facade(model):
	var st=SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var cube=BoxMesh.new().get_mesh_arrays()
	for part in model.find_children("*","MeshInstance3D",true,false):
		if not part.visible or not part.material_override is StandardMaterial3D:continue
		var tr=model.global_transform.affine_inverse()*part.global_transform
		var bounds=part.mesh.get_aabb()
		var size=bounds.size*tr.basis.get_scale().abs()
		if size.length()<.27:continue
		var color=part.material_override.albedo_color.srgb_to_linear()
		for i in cube[Mesh.ARRAY_INDEX]:
			st.set_color(color)
			st.set_normal((tr.basis*cube[Mesh.ARRAY_NORMAL][i]).normalized())
			st.add_vertex(tr*(bounds.get_center()+cube[Mesh.ARRAY_VERTEX][i]*bounds.size))
	var node=MeshInstance3D.new()
	node.mesh=st.commit()
	var mat=StandardMaterial3D.new()
	mat.vertex_color_use_as_albedo=true
	node.material_override=mat
	node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	model.get_parent().add_child(node)
	return node

func restore_models():
	for item in people+cars:
		item.proxy.hide()
		if item.has("model"):item.model.show()
		else:item.node.hips.show()

func distant(item,model,body,dist2):
	if not economy:return false
	# Hysteresis avoids flicker when crossing the detail boundary repeatedly.
	var far=dist2>(441. if body.visible else 324.)
	if body.visible==far:body.visible=not far
	var show_proxy=far and dist2<6084.
	if item.proxy.visible!=show_proxy:item.proxy.visible=show_proxy
	if item.proxy.visible and model==item.node:item.proxy.transform=model.transform
	return far
const IDS=["noa","eli","tal","dan","or","gal","lev","kim","maya","ben"]
const NAMES=["Noa","Eli","Tal","Dan","Or","Gal","Lev","Kim","Maya","Ben"]
const HEBREW=["נועה","אלי","טל","דן","אור","גל","לב","קים","מאיה","בן"]
const COLORS=["f6b340","1c7f83","d96952","4b7794","884b55","5e957b","fff1c7","675a7d","309481","ac5a40"]

func build():
	var walks=[
		[[-9.7,-13.7]],[[85,-53]],[[61.7,19]],
		[[-8.8,8],[-8.8,47],[-23,50],[-55,50]],
		[[9.4,45],[9.4,9.7],[41,9.7],[9.4,9.7]],
		[[83,-39],[83,44]],[[89.4,49],[89.4,6],[93,6],[93,46]],
		[[28,-40],[28,-50],[46,-50],[46,-10]],
		[[-53,-8.4],[-9.3,-8.4],[-9.3,-47],[-48,-50]],
		[[-61.6,-18],[-61.6,-51],[-25,-51]]]
	for i in walks.size():
		var model=Person.new()
		add_child(model)
		model.build(COLORS[i],["334158","3c5364","525153"][i%3],["b97859","e3a579","955638"][i%3],["472e2b","262333","713d24"][i%3],false,i%3==0)
		model.position=Vector3(walks[i][0][0],0,walks[i][0][1])
		model.rotation.y=-PI/2 if i==0 or i==2 else PI/2
		model.phase=i
		var proxy=facade(model)
		proxy.hide()
		model.batch_rig()
		people.append({"node":model,"route":walks[i],"index":0,"dir":1,"wait":i*.6,"id":i,"proxy":proxy})
	for i in 6:
		var car=AnimatableBody3D.new()
		car.sync_to_physics=false
		car.collision_layer=4
		car.collision_mask=0
		var shape=CollisionShape3D.new()
		shape.shape=BoxShape3D.new()
		shape.shape.size=Vector3(1.94,1.53,4.33)
		shape.position.y=.83
		car.add_child(shape)
		var mesh=Auto.new()
		car.add_child(mesh)
		mesh.build(["407779","c44539","f7edd4","415573","e9ebdf","7fa7b4"][i],false)
		add_child(car)
		var proxy=facade(mesh)
		proxy.hide()
		mesh.batch_rig(false)
		cars.append({"node":car,"model":mesh,"s":float(i*86+18),"speed":6.5,"proxy":proxy})
		place(cars.back())

func road(distance):
	var s=fposmod(distance,504.)
	var x=clampf(s,0,136)-clampf(s-252.,0,136)-68.
	var z=clampf(s-136.,0,116)-clampf(s-388.,0,116)-58.
	return Vector3(x,0,z)

func place(c):
	# Smooth the rectangular route near the corners without cutting sidewalks.
	var before=road(c.s-5.6)
	var after=road(c.s+5.6)
	var tangent=after-before
	c.node.position=(before+road(c.s)*2.+after)*.25
	c.node.rotation.y=atan2(-tangent.x,-tangent.z)

func tick(dt,player,car,night,phase):
	for p in people:
		var m=p.node
		var speed=0.
		p.wait-=dt
		if m.position.distance_to(player)<2.8:
			var d=player-m.position
			m.rotation.y=lerp_angle(m.rotation.y,atan2(-d.x,-d.z),1.-exp(-dt*6))
		elif p.route.size()>1 and p.wait<=0:
			var target=p.route[p.index]
			var to=Vector3(target[0],0,target[1])-m.position
			if to.length()<.12:
				if p.index==p.route.size()-1: p.dir=-1
				elif p.index==0: p.dir=1
				p.index+=p.dir
				p.wait=1.2 if not night else 4.6
			else:
				speed=1.52+.11*(p.id%4)
				m.rotation.y=lerp_angle(m.rotation.y,atan2(-to.x,-to.z),1.-exp(-dt*7))
				m.position=m.position.move_toward(m.position+to,dt*speed)
		var distance=m.position.distance_squared_to(player)
		if distant(p,m,m.hips,distance):continue
		if distance<3600:
			m.animate(dt,speed)
		# Step sideways to leave space for a car that pulls up at the curb.
		var offset=car.to_local(m.position)
		var clearance=0.
		if absf(offset.z)<3.0 and absf(offset.x)<1.75:
			clearance=(1.82-absf(offset.x))*(-1. if offset.x<0 else 1.)
		var away=m.basis.inverse()*car.basis.x*clearance
		m.hips.position.x=lerpf(m.hips.position.x,away.x,1.-exp(-dt*11.))
		m.hips.position.z=lerpf(m.hips.position.z,away.z,1.-exp(-dt*11.))
	for c in cars:
		var m=c.node
		var stop=false
		var brake_line=INF
		for line in [58.,184.,310.,436.]:
			var allowed=2 if line in [58.,310.] else 0
			if phase!=allowed and c.s<=line and line-c.s<2.46:
				brake_line=line
				stop=true
		for obstacle in [player,car.position]:
			var v=m.to_local(obstacle)
			if absf(v.x)<2.32 and v.z<.4 and v.z> -8.8: stop=true
		for other in cars:
			var gap=fposmod(other.s-c.s,504.)
			if gap>0.01 and gap<7.5: stop=true
		c.speed=move_toward(c.speed,0. if stop else 7.4,dt*12.)
		c.s=fposmod(c.s+dt*c.speed,504.)
		if c.s>=brake_line:
			c.s=brake_line
			c.speed=0.
		place(c)
		if distant(c,c.model,c.model,m.position.distance_squared_to(player)):continue
		c.model.motion(dt,c.speed,0.,stop,night)
