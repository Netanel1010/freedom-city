extends "res://city/geometry.gd"
const D=preload("res://quay/data.gd")
var pickups=[]
var critters=[]
var plots=[]
var dock
var ruin
var boat
var ghost
var marker
var sparks=[]
var age=0.
var burst_point
var burst_time=0.
var plot_instances={}
var plot_templates={}
var detail=true
var economy=false
var distant_clock=0.
var ghost_id=-1
var sea_friend

func grove(p,n):
	frame.origin=p
	var col=["298674","59a357","e69744","e26151"][n%4]
	tube(Vector3(0,1.61,0),.51,3.32,"784d40",Vector3(0,0,-.12))
	for i in 5:
		var a=i*2.399
		ball(Vector3(cos(a)*1.14,3.7+i*.33,sin(a)*1.14),Vector3(3.2,2.5,3.3),col if i%2 else ["72ad62","99bb4a","ffc04b","f78c53"][n%4])
		ball(Vector3(cos(a)*1.6,3.28+i*.24,sin(a)*1.6),Vector3(.42,.5,.42),"fe7341")
	frame=Transform3D.IDENTITY
	solid(p+Vector3.UP*1.5,Vector3(.65,3,.65))

func pile(k):
	if k==0:
		for i in 3:
			var p=Vector3(.06,.19+.25*(i/2),-.18+.37*(i%2)+.18*(i/2))
			tube(p,.34,1.13,"915639",Vector3(0,0,PI/2))
			for dir in [-1,1]:
				tube(p+Vector3.RIGHT*dir*.57,.27,.025,"ffc278",Vector3(0,0,PI/2))
		box(Vector3(.17,.39,.02),Vector3(.12,.16,.8),"e4b15d")
	elif k==1:
		for i in 4:
			ball(Vector3(sin(i*2.)*.33,.22+.14*i,cos(i*2.)*.25),Vector3(.76,.61,.65),["56637a","7993a7","c3d5da","879eaf"][i])
	elif k==2:
		for i in 7:
			var r=Vector3(sin(i*2.4),0,cos(i*2.4))
			ball(r*.38+Vector3.UP*.32,Vector3(.57,.63,.58),"458b42" if i%2 else "78b838")
			ball(r*.43+Vector3.UP*(.55+i*.04),Vector3.ONE*.34,"ff543c" if i%2 else "ffb740")
	else:
		for i in 5:
			var v=Vector3(cos(i*2.4)*.41,.68,sin(i*2.4)*.41)
			box(v,Vector3(.36,1.45,.36),"56fddd" if i%2 else "9c83ff",Vector3(.25,i,.48),"glow")

func animal(j):
	var body=joint(Vector3.ZERO)
	base=body
	var skin=["e96b36","359684","6d8de0","9554c5"][j]
	var accent=["ffc03d","cce251","83eeef","ff9dd6"][j]
	ball(Vector3(0,.56,.05),Vector3(1.13,1.04,1.21),skin)
	ball(Vector3(0,.51,-.39),Vector3(.95,.79,.47),"fff0cf")
	for side in [-1,1]:
		ball(Vector3(side*.27,.71,-.584),Vector3(.146,.203,.093),"1e2735")
		ball(Vector3(side*.24,.74,-.628),Vector3(.046,.063,.024),"ffffff")
		ball(Vector3(side*.38,.52,-.54),Vector3(.142,.074,.06),"f58e76")
		ball(Vector3(side*.23,.123,-.26),Vector3(.29,.23,.49),accent)
		ball(Vector3(side*.37,1.,.05),Vector3(.26,.57,.36),skin,Vector3(.21,0,-side*.48))
		ball(Vector3(side*.379,1.03,-.05),Vector3(.17,.35,.28),accent,Vector3(.21,0,-side*.48))
	ball(Vector3(0,.56,-.617),Vector3(.18,.12,.1),"483640")
	var leaf=joint(Vector3(0,1.02,0),body)
	base=leaf
	for side in [-1,1]: ball(Vector3(side*.139,.18,0),Vector3(.2,.52,.18),accent,Vector3(0,0,-side*.81))
	base=body
	ball(Vector3(0,.47,.67),Vector3(.5,.52,.55),accent)
	for part in leaf.get_children():part.reparent(body)
	MeshBatches.merge(body,body.get_children())
	leaf.queue_free()
	critters.append(body)
	base=null

func build():
	batch=true
	box(Vector3(22,-.022,40),Vector3(19.4,.1,16.85),"91b956")
	for x in [12.5,31.45]:
		for i in 9:
			box(Vector3(x,.36,32+i*2),Vector3(.15,.82,.18),"99522f")
			if i not in [3,4,8]:
				box(Vector3(x,.56,33+i*2),Vector3(.13,.16,2.),"ffc171")
	for i in 13:
		for z in [31.17,48.6]:
			var x=12.+i*1.65
			if absf(x-22.)<2.5: continue
			ball(Vector3(x,.29,z),Vector3(1.67,1.13,1.45),"489258")
			for j in 3: ball(Vector3(x-.47+.45*j,.83,z),Vector3.ONE*.25,"ff9851" if j%2 else "ffeb99")
	for x in [19.8,24.2]:
		box(Vector3(x,1.69,30.77),Vector3(.29,3.44,.29),"804833")
		box(Vector3(x,2.75,30.45),Vector3(.41,.59,.44),"ffc149",Vector3.ZERO,"glow")
	box(Vector3(22,3.5,30.77),Vector3(5.63,.85,.34),"18413a")
	box(Vector3(22,3.96,30.77),Vector3(6,.11,.51),"d48940")
	sign_text("S U N Y A R D",Vector3(22,3.51,30.58),.45,"ffdb84",PI)
	for a in [[14,29],[30,29],[33,49],[39,42],[37,26],[49,30],[12,49],[42,38]]:
		grove(Vector3(a[0],0,a[1]),a[0]%4)
	finish_batch()
	tube(Vector3(166,-1.19,-128),31.,2.32,"deaf6b")
	tube(Vector3(166,-.36,-128),28.,.73,"77aa5a")
	for i in 34:
		var pos=Vector3(166,0,-128)+Vector3(sin(i*TAU/34.),0,cos(i*TAU/34.))*14.
		ball(pos,Vector3(3,.5+absf(sin(i))*1.4,3),"789e7b" if i%3 else "857b71")
	for k in [-1,1]:
		box(Vector3(166+k*2.7,2.45,-133),Vector3(1.57,5.4,2.17),"405265",Vector3(0,.09,k*.11))
		box(Vector3(166+k*2.7,2.81,-131.86),Vector3(.4,1.7,.08),"87fdce",Vector3(0,0,.53),"glow")
	box(Vector3(166,5.26,-133),Vector3(8.5,1.42,2.33),"687882")
	box(Vector3(166,6.1,-133),Vector3(9,.43,2.6),"78bd62")
	for i in 55:
		var p=Vector3(166,0,-128)+Vector3(sin(i*2.4),0,cos(i*2.4))*(5.+i%8)
		ball(p,Vector3(1.13,.63,.85),"489353")
		ball(p+Vector3.UP*.32,Vector3(.32,.48,.26),"ff9d48" if i%2 else "edd5ff")
	base=null
	solid(Vector3(166,-.5,-128),Vector3(24.6,.94,24.6))
	for side in [-1,1]:
		solid(Vector3(166+side*12.18,1.8,-128),Vector3(.4,5.,25.)).collision_layer=16
		solid(Vector3(166,1.8,-128+side*12.18),Vector3(25.,5.,.4)).collision_layer=16
		solid(Vector3(166+side*2.7,2.5,-133),Vector3(1.65,5.1,2.1))
	for i in 7: grove(Vector3(166+cos(i*1.14)*10.,0,-128+sin(i*1.14)*9.),i)
	finish_batch()
	batch=false
	dock=joint(D.DOCK)
	base=dock
	for side in [-1,1]:
		tube(Vector3(1.73,1.4,side*2.58),.28,3.4,"7d4d39")
		tube(Vector3(1.73,3.02,side*2.58),.43,.51,"ffc963",Vector3.ZERO,"glow")
	box(Vector3(1.73,2.58,0),Vector3(.23,.77,5.2),"075961")
	sign_text("E C H O   /   7",Vector3(94.57,2.57,-35),.44,"ffe7a6",-PI/2)
	ruin=joint(D.DOCK)
	base=ruin
	for i in 5: box(Vector3(3.+i*.84,-.26-i*.12,sin(i)),Vector3(.72,.24,4.56),"7a523b",Vector3(.15*i,.03,-.08))
	boat=joint(D.DOCK)
	base=boat
	for i in 7: box(Vector3(3.+i*.84,-.26,0),Vector3(.79,.4,4.56),"d08945")
	ball(Vector3(10,-.95,0),Vector3(3.77,2.,7.6),"149994")
	ball(Vector3(10,-.65,0),Vector3(3.68,1.66,7.44),"ffe3a5")
	box(Vector3(10,.61,0),Vector3(2.59,1.48,3.31),"2183ac")
	box(Vector3(10,1.48,0),Vector3(2.92,.23,3.73),"ff7042")
	for i in [-1,0,1]: box(Vector3(8.66,.73,i),Vector3(.09,.97,.76),"ffdf8b",Vector3.ZERO,"glow")
	for prop in [dock,ruin,boat]:MeshBatches.merge(prop,prop.get_children())
	base=null
	for loc in D.NODES:
		var piece=joint(Vector3(loc[0],0,loc[1]))
		base=piece
		pile(loc[2])
		box(Vector3(0,1.47,0),Vector3.ONE*.22,"ffd65f" if loc[2]!=4 else "86ffe7",Vector3(0,.32,PI/4),"glow")
		MeshBatches.merge(piece,piece.get_children())
		pickups.append(piece)
	base=null
	for i in 4: animal(i)
	marker=joint(Vector3.ZERO)
	base=marker
	for i in 4: box(Vector3(0,.044,0).rotated(Vector3.UP,PI/2*i)+Vector3(.987,0,0).rotated(Vector3.UP,PI/2*i),Vector3(.08,.1,2.),"81ffd7",Vector3(0,PI/2*i,0),"glow")
	marker.visible=false
	base=null
	for i in 16:
		var dot=box(Vector3.ZERO,Vector3.ONE*.105,"fff39a" if i%2 else "60f4bf",Vector3.ZERO,"glow")
		dot.visible=false
		sparks.append(dot)

func plot_template(kind):
	if plot_templates.has(kind):return plot_templates[kind]
	var obj=joint(Vector3.ZERO)
	obj.hide()
	base=obj
	var size=Vector3(1.78,1.,1.78)
	match kind:
		0,4:
			var height=1.42 if kind==0 else 2.45
			for i in 8:
				for j in [-1,1]: box(Vector3(j*.81,height*(i+.5)/8.,0),Vector3(.19,height*.12,1.82),"be6f36" if i%2 else "d98941")
				box(Vector3(0,height*(i+.5)/8.,.77),Vector3(1.56,height*.12,.17),"c5793c")
			for k in [-1,1]:
				box(Vector3(k*.65,height*.5,-.78),Vector3(.35,height,.18),"f8bd6c")
				box(Vector3(k*.48,height+.25,0),Vector3(1.27,.19,2.09),"0d777a",Vector3(0,0,-k*.57))
			box(Vector3(0,height+.58,0),Vector3(.29,.17,2.12),"f99b33")
			box(Vector3(0,height-.14,-.86),Vector3(1.5,.28,.17),"f8bd6c")
			ball(Vector3(0,.117,-.18),Vector3(1.25,.24,1.2),"e6624d")
			size.y=height
		1:
			box(Vector3(0,.15,0),Vector3(1.98,.34,1.98),"a35a36")
			box(Vector3(0,.333,0),Vector3(1.8,.067,1.8),"573326")
			var crop=joint(Vector3(0,.34,0),obj)
			crop.name="crop"
			base=crop
			pile(2)
			size.y=.36
		2,3:
			for k in [-1,1]:
				box(Vector3(k*.82,.51,0),Vector3(.17,1.02,.21),"965b33")
			for i in 2:
				box(Vector3(0,.44+i*.39,.06),Vector3(1.83,.21,.16),"faba64")
			if kind==3: box(Vector3(0,.47,-.34),Vector3(1.96,.16,.81),"c37436")
			size.z=.28 if kind==2 else 1.36
		5,6:
			tube(Vector3(0,1.,0),.22,2.,"165571")
			tube(Vector3(0,.25,0),.84,.5,"644a56")
			ball(Vector3(0,1.95,0),Vector3(.74,1.,.74),"a6ffe7",Vector3.ZERO,"glow")
			var fan=joint(Vector3(0,2.,0),obj)
			fan.name="fan"
			base=fan
			for i in 4:
				var a=i*PI*.5
				if kind==6: box(Vector3(.58*sin(a),.58*cos(a),-.35),Vector3(.28,.82,.12),"ffb33e",Vector3(0,0,-a))
			size=Vector3(.86,2.2,.86)
	base=null
	MeshBatches.merge(obj,obj.get_children())
	for moving in obj.get_children():
		if moving.name in ["crop","fan"]:MeshBatches.merge(moving,moving.get_children())
	MeshBatches.arrays_by_mesh.clear()
	obj.set_meta("footprint",size)
	plot_templates[kind]=obj
	return obj

func model(kind,pos,rot,preview=false):
	var template=plot_template(kind)
	var obj=template.duplicate(0)
	obj.position=pos
	obj.rotation.y=rot*PI*.5
	add_child(obj)
	obj.show()
	if not preview:
		var size:Vector3=template.get_meta("footprint")
		var collision=solid(pos+Vector3.UP*size.y*.5,size,rot*PI*.5)
		collision.reparent(obj)
	return obj

func sync(s):
	for i in pickups.size(): pickups[i].visible=not i in s.picked
	boat.visible=s.restored
	ruin.visible=not s.restored
	# Retain each unchanged model and collision body through edits, growth and saves.
	var next={}
	plots.clear()
	for part in s.built:
		var key=Vector4i(part[0],part[1],part[2],part[3])
		var plot=plot_instances.get(key)
		if plot==null:plot=model(part[0],D.site(part),part[3])
		next[key]=plot
		plots.append(plot)
		if part[0]==1:plot.get_node("crop").scale=Vector3.ONE*(.35+.21*part[4])
	for key in plot_instances:
		if not next.has(key):
			var removed=plot_instances[key]
			remove_child(removed)
			removed.queue_free()
	plot_instances=next

func burst(p):
	burst_point=p
	burst_time=.63

func tick(dt,s,player):
	age+=dt
	if burst_time>0.:
		burst_time-=dt
		for i in sparks.size():
			var f=1.-burst_time/.63
			var dot=sparks[i]
			dot.visible=burst_time>0. and detail
			dot.position=burst_point+Vector3(sin(i*2.4)*f,.42+2.2*f-1.4*f*f,cos(i*2.4)*f)
			dot.scale=Vector3.ONE*.105*maxf(.02,1.-f)
	for i in pickups.size():
		if pickups[i].visible and player.distance_squared_to(pickups[i].position)<1200.:
			var height=.047+sin(3.*age+i)*.045 if detail else 0.
			if pickups[i].position.y!=height:pickups[i].position.y=height
	for i in plots.size():
		if s.built[i][0]==6: plots[i].get_node("fan").rotate_z(dt*1.3)
	distant_clock+=dt
	var distant_update=distant_clock>=.2 or dt==0.
	var span=distant_clock
	if distant_update:distant_clock=0.
	for i in critters.size():
		var p=critters[i]
		var a=D.FRIENDS[i]
		var start=Vector3(a[0],0,a[1])
		if s.bonds[i]>0 and i==0:
			for part in s.built:
				if part[0]==0: start=D.site(part)+Vector3(0,0,-1.35).rotated(Vector3.UP,part[3]*PI*.5)
		var dist=start.distance_to(player)
		var distant=economy and dist>25.
		if distant and not distant_update:continue
		var step=span if distant else dt
		var target=start+Vector3(sin(age*.83+i),0,cos(age*.65))*.65
		if dist<4. and dist>1.6: target=start.lerp(player,.24)
		if p.position.distance_to(start)>5.: p.position=target
		var heading=player-p.position if dist<6. else target-p.position
		if heading.length()>.06: p.rotation.y=lerp_angle(p.rotation.y,atan2(-heading.x,-heading.z),1.-exp(-6.*step))
		p.position=p.position.lerp(target,1.-exp(-3.*step))
		var pulse=absf(sin(age*(2.7+i*.36)+i))
		p.position.y=pulse*(.22 if dist<4. else .11) if detail else .04
		p.scale.y=1.+.07*pulse if detail else 1.
