extends "res://city/geometry.gd"


const PLACES = {
	"yard":Vector3(22,0,40), "dock":Vector3(93,0,-35),
	"home":Vector3(-10.6,0,22), "cafe":Vector3(-10.6,0,-15), "pier":Vector3(85,0,-54),
	"market":Vector3(61.7,0,18), "park":Vector3(28,0,-28), "garage":Vector3(-61.6,0,-23),
	"exit":Vector3(-150,0,3.65), "bed":Vector3(-154,0,-2.1),"desk":Vector3(-146,0,-2.5)
}
var rng = RandomNumberGenerator.new()
var lights = []
var sun = DirectionalLight3D.new()
var sea=MeshInstance3D.new()
var sky = ShaderMaterial.new()
var env = Environment.new()
var cart
var interior_lights=[]
var beacon
var is_night = false
var weather_time = 0.
var signals=[]
var cross_phase=-1
var day = 1.
var economy=false
var lamps_enabled = true
var grounds=[]
var gate
var stage_light
var seagulls = []

func build():
	rng.seed = 701
	batch = true
	atmosphere()
	street_grid()
	harbour()
	finish_batch()
	buildings()
	finish_batch()
	park()
	details()
	finish_batch()
	apartment()
	finish_batch()
	batch = false
	reference(Vector3.ZERO)
	for i in 9:
		var bird = joint(Vector3(77+i*2,12+i%4,-16+i*5))
		base = bird
		for k in [-1,1]:
			box(Vector3(.27*k,0,0),Vector3(.59,.055,.16),"ffefd6",Vector3(0,0,k*.35))
			box(Vector3(.71*k,.035,0),Vector3(.35,.04,.12),"344058",Vector3(0,0,-k*.35))
		MeshBatches.merge(bird,bird.get_children())
		seagulls.append(bird)
	base=null
	var signal_start=get_child_count()
	for junction in [Vector3.ZERO,Vector3(70,0,0),Vector3(-70,0,0),Vector3(0,0,60),Vector3(0,0,-60)]:
		for i in 4:
			signal_post(junction,i)
	var bulbs=[]
	for post in signals:bulbs.append_array(post[1])
	MeshBatches.merge(self,get_children().slice(signal_start).filter(func(n):return not n in bulbs),true)
	cart=joint(Vector3(87,0,14))
	base=cart
	box(Vector3(0,.68,0),Vector3(1.32,.94,2.74),"126263")
	box(Vector3(0,1.21,0),Vector3(1.54,.16,2.88),"f3c89c")
	for side in [-1,1]:
		tube(Vector3(0,1.92,side*1.22),.097,1.69,"334452")
		for k in [-1,1]:
			tube(Vector3(.59*k,.33,1.02*side),.65,.2,"24324b",Vector3(0,0,PI/2))
	for n in 11:
		box(Vector3(0,2.66,(n-5)*.302),Vector3(1.89,.19,.305),"ffa934" if n%2==0 else "ffede2")
	box(Vector3(.08,1.65,-.62),Vector3(.86,.68,.8),"333e52")
	for n in 4:
		tube(Vector3(-.43,1.42,.18+n*.24),.145,.25,"fff6d4")
	var board=sign_text("Q U A Y    •    C O F F E E",Vector3(86.19,.78,14),.207,"ffe3a1",-PI/2)
	board.reparent(cart)
	base=null
	MeshBatches.merge(cart,cart.get_children())
	cart.visible=false
	gate=joint(Vector3.ZERO)
	base=gate
	for k in [-1,1]:
		tube(Vector3(k*4.8,1.88,0),.21,3.76,"ffa431",Vector3.ZERO,"glow")
		box(Vector3(k*4.8,.23,0),Vector3(.67,.46,.67),"142b3a")
	box(Vector3(0,3.87,0),Vector3(9.86,.23,.23),"f7ba34",Vector3.ZERO,"glow")
	gate.visible=false
	base=null
	stage_light=OmniLight3D.new()
	stage_light.position=Vector3(28,3.6,-28.4)
	stage_light.light_color=Color("49ffd7")
	stage_light.omni_range=13.
	stage_light.visible=false
	add_child(stage_light)
	lighting(16.5,0.)

func signal_post(center,index):
	var angle=index*PI/2
	reference(center,angle)
	var p=Vector3(6.23,0,10.55)
	tube(p+Vector3.UP*2.37,.122,4.74,"304053")
	solid(p+Vector3.UP*2.26,Vector3(.21,4.52,.21))
	box(p+Vector3(-1.55,4.69,0),Vector3(3.22,.123,.123),"283842")
	box(p+Vector3(-3.,4.12,0),Vector3(.58,1.46,.39),"1c2737")
	var bulbs=[]
	for n in 3:
		var point=p+Vector3(-3,4.56-n*.44,.21)
		tube(point,.39,.13,"0c1520",Vector3(PI/2,0,0))
		bulbs.append(tube(point+Vector3(0,0,.074),.312,.053,["ff4537","ffac33","50ff96"][n],Vector3(PI/2,0,0),"glow"))
	signals.append([index%2,bulbs])
	reference(Vector3.ZERO)

func sync_state(s):
	cart.visible=s.cart
	stage_light.visible=s.job==4
	for lamp in interior_lights:
		lamp.light_color=Color(["fff0d6","8dceff","ff879d"][s.lamp])
		lamp.light_energy=1.62 if s.lamp==0 else 2.35

func surface(p,w,h,kind):
	var m = MeshInstance3D.new()
	var mesh = PlaneMesh.new()
	mesh.size = Vector2(w,h)
	m.mesh = mesh
	var shader = ShaderMaterial.new()
	shader.shader = preload("res://city/paving.gdshader")
	shader.set_shader_parameter("kind",kind)
	grounds.append(shader)
	m.material_override = shader
	m.position = p
	m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(m)

func street_grid():
	solid(Vector3(0,-.51,0),Vector3(201,1,174))
	surface(Vector3(-8,-.012,0),182,180,1)
	surface(Vector3(89,-.009,0),16,178,2)
	for k in [-1,0,1]:
		var x = k*70.
		var z = k*60.
		surface(Vector3(x,-.005,0),11.8,176,0)
		surface(Vector3(-10,-.004,z),178,11.8,0)
		for n in range(-80,85,5):
			if abs(n)%60 > 8 and abs(n)%60 < 52:
				box(Vector3(x,.003,n),Vector3(.13,.008,2.6),"fff1d1")
			if abs(n)%70 > 8 and abs(n)%70 < 62:
				box(Vector3(n,.003,z),Vector3(2.6,.008,.13),"fff1d1")
		for side in [-1,1]:
			for n in [-1,1]:
				for a in [4.0,5.92]:
					var t = "d5ccb7" if a>5 else "ffedc6"
					box(Vector3(x+a*side,.013,n*30),Vector3(.12,.04,47.8),t)
					box(Vector3(n*35,.013,z+a*side),Vector3(57.8,.04,.12),t)
				for i in 11:
					box(Vector3(x+side*5.72,.04,n*30+i*4-20),Vector3(.26,.08,1.9),"ffbf55")
				for i in 13:
					box(Vector3(n*35+i*4-24,.04,z+side*5.72),Vector3(1.9,.08,.26),"ffbf55")
		for j in [-1,0,1]:
			for side in [-1,1]:
				for i in 11:
					box(Vector3(x+i*.83-4.15,.008,j*60+7.45*side),Vector3(.42,.012,2.25),"fff5df")
					box(Vector3(x+7.45*side,.009,j*60+i*.83-4.15),Vector3(2.25,.012,.42),"fff5df")
				lamp(x+6.6*side, j*60+6.6*side,side)
		for i in [-42,-19,19,42]:
			lamp(x+6.7*sign(i),i,sign(i))
	# Physical district edges end in planters, bollards and the quay rail.
	for side in [-1,1]:
		block(Vector3(-6,1,side*84),Vector3(205,2,1),"958878")
		box(Vector3(-6,2,side*84),Vector3(205,.16,1.2),"e9dabe")
		for j in range(-96,93,4):
			part("leaf",Vector3(j,2,side*84),Vector3(4.9,1.8,1.9),"5d855f")
	block(Vector3(-97,3,0),Vector3(1,6,180),"8e8074")
	solid(Vector3(96,2,0),Vector3(1,4,177))
	for j in range(-84,85,4):
		box(Vector3(95.7,.65,j),Vector3(.13,1.35,.14),"263b44")
	for y in [.36,.82,1.27]:
		box(Vector3(95.7,y,0),Vector3(.1,.09,169),"32444a")

func lamp(x,z,side):
	var p = Vector3(x,0,z)
	tube(p+Vector3.UP*2.85,.135,5.7,"34434b")
	tube(p+Vector3.UP*.45,.25,.9,"263848")
	tube(p+Vector3.UP*.82,.26,.1,"ffac40")
	box(p+Vector3(-.72*side,5.68,0),Vector3(1.64,.12,.14),"34434b")
	box(p+Vector3(-1.45*side,5.61,0),Vector3(.98,.13,.47),"293645")
	box(p+Vector3(-1.45*side,5.53,0),Vector3(.9,.05,.39),"fff8d9",Vector3.ZERO,"lit")
	solid(p+Vector3.UP*2.7,Vector3(.21,5.4,.21))
	var l = OmniLight3D.new()
	l.position=p+Vector3(-1.45*side,5,0)
	l.omni_range=12.
	l.light_color=Color("ffce91")
	l.light_energy=4.1
	l.distance_fade_enabled=true
	l.distance_fade_begin=43
	l.distance_fade_length=20
	l.visible=false
	lights.append(l)
	add_child(l)

func buildings():
	# Local +Z is the street frontage. Distinct ground floors anchor the route.
	facade(-12,22,PI/2,21,17,4,"ebc899","home")
	facade(-12,-15,PI/2,16,16,2,"f5e7ce","cafe")
	facade(60,18,PI/2,19,13,3,"d5e1d7","market")
	facade(-60,-23,-PI/2,20,13,2,"91aeb3","garage")
	for a in [
		[-12,42,90,17,18,3],[-12,-37,90,23,20,5],[-60,19,-90,19,18,5],[-60,40,-90,18,22,2],
		[-60,-43,-90,15,15,4],[12,20,-90,19,19,3],[60,41,90,20,20,4],
		[60,-39,90,22,11,3],[60,-17,90,16,12,1],[-37,50,0,12,29,7],
		[-39,-11,0,12,34,6],[38,11,180,12,22,4]]:
		facade(a[0],a[1],deg_to_rad(a[2]),a[3],a[4],a[5],pick(["edb297","d9dedc","f6dfba","97bdbe","e2c195"]))
	for z in [-71,71]:
		for x in [-85,-48,-23,23,48]:
			facade(x,z,PI if z>0 else 0.,22,12,rng.randi_range(2,5),pick(["f1a789","e1ded0","9db8bb","e8d4aa"]))
	for z in [-44,-19,19,44]:
		facade(-82,z,PI/2,22,13,5,"dcbda5")
	# Distant roofs and office towers.
	for i in 92:
		var p = Vector3(rng.randf_range(-184,93),0,pick([-1,1])*rng.randf_range(100,235))
		if i%3==0:
			p=Vector3(rng.randf_range(-253,-175),0,rng.randf_range(-120,120))
		var h = rng.randf_range(16,79)
		var w = rng.randf_range(13,26)
		box(p+Vector3.UP*h*.5,Vector3(w,h,w),pick(["6a889b","a3b0b9","c7beb4","698494","b8bfc0"]))
		box(p+Vector3.UP*h,Vector3(w*.66,5,w*.74),"8c9fac")
		for j in range(4,int(h),4):
			box(p+Vector3.UP*j,Vector3(w+.15,1.9,w+.15),"46657a",Vector3.ZERO,"glass")
	finish_batch()

func pick(options):
	return options[rng.randi()%options.size()]

func facade(x,z,angle,w,depth,floors,col,kind=""):
	reference(Vector3(x,0,z),angle)
	var h = 4.15+floors*3.36
	var front = {"cafe":"075d60","home":"263d50","garage":"c45432","market":"286f66"}.get(kind,pick(["3c6572","b6664c","2d424b","568079"]))
	block(Vector3(0,h/2,-depth*.5),Vector3(w,h,depth),col)
	box(Vector3(0,h,-depth*.5),Vector3(w+.7,.45,depth+.7),"fff0d3")
	box(Vector3(0,h+1,-depth*.55),Vector3(w*.35,2,depth*.4),"bcb7ab")
	for k in [-1,1]:
		box(Vector3(k*w*.42,h+.35,-depth*.5),Vector3(.95,.8,depth*.72),"c8c5ae")
		box(Vector3(k*(w*.5-.24),h*.5,0),Vector3(.5,h,.52),"f2e5cf")
		for i in int(depth/4.):
			for j in floors:
				box(Vector3(k*(w*.5+.018),5.74+3.36*j,-2.5-4.*i),Vector3(.08,1.96,2.32),"40617a",Vector3.ZERO,"glass")
	var count = int(w/3.55)
	var step = float(w)/count
	for j in floors:
		var y = 5.8+3.36*j
		box(Vector3(0,y-1.52,-depth*.5),Vector3(w+.24,.18,depth+.3),"ede1ca")
		for i in count:
			var u = (i+.5)*step-w*.5
			box(Vector3(u,y,.04),Vector3(2.62,2.42,.22),"fff5e1")
			box(Vector3(u,y,.17),Vector3(2.27,2.18,.09),pick(["315063","426576","537486"]),Vector3.ZERO,"lit" if rng.randf()<.26 else "glass")
			box(Vector3(u,y,.23),Vector3(.085,2.2,.05),"c8c9bf")
			if (i+j)%3!=2:
				box(Vector3(u,y-1.15,.59),Vector3(3.02,.16,1.38),"f6e3c4")
				box(Vector3(u,y-.25,1.2),Vector3(3.,.09,.085),"283d45")
				for n in 8:
					box(Vector3(u-1.42+n*.4,y-.7,1.22),Vector3(.048,.88,.05),"394952")
				if rng.randf()>.43:
					box(Vector3(u+.66,y-.83,.89),Vector3(1.15,.42,.48),"a55135")
					part("leaf",Vector3(u+.64,y-.54,.9),Vector3(1.3,.59,.56),"649948")
			else:
				box(Vector3(u,y+1.2,.4),Vector3(2.77,.085,.83),front,Vector3(.24,0,0))
	box(Vector3(0,1.8,.09),Vector3(w-.4,3.6,.23),front)
	for i in count:
		var u = (i+.5)*step-w*.5
		box(Vector3(u,1.57,.24),Vector3(step-.29,2.6,.14),"203743")
		box(Vector3(u,1.8,.33),Vector3(step-.49,1.88,.055),"3c6972",Vector3.ZERO,"glass")
		box(Vector3(u,2.52,.37),Vector3(step-.5,.053,.08),"899899")
		box(Vector3(u,1.7,.37),Vector3(.075,2.1,.11),"263a44")
		if kind in ["cafe","market"]:
			for n in 5:
				box(Vector3(u-.91+n*.43,1.1,.46),Vector3(.23,rng.randf_range(.18,.49),.16),pick(["ffb240","abd796","e0ded0","ef7951"]))
	box(Vector3(0,1.45,.45),Vector3(2.37,2.9,.16),"152e36")
	box(Vector3(0,1.5,.55),Vector3(2.11,2.62,.1),"527783",Vector3.ZERO,"glass")
	for side in [-1,1]:
		box(Vector3(side*.12,1.4,.65),Vector3(.05,.61,.08),"ffd779")
		box(Vector3(side*1.4,2.34,.52),Vector3(.25,.56,.18),"ffe6a3",Vector3.ZERO,"glow")
	box(Vector3(0,3.65,.44),Vector3(w,.94,.52),front)
	box(Vector3(0,4.15,.43),Vector3(w+.22,.11,1.1),"fff0d0")
	if kind != "":
		var word = {"home":"N° 22    /    M A R E","cafe":"S O L    •    C O F F E E","market":"T I D E    M A R K E T","garage":"S P A R K    /    A U T O"}[kind]
		sign_text(word,Vector3(0,3.65,.75),.7,"fff9d6")
		if kind == "cafe" or kind == "market":
			for side in [-1,1]:
				for i in 11:
					var u = (2.+.49*i)*side
					var c = "fff4d4" if i%2==0 else "ed6946"
					box(Vector3(u,2.92,1.07),Vector3(.5,.1,1.75),c,Vector3(.29,0,0))
					box(Vector3(u,2.55,1.88),Vector3(.5,.32,.09),c)
				for i in 2:
					var u = (3.1+i*2.95)*side
					tube(Vector3(u,.87,1.88),1.08,.09,"ba7641")
					tube(Vector3(u,.43,1.88),.13,.86,"33404a")
					solid(Vector3(u,.43,1.88),Vector3(1,.88,1))
					for s in [-1,1]:
						tube(Vector3(u+.85*s,.49,1.89),.45,.13,"f6b74f")
						tube(Vector3(u+.85*s,.25,1.89),.12,.5,"333c42")
					tube(Vector3(u,.99,1.96),.12,.19,"fff0de")
	reference(Vector3.ZERO)

func tree(x,z,palm=false):
	var p=Vector3(x,0,z)
	var h=rng.randf_range(4.7,7.3) if palm else rng.randf_range(2.2,3.55)
	solid(p+Vector3.UP*h*.5,Vector3(.45,h,.45))
	part("stem",p+Vector3.UP*h*.5,Vector3(.53,h,.53),"886444")
	tube(p+Vector3.UP*.08,1.63,.14,"a28e6c")
	tube(p+Vector3.UP*.16,1.37,.08,"756351")
	if palm:
		for n in 12:
			var a=n*2.4
			var dir=Vector3(sin(a),0,cos(a))
			var v=.7-n*.098
			var c=pick(["39785a","4e9657","84ac51","579447"])
			part("leaf",p+dir*.88+Vector3.UP*(h+v),Vector3(.78,.21,2.65),c,Vector3(-v,a,0))
			part("leaf",p+dir*2.24+Vector3.UP*(h+v*1.9-.6),Vector3(.68,.13,1.93),c,Vector3(.83-v*.58,a,0))
		for i in 8:
			tube(p+Vector3.UP*h*(.12+i*.1),.55-i*.018,.09,"70523f")
	else:
		for n in 12:
			var f=rng.randf_range(1.9,3.7)
			var a = n*2.4
			var offset = Vector3(cos(a)*1.44,rng.randf_range(-.3,1.25),sin(a)*1.37)
			part("leaf",p+Vector3.UP*h+offset,Vector3(f,f*.88,f),pick(["4a8750","70a454","87ac53","488354"]),Vector3(.3,a,.25))
		part("leaf",p+Vector3.UP*(h+1.64),Vector3(3.4,3,3.6),"99b856")

func bench(x,z,angle):
	reference(Vector3(x,0,z),angle)
	for k in [-1,1]:
		box(Vector3(.86*k,.31,0),Vector3(.12,.62,.54),"334554")
		box(Vector3(.86*k,.78,-.27),Vector3(.08,.73,.09),"334554")
	for n in 3:
		box(Vector3(0,.56,.22*n-.22),Vector3(2.19,.096,.19),"ba6e40")
		box(Vector3(0,.76+n*.16,-.31),Vector3(2.19,.12,.086),"bf774a")
	solid(Vector3(0,.5,0),Vector3(2.2,1.,.68))
	reference(Vector3.ZERO)

func park():
	for x in [19,37]:
		for z in [-18,-40]:
			block(Vector3(x,.1,z),Vector3(14,.22,16),"829f56")
			for i in 16:
				var p = Vector3(x+rng.randf_range(-6,6),.27,z+rng.randf_range(-7,7))
				part("leaf",p,Vector3(1,.61,.83),pick(["53924e","96b850","508254"]))
				ball(p+Vector3.UP*.28,Vector3(.48,.2,.46),pick(["ff9b3a","fff6d4","ef7768"]))
			tree(x,z)
			tree(x+4,z-5)
	for z in [-34,-23]:
		bench(24,z,PI/2)
		bench(32,z,-PI/2)
	tube(Vector3(28,.34,-29),4,.68,"f1c99a")
	tube(Vector3(28,.7,-29),3.66,.12,"399ea1",Vector3.ZERO,"glass")
	solid(Vector3(28,.45,-29),Vector3(3.6,.9,3.6))
	for n in 7:
		box(Vector3(28,1.3+n*.47,-29),Vector3(2.,.73,.44),"ed6b38",Vector3(.16,n*.6,.13),"metal")
	sign_text("T I D E S",Vector3(28,.38,-26.96),.35,"2c434e")
	for i in 11:
		var p = Vector3(12+i*3.4,.32,-49)
		part("leaf",p,Vector3(3.95,.78,1.68),"698e4b")
	solid(Vector3(29,.37,-49),Vector3(36,.74,1.33))

func details():
	for i in [-73,-47,-30,-13,13,30,47,73]:
		tree(80,i,true)
		bench(91,i,PI/2)
		if abs(i) < 65:
			tree(-7.35,i+1,true)
			tree(7.6,i-2,abs(i)!=30)
			tree(-62.2,i)
			tree(-77.7,i,true)
	for x in [-56,-34,-17,17,35,53]:
		for z in [-52,52,-7.7,7.7]:
			tree(x,z,abs(x)<25)
	for z in [-36,-21,28,36]:
		for x in [-6.8,63.5]:
			var p=Vector3(x,0,z)
			block(p+Vector3.UP*.47,Vector3(.84,.94,.85),"2b5154")
			box(p+Vector3.UP*1.,Vector3(.91,.13,.95),"e1c677")
			box(p+Vector3(.42,.79,0),Vector3(.04,.18,.51),"19282b")
	for i in [-1,1]:
		for j in [-1,1]:
			var p=Vector3(i*6.45,0,j*9.3)
			tube(p+Vector3.UP*1.8,.09,3.6,"424e51")
			box(p+Vector3.UP*3.3,Vector3(2,.55,.11),"0f5957")
			sign_text("SOUTH QUAY",p+Vector3(0,3.3,.07),.21,"ffffff")
			sign_text("SOUTH QUAY",p+Vector3(0,3.3,-.07),.21,"ffffff",PI)
			box(p+Vector3.UP*2.6,Vector3(.81,.81,.1),"f69b34",Vector3(0,0,.785))
	for z in [-33,31]:
		for i in [-1,1]:
			var p = Vector3(87,0,z+i*2.)
			tube(p+Vector3.UP*1.48,.13,2.96,"966341")
			part("stem",p+Vector3.UP*2.85,Vector3(4.,.68,4.),"ef6442")
			tube(p+Vector3.UP*3.22,1.,.12,"fff1c8")
			tube(p+Vector3.UP*.96,1.78,.11,"ffecd5")
			solid(p+Vector3.UP*.68,Vector3(1.6,1.36,1.6))

func harbour():
	var water = PlaneMesh.new()
	water.size=Vector2(650,950)
	water.subdivide_width=180
	water.subdivide_depth=210
	sea.mesh=water
	sea.position=Vector3(398,-1.35,0)
	sea.material_override=ShaderMaterial.new()
	sea.material_override.shader=preload("res://city/harbour.gdshader")
	add_child(sea)
	box(Vector3(89,-1.47,0),Vector3(15.8,2.89,172),"856042")
	for n in 32:
		var p=Vector3(rng.randf_range(277,450),-15,rng.randf_range(-300,273))
		part("leaf",p,Vector3(144,rng.randf_range(54,170),172),"6e9892")
	for n in 13:
		var p=Vector3(rng.randf_range(215,265),-1.19,rng.randf_range(-92,149))
		ball(p,Vector3(2.8,1.85,8.3),"f3e8ca")
		tube(p+Vector3.UP*5,.13,10,"e8dfd0")
		for j in 18:
			var w = 3.1-j*.157
			box(p+Vector3(0,1.6+j*.43,w*.5),Vector3(.125,.52,w),"fff0ce" if n%3!=1 else "ee7043")
			box(p+Vector3(0,1.6+j*.38,-w*.43-.25),Vector3(.09,.4,w*.71),"f5e8ca")
	var p=Vector3(91,0,-56)
	for i in 5:
		tube(p+Vector3.UP*(1.5+i*3),6.8-i*.55,3.03,"ffecd1" if i%2==0 else "db4e36")
	solid(p+Vector3.UP*7.5,Vector3(6.25,15,6.25))
	tube(p+Vector3.UP*15.1,6.7,.54,"263f4b")
	tube(p+Vector3.UP*16.53,3.8,2.49,"ffdf86",Vector3.ZERO,"glow")
	tube(p+Vector3.UP*17.93,4.86,.46,"253950")
	part("stem",p+Vector3.UP*18.65,Vector3(5,1.38,5),"c44734")
	tube(p+Vector3.UP*20,.165,2.3,"253950")
	for i in 12:
		var radial = Vector3(sin(i*PI/6),0,cos(i*PI/6))
		tube(p+radial*2.+Vector3.UP*16.5,.13,2.54,"263f4b")
		tube(p+radial*3.19+Vector3.UP*15.75,.09,1.15,"263f4b")
	box(p+Vector3(-3.29,1.45,0),Vector3(.42,2.98,1.89),"264054")
	for i in 4:
		box(p+Vector3(-3.3+.27*i,2.2+i*3,0),Vector3(.33,1.4,.94),"27445a")
	beacon=SpotLight3D.new()
	beacon.position=p+Vector3.UP*16.4
	beacon.spot_range=90
	beacon.spot_angle=12
	beacon.light_energy=55
	beacon.light_color=Color("ffdf91")
	beacon.rotation.x=-.28
	add_child(beacon)

func apartment():
	reference(Vector3(-150,0,0))
	solid(Vector3(0,-.16,0),Vector3(13,.32,10))
	for i in 39:
		box(Vector3(i*.333-6.33,-.052,0),Vector3(.328,.1,10),pick(["b3734e","bd8153","cc9069"]))
	for k in [-1,1]:
		block(Vector3(k*6.38,1.9,0),Vector3(.24,3.8,10),"f1dfbd" if k<0 else "bcd1c7")
		block(Vector3(0,1.9,k*4.94),Vector3(13,3.8,.25),"f7e8d1" if k>0 else "397479")
		box(Vector3(0,.11,k*4.78),Vector3(13,.22,.12),"f4ead4")
		box(Vector3(k*6.19,.11,0),Vector3(.13,.22,10),"f4ead4")
	block(Vector3(0,3.84,0),Vector3(13,.22,10),"ffefd6")
	box(Vector3(0,1.39,4.74),Vector3(1.95,2.8,.11),"405861")
	ball(Vector3(-.65,1.29,4.58),Vector3(.18,.18,.18),"f9bc55")
	sign_text("22    /    MARE",Vector3(0,1.82,4.65),.25,"ffca61",PI)
	block(Vector3(-4.2,.29,-3.03),Vector3(3.24,.58,3.28),"473333")
	box(Vector3(-4.2,.64,-3),Vector3(3.2,.43,3.23),"fff7dc")
	box(Vector3(-4.2,1.08,-4.64),Vector3(3.33,1.29,.16),"875032")
	for k in [-1,1]:
		ball(Vector3(-4.18+k*.72,.92,-3.97),Vector3(1.49,.35,.88),"fff6df")
	box(Vector3(-4.2,.86,-2.49),Vector3(3.29,.21,2.19),"eca858")
	box(Vector3(-4.2,.99,-1.99),Vector3(3.31,.05,.18),"fff5cf")
	box(Vector3(0,.014,.4),Vector3(5.8,.02,4.9),"e4b280")
	for n in 19:
		box(Vector3(0,.03,-1.88+n*.25),Vector3(5.6,.012,.062),"fff1cc")
	block(Vector3(4,.59,-4.09),Vector3(3.45,1.18,1.2),"8c5538")
	box(Vector3(4,1.22,-4.09),Vector3(3.61,.13,1.3),"edb77c")
	box(Vector3(4,1.87,-4.27),Vector3(1.63,1.04,.14),"172e3c")
	box(Vector3(4,1.89,-4.17),Vector3(1.54,.89,.04),"3fb6b0",Vector3.ZERO,"glow")
	sign_text("FC   /   STUDIO",Vector3(4,1.9,-4.13),.18,"16243d")
	box(Vector3(4,1.33,-3.65),Vector3(1.02,.07,.33),"37404b")
	block(Vector3(5.42,.51,.79),Vector3(1.53,1.02,3.88),"225767")
	box(Vector3(6.04,1.16,.79),Vector3(.33,1.05,3.92),"17445a")
	block(Vector3(3.28,.32,.72),Vector3(1.38,.64,2.6),"99654b")
	for k in [-1,1]:
		tube(Vector3(3.4,.77,.8+.58*k),.23,.26,"f3deba")
		box(Vector3(k*.8,2.04,-4.79),Vector3(1.5,1.94,.06),"fff5d8")
		box(Vector3(k*.8,2.04,-4.72),Vector3(1.34,1.8,.06),"ee8649" if k>0 else "195369")
		tube(Vector3(k*.8,2.24,-4.66),.87,.05,"ffe18a",Vector3(PI/2,0,0))
	for x in [-5.4,5.4]:
		plant(Vector3(x,0,3.82))
	for x in [-4,0,4]:
		tube(Vector3(x,3.45,0),.049,.63,"2e3940")
		part("stem",Vector3(x,3.1,0),Vector3(1.24,.57,1.24),"ffbb55")
		ball(Vector3(x,2.88,0),Vector3(.46,.29,.46),"ffe0b3",Vector3.ZERO,"glow")
		var l=OmniLight3D.new()
		l.position=Vector3(-150+x,2.66,.22)
		interior_lights.append(l)
		l.light_energy=1.62
		l.light_color=Color("fff0d6")
		l.omni_range=8.8
		add_child(l)

	reference(Vector3.ZERO)

func plant(p):
	tube(p+Vector3.UP*.41,.95,.82,"d37c52")
	for i in 11:
		part("leaf",p+Vector3(sin(i*2.4)*.32,1.37,cos(i*2.4)*.32),Vector3(.41,1.54,.38),pick(["579658","275951"]),Vector3(.4,i*2.4,0))

func atmosphere():
	var world=WorldEnvironment.new()
	env.background_mode=Environment.BG_SKY
	env.sky=Sky.new()
	sky.shader=preload("res://city/sky.gdshader")
	env.sky.sky_material=sky
	env.sky.radiance_size=Sky.RADIANCE_SIZE_128
	env.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color=Color("d1e5ff")
	env.tonemap_mode=Environment.TONE_MAPPER_FILMIC
	env.tonemap_white=4.
	env.tonemap_exposure=1.08
	env.fog_enabled=true
	env.fog_sky_affect=.0
	env.fog_light_energy=.62
	env.adjustment_enabled=true
	env.adjustment_contrast=1.09
	env.adjustment_saturation=1.16
	env.fog_sun_scatter=.2
	env.glow_enabled=true
	env.glow_intensity=.33
	env.ssao_enabled=true
	env.ssao_radius=1.35
	env.ssao_intensity=1.6
	world.environment=env
	add_child(world)
	sun.shadow_enabled=true
	sun.directional_shadow_max_distance=120
	sun.shadow_bias=.047
	sun.shadow_normal_bias=1.4
	add_child(sun)

func lighting(hour,dt):
	weather_time+=dt
	var signal_time=fposmod(weather_time,20.)
	var phase=0 if signal_time<8.8 else 1 if signal_time<10. else 2 if signal_time<18.8 else 3
	if phase!=cross_phase:
		cross_phase=phase
		for post in signals:
			var active=0
			if post[0]==int(cross_phase/2): active=2 if cross_phase%2==0 else 1
			for i in 3:post[1][i].visible=i==active
	var a=(hour-6.)*PI/12.
	var alt=sin(a)
	day = smoothstep(-.17,.22,alt)
	var warm=1.-smoothstep(.07,.68,abs(alt))
	is_night=alt<.12
	sun.rotation=Vector3(-maxf(.15,abs(alt)*1.18),a+1.15,0)
	sun.light_energy=lerpf(.15,1.77,day)*(.93+.22*maxf(0,alt))
	sun.light_color=Color("89aaff").lerp(Color("fff4da").lerp(Color("ffab69"),warm),day)
	env.ambient_light_energy=lerpf(.4,.82,day)
	env.ambient_light_color=Color("7799db").lerp(Color("d6e8ff"),day)
	var mist=Color("19304d").lerp(Color("ccdeea").lerp(Color("ffd0a0"),warm),day)
	env.fog_light_color=mist
	env.fog_density=.00155+(.002 if is_night else 0.)
	sky.set_shader_parameter("top",Color("0b1841").lerp(Color("327fc2"),day))
	sky.set_shader_parameter("rim",mist)
	sky.set_shader_parameter("daylight",day)
	for m in lit:
		m.emission_energy_multiplier=1.45 if is_night else 0.
	for l in lights:
		l.visible=is_night and lamps_enabled
	stage_light.light_energy=9.+4.*sin(weather_time*4.91)
	beacon.visible=is_night and not economy
	beacon.rotation.y=weather_time*.93
	if economy and fmod(weather_time,.1)>dt:return
	for i in seagulls.size():
		var b=seagulls[i]
		b.position=Vector3(85+sin(weather_time*.23+i)*26.,13.+i%4+sin(weather_time*.6+i),cos(weather_time*.23+i)*41.)
		b.rotation=Vector3(0,weather_time*.23+i-1.57,.28)
	reference(Vector3.ZERO)


