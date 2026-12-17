extends "res://city/geometry.gd"
const Data=preload("res://festival/catalog.gd")
const RIM=Vector3(87,3.05,58)
const START=Vector3(106,-1.34,8)
var medals=[]
var trophies=[]
var stereo
var gym
var boat
var wake=[]
var hoops=[]
var target
var card
var sphere
var floater
var line
var rod
var night_lights=[]
var champion
var rider
var pulse=0.

func ring(where,rad,thickness,color,parent,rot=Vector3.ZERO):
	var torus=TorusMesh.new()
	torus.inner_radius=rad-thickness
	torus.outer_radius=rad+thickness
	torus.rings=32
	torus.ring_segments=8
	var m=MeshInstance3D.new()
	m.mesh=torus
	m.position=where
	m.rotation=rot
	m.material_override=paint(color,"glow",false)
	parent.add_child(m)
	return m

func pole(p,q,d,color):
	var v=q-p
	var up=Vector3.UP
	var n=tube((p+q)*.5,d,v.length(),color)
	n.quaternion=Quaternion(up,v.normalized())
	return n

func floodlight(p,color):
	var lamp=OmniLight3D.new()
	lamp.position=p
	lamp.omni_range=13.
	lamp.light_energy=4.5
	lamp.light_color=Color(color)
	night_lights.append(lamp)
	add_child(lamp)

func build():
	court()
	marina()
	arcade()
	home()
	MeshBatches.merge(self,get_children().filter(func(n):return n!=rod and n!=line),true)
	for p in Data.TOKENS:
		var coin=joint(p+Vector3.UP)
		base=coin
		tube(Vector3.ZERO,.84,.11,"e68816",Vector3(PI/2,0,0),"metal")
		ring(Vector3.ZERO,.38,.042,"ffc644",coin,Vector3(PI/2,0,0))
		for k in [-1,1]:
			tube(Vector3(0,0,k*.065),.51,.027,"ffe17d",Vector3(PI/2,0,0),"glow")
			for i in 3:
				box(Vector3(0,.07-i*.09,k*.086),Vector3(.46,.036,.02),"c76320")
		MeshBatches.merge(coin,coin.get_children())
		medals.append(coin)
	base=null
	target=joint(Vector3.ZERO)
	ring(Vector3(0,.1,0),2.47,.075,"ffc148",target)
	for i in 8:
		base=target
		tube(Vector3(sin(i*PI/4)*2.45,.53,cos(i*PI/4)*2.45),.06,1.1,"f9b433",Vector3.ZERO,"glow")
	base=null
	var person=preload("res://actors/person.gd").new()
	target.add_child(person)
	person.build("008b8e","26313a","bb865a","332d23",false,true)
	rider=person
	rider.position=Vector3(1.82,0,0)
	target.visible=false
	card=joint(Vector3.ZERO)
	ring(Vector3.ZERO,.83,.083,"ffad30",card,Vector3(PI/2,0,0))
	ring(Vector3.ZERO,.96,.026,"ffe3a1",card,Vector3(PI/2,0,0))
	card.visible=false

func court():
	var p=Vector3(87,0,62.9)
	box(p+Vector3.UP*.013,Vector3(12.6,.042,15.6),"146263")
	box(Vector3(87,.041,59.4),Vector3(4.78,.015,7.1),"b55b3c")
	for k in [-1,1]:
		box(p+Vector3(k*6.12,.064,0),Vector3(.09,.018,15.26),"ffebc4")
		box(p+Vector3(0,.064,k*7.56),Vector3(12.26,.018,.09),"ffebc4")
		box(Vector3(87+k*2.44,.067,59.18),Vector3(.082,.018,7.62),"ffebc4")
	for r in [1.8,5.9]:
		var center=Vector3(87,.072,63 if r<2 else 58)
		var count=48 if r<2 else 24
		for i in count:
			var angle=(i+.5)*TAU/48.
			box(center+Vector3(cos(angle)*r,0,sin(angle)*r),Vector3(.083,.019,r*.134),"ffebc4",Vector3(0,-angle,0))
	block(Vector3(87,1.95,56.72),Vector3(.27,3.9,.32),"122737")
	box(Vector3(87,1.,56.72),Vector3(.56,1.93,.53),"f3a433")
	box(Vector3(87,3.56,57.22),Vector3(2.37,1.42,.17),"f4edd7")
	for k in [-1,1]:
		for r in [1.,.41]:
			box(Vector3(87+k*r,3.56,57.32),Vector3(.044,1.14*r,.028),"ce4a29")
			box(Vector3(87,3.56+k*.544*r,57.32),Vector3(2.*r,.044,.028),"ce4a29")
	ring(RIM,.353,.036,"fc5126",self)
	box(RIM+Vector3(0,0,-.51),Vector3(.18,.07,.42),"cc442e")
	for i in 12:
		for k in [-1,1]:
			var a=TAU*i/12.
			pole(RIM+Vector3(sin(a)*.34,0,cos(a)*.34),RIM+Vector3(sin(a+k)*.19,-.49,cos(a+k)*.19),.011,"fff3dc")
	sign_text("Q U A Y     /     0 2",Vector3(87,4.43,57.17),.27,"fff0c2")
	for k in [-1,1]:
		var lp=Vector3(87+6*k,0,55.72)
		tube(lp+Vector3.UP*2.94,.135,5.88,"2a3b46")
		box(lp+Vector3.UP*5.9,Vector3(1.6,.37,.39),"ffefcb",Vector3.ZERO,"glow")
		floodlight(lp+Vector3.UP*4.7+Vector3(0,0,4.),"ffefca")
	sphere=joint(Vector3(87,.26,63.8))
	base=sphere
	ball(Vector3.ZERO,Vector3.ONE*.47,"f17420")
	for r in [Vector3.ZERO,Vector3(0,0,PI/2),Vector3(PI/2,0,0)]:
		var seam=ring(Vector3.ZERO,.233,.009,"322530",sphere,r)
		seam.material_override=paint("452e28","",false)
	base=null

func marina():
	for i in 2:
		var p=Vector3(95.,0,9 if i==0 else -15)
		box(p+Vector3.UP*.68,Vector3(.53,1.34,2.16),"173b4e")
		box(p+Vector3.UP*1.37,Vector3(.67,.08,2.25),"ffb346")
		sign_text("W A K E" if i==0 else "P I E R    9",p+Vector3(-.28,1,0),.24,"fff8db",-PI/2)
		floodlight(p+Vector3(-1,3,0),"81eae8")
	for side in [-1,1]:
		box(Vector3(99,-.57,9+side*2.3),Vector3(7,.59,1.4),"955432")
		for j in 7:
			box(Vector3(96+j,-.22,9+side*2.3),Vector3(.953,.18,1.43),"c68448")
		tube(Vector3(102,0,9+side*2.3),.31,3.1,"193849")
		tube(Vector3(102,1.47,9+side*2.3),.34,.23,"6fe4c3",Vector3.ZERO,"glow")
	rod=pole(Vector3(94.4,1.,-13.9),Vector3(99.2,3.1,-15),.059,"db9434")
	line=pole(Vector3(99.2,3.1,-15),Vector3(105,-1.21,-15),.011,"fff3ce")
	floater=joint(Vector3(105,-1.21,-15))
	base=floater
	tube(Vector3.ZERO,.34,.49,"ef5530")
	tube(Vector3(0,.24,0),.32,.18,"fff9cb",Vector3.ZERO,"glow")
	ring(Vector3(0,-.05,0),.73,.023,"7bfaf2",floater)
	base=null
	boat=joint(START)
	base=boat
	ball(Vector3(0,.23,0),Vector3(2.46,1.22,5.5),"eb5834")
	ball(Vector3(0,.48,0),Vector3(2.61,.98,5.47),"fdf0d6")
	ball(Vector3(0,.74,.34),Vector3(2.09,.56,3.1),"123243")
	ball(Vector3(0,.93,-1.28),Vector3(1.62,.27,1.58),"19a591")
	box(Vector3(0,1.18,-.83),Vector3(1.8,.44,.1),"36849c",Vector3(-.43,0,0),"glass")
	for k in [-1,1]:
		ball(Vector3(1.04*k,.75,.2),Vector3(.43,.44,3.56),"ec572d")
		box(Vector3(.45*k,.54,2.28),Vector3(.62,.91,.77),"142b41")
		box(Vector3(.45*k,.84,2.28),Vector3(.65,.18,.79),"0b988b")
		box(Vector3(.45*k,.58,2.69),Vector3(.42,.08,.05),"ff623e",Vector3.ZERO,"glow")
	ball(Vector3(0,1.26,.17),Vector3(.67,.86,.56),"f2732f")
	ball(Vector3(0,1.83,.12),Vector3(.45,.43,.46),"233149")
	ball(Vector3(0,1.91,.12),Vector3(.47,.33,.48),"ffbc4d")
	box(Vector3(0,1.91,-.108),Vector3(.378,.048,.44),"ffbc4d")
	box(Vector3(0,1.32,.432),Vector3(.35,.42,.08),"193348")
	for i in [-1,1]:
		ball(Vector3(.346*i,1.37,.04),Vector3(.195,.53,.211),"f2732f",Vector3(.33,0,.2*i))
		ball(Vector3(.36*i,1.24,-.21),Vector3(.179,.47,.183),"193348",Vector3(1.34,0,0))
		ball(Vector3(.33*i,1.29,-.445),Vector3(.164,.166,.21),"c6835a")
		box(Vector3(.11*i,1.36,.48),Vector3(.058,.22,.021),"ffca5d",Vector3(0,0,-.2))
	for i in 36:
		wake.append(ball(Vector3.ZERO,Vector3.ONE,"bffef0"))
	base=null
	for i in 8:
		var frame_node=joint(Vector3.ZERO)
		var arch=ring(Vector3.ZERO,3.79,.148,"ffbd32",frame_node,Vector3(PI/2,0,0))
		base=frame_node
		for k in [-1,1]:
			tube(Vector3(3.53*k,-.78,0),.89,1.87,"d95331")
			tube(Vector3(3.53*k,-.42,0),.92,.31,"fff6d9")
		hoops.append([frame_node,arch])
		frame_node.visible=false
		base=null

func arcade():
	reference(Vector3(11,0,20),-PI/2)
	for side in [-1,1]:
		var p=Vector3(side*2.48,0,0)
		box(p+Vector3.UP*.7,Vector3(1.16,1.4,.73),"153545")
		box(p+Vector3.UP*1.71,Vector3(1.2,.94,.67),"ef6738")
		box(p+Vector3(0,1.72,.35),Vector3(.97,.72,.06),"122e42")
		for n in 4:
			box(p+Vector3(0,1.53+n*.12,.39),Vector3(.77-n*.12,.065,.01),"69edbc",Vector3.ZERO,"glow")
		box(p+Vector3(0,1.25,.48),Vector3(1.21,.19,.52),"f6bd53")
		ball(p+Vector3(.29,1.44,.52),Vector3(.16,.22,.16),"d53821")
	box(Vector3(0,2.95,.08),Vector3(7.51,.85,.41),"092437")
	box(Vector3(0,2.51,.1),Vector3(7.63,.11,.51),"5ee9c2",Vector3.ZERO,"glow")
	sign_text("Q U A Y    •    F E S T I V A L",Vector3(0,2.97,.31),.54,"ffcc52")
	reference(Vector3.ZERO)
	floodlight(Vector3(9.6,3.,20),"fce6ab")

func home():
	stereo=joint(Vector3(-144.13,1.86,.93))
	base=stereo
	box(Vector3.ZERO,Vector3(.16,1.28,2.59),"142632")
	box(Vector3(-.1,0,0),Vector3(.07,1.14,2.41),"145365")
	for i in 14:
		box(Vector3(-.16,0,-1.05+i*.16),Vector3(.08,.16+.76*absf(sin(i*4.)),.094),"68e6b8",Vector3.ZERO,"glow")
	gym=joint(Vector3(-154.25,0,1.19))
	base=gym
	box(Vector3(0,.04,0),Vector3(1.7,.07,2.77),"1f8698")
	for k in [-1,1]:
		tube(Vector3(.36*k,.19,.3),.08,.81,"bccbcf",Vector3(PI/2,0,0))
		for z in [-.02,.61]:
			tube(Vector3(.36*k,.19,z),.33,.19,"203846",Vector3(PI/2,0,0))
	base=null
	box(Vector3(-156.1,1.24,.61),Vector3(.34,.13,4.72),"90503a")
	for i in 9:
		var award=joint(Vector3(-156.02,1.31,-1.37+i*.49))
		base=award
		tube(Vector3(0,.064,0),.35,.13,"162d44")
		tube(Vector3(0,.205,0),.094,.2,"d99a34")
		ball(Vector3(0,.395,0),Vector3(.34,.36,.34),"ffc148",Vector3.ZERO,"metal")
		trophies.append(award)
	base=null
	champion=sign_text("Q U A Y    /    9",Vector3(-156,2.39,.65),.49,"ffd665",PI/2)

func sync(s):
	for i in medals.size(): medals[i].visible=not (s.tokens & (1<<i))
	for i in trophies.size(): trophies[i].visible=(s.stamps & (1<<i))!=0
	stereo.visible=s.hi_fi
	gym.visible=s.gym
	champion.visible=s.festival_claimed

func reset_round():
	sphere.position=Vector3(87,.26,63.8)
	boat.position=Vector3(100,-1.34,9)
	boat.rotation=Vector3.ZERO
	for w in wake: w.visible=false
	for h in hoops: h[0].visible=false
	target.visible=false
	card.visible=false

func tick(dt,night):
	pulse+=dt
	for i in medals.size():
		var coin=medals[i]
		coin.rotation.y=pulse*1.7+i
		coin.position.y=1.05+.13*sin(3.*pulse+i)
	floater.position.y=-1.2+.082*sin(3*pulse)
	boat.position.y=-1.34+sin(pulse*3.6)*.075
	for l in night_lights: l.visible=night
