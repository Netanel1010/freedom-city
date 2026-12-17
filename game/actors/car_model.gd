extends "res://city/geometry.gd"
var wheels=[]
var lamps=[]
var brake=[]
var suspension
var active=false
var paintwork=[]
var signals=[]
var spoiler
var trim

# Tapered cross sections, laid out from the lower sill to the roof.
func shell(rows,color,style):
	var st=SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var last=[]
	for row in rows:
		var y=row[0]
		var w=row[1]
		var a=row[2]
		var b=row[3]
		var ring=[Vector3(-w*.8,y,a),Vector3(w*.8,y,a),Vector3(w,y,a+.28),Vector3(w,y,b-.27),Vector3(.8*w,y,b),Vector3(-.8*w,y,b),Vector3(-w,y,b-.27),Vector3(-w,y,a+.28)]
		if not last.is_empty():
			for i in 8:
				var j=(i+1)%8
				for point in [last[i],last[j],ring[j],last[i],ring[j],ring[i]]:
					st.add_vertex(point)
		last=ring
	for i in range(1,7):
		for point in [last[0],last[i],last[i+1]]:
			st.add_vertex(point)
	st.generate_normals()
	var element=MeshInstance3D.new()
	element.mesh=st.commit()
	element.material_override=paint(color,style,false)
	suspension.add_child(element)
	return element

func build(color="f3a139",owned=true):
	suspension=joint(Vector3.ZERO)
	base=suspension
	box(Vector3(0,.355,0),Vector3(1.73,.175,3.95),"202837")
	paintwork.append(shell([[.36,.9,-2.12,2.1],[.68,.95,-2.18,2.14],[.91,.945,-2.13,2.12],[1.035,.88,-1.47,1.91]],color,"metal"))
	shell([[1.,.86,-1.43,1.9],[1.51,.706,-.59,1.44],[1.556,.675,-.38,1.31]],"173647","glass")
	shell([[1.51,.739,-.6,1.47],[1.608,.688,-.47,1.39]],"f2ebda" if owned else color,"metal")
	box(Vector3(0,1.52,1.44),Vector3(1.46,.074,.28),"222f39")
	box(Vector3(0,.558,-2.141),Vector3(1.48,.185,.104),"151d25")
	box(Vector3(0,.785,-2.17),Vector3(1.59,.272,.079),"263540")
	box(Vector3(0,.504,2.076),Vector3(1.48,.206,.184),"242d36")
	box(Vector3(0,.415,-2.118),Vector3(1.52,.071,.119),"b2bdc0",Vector3.ZERO,"metal")
	for k in [-1,1]:
		box(Vector3(k*.805,1.285,.346),Vector3(.055,.536,.112),"152936",Vector3(0,0,k*.285))
		paintwork.append(box(Vector3(k*.777,1.279,-.837),Vector3(.066,.071,1.08),color,Vector3(-.595,k*.094,0)))
		paintwork.append(box(Vector3(k*.749,1.267,1.575),Vector3(.139,.077,.746),color,Vector3(.779,-k*.15,0)))
		box(Vector3(k*.919,.555,0),Vector3(.072,.12,3.53),"25343c")
		box(Vector3(k*.949,.761,.32),Vector3(.01,.475,.018),"664934")
		for z in [.125,1.15]:
			box(Vector3(.949*k,.921,z),Vector3(.04,.039,.207),"203340")
		paintwork.append(ball(Vector3(.976*k,1.167,-.859),Vector3(.32,.153,.217),color))
		box(Vector3(k*.941,.718,-1.804),Vector3(.055,.105,.188),"f79a36")
		box(Vector3(k*.61,.794,-2.199),Vector3(.395,.144,.039),"fff4ce",Vector3.ZERO,"glow")
		box(Vector3(k*.585,.852,2.123),Vector3(.419,.151,.076),"9c1e29")
		brake.append(box(Vector3(k*.585,.866,2.17),Vector3(.404,.056,.021),"ff2d24",Vector3.ZERO,"glow"))
		for s in [-1,1]:
			var z=s*1.346
			ball(Vector3(k*.899,.401,z),Vector3(.166,.926,.987),"1a242d")
			var pivot=joint(Vector3(k*.9,.412,z))
			wheels.append(pivot)
			base=pivot
			tube(Vector3.ZERO,.816,.246,"151d29",Vector3(0,0,PI/2))
			tube(Vector3(k*.129,0,0),.566,.032,"adb4bb",Vector3(0,0,PI/2),"metal")
			tube(Vector3(k*.149,0,0),.463,.031,"324454",Vector3(0,0,PI/2),"metal")
			tube(Vector3(k*.179,0,0),.139,.033,"c5c7c7",Vector3(0,0,PI/2))
			if owned:
				for n in 5:
					box(Vector3(k*.166,0,0),Vector3(.017,.035,.476),"dbe2dc",Vector3(n*PI/5.,0,0),"metal")
			base=suspension
		if owned:
			var light=SpotLight3D.new()
			light.position=Vector3(k*.64,.8,-2.2)
			light.spot_range=27
			light.spot_angle=28
			light.light_energy=7.8
			light.rotation.x=-.1
			light.visible=false
			lamps.append(light)
			add_child(light)
	box(Vector3(0,.742,2.157),Vector3(.57,.178,.031),"fff0be")
	if owned:
		var label=sign_text("FC • 022",Vector3(0,.744,2.179),.106,"082737")
		label.reparent(suspension)
		box(Vector3(0,.824,-2.22),Vector3(.134,.093,.02),"e6d7bc")
		box(Vector3(0,1.607,1.1),Vector3(.05,.33,.049),"223639",Vector3(-.48,0,0))
		spoiler=joint(Vector3(0,1.23,1.98),suspension)
		base=spoiler
		box(Vector3(0,.13,.0),Vector3(1.99,.073,.36),"172834",Vector3(.13,0,0),"metal")
		for k in [-1,1]:
			box(Vector3(.62*k,-.061,0),Vector3(.08,.39,.17),"1d2a33")
			paintwork.append(box(Vector3(.973*k,.13,0),Vector3(.05,.21,.39),color))
		spoiler.visible=false
		trim=joint(Vector3.ZERO,suspension)
		base=trim
		box(Vector3(0,1.36,2.17),Vector3(1.96,.054,.06),"ffb520",Vector3.ZERO,"glow")
		for k in [-1,1]:
			box(Vector3(k*.18,1.61,.42),Vector3(.135,.015,1.56),"f2ad20")
			box(Vector3(k*.96,.64,0),Vector3(.032,.065,3.31),"ffbd33",Vector3.ZERO,"glow")
		trim.visible=false
	base=null
	if owned:batch_rig(true)

func batch_rig(owned):
	for pivot in wheels:MeshBatches.merge(pivot,pivot.get_children())
	MeshBatches.merge(suspension,suspension.get_children().filter(func(n):return (not owned or not n in paintwork) and not n in brake))

func customize(color,wing,gold):
	for mesh in paintwork:
		mesh.material_override=paint(color,"metal",false)
	spoiler.visible=wing
	trim.visible=gold

func motion(dt,speed,steer,slowing,headlights):
	for i in wheels.size():
		var w=wheels[i]
		w.rotation.x=wrapf(w.rotation.x-speed*dt/.41,-PI,PI)
		w.rotation.y=steer*.39 if i%2==0 else 0.
	for l in lamps:
		l.visible=headlights
	for m in brake:
		m.visible=slowing or headlights
	suspension.rotation.z=lerpf(suspension.rotation.z,-steer*speed*.004,1.-exp(-8.*dt))
	suspension.rotation.x=lerpf(suspension.rotation.x,-.047 if slowing else 0.,1.-exp(-9.*dt))
	suspension.position.y=sin(Time.get_ticks_msec()*.014)*minf(.015,absf(speed)*.001)
