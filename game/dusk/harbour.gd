extends "res://city/geometry.gd"
var lanterns=[]
var elapsed=0.
var serial=0
var g
var ship
var original
var original_sea
var dark=false
var paused=false
var sunrise=0.
var sea_mat=ShaderMaterial.new()

func build(game):
	g=game
	ship=g.fest.props.boat
	sea_mat.shader=preload("res://dusk/tide.gdshader")
	for i in 36:
		var lamp=joint(Vector3.ZERO)
		base=lamp
		tube(Vector3(0,.065,0),.66,.12,"6f372a")
		tube(Vector3(0,.14,0),.55,.06,"e89840")
		var shade=tube(Vector3(0,.45,0),.42,.62,["ff9c35","ff7135","ffc75e"][i%3],Vector3.ZERO,"glow")
		var mat=shade.material_override.duplicate()
		mat.emission_energy_multiplier=4.
		shade.material_override=mat
		for side in [-1,1]: tube(Vector3(0,.45+.3*side,0),.49,.042,"963420")
		for j in 6:
			var a=j*PI/3.
			tube(Vector3(sin(a)*.216,.45,cos(a)*.216),.022,.61,"be6118")
		for j in 6:
			ball(Vector3(0,-.04,-.2-j*.21),Vector3(.31/(1.+j*.17),.04,.12),"ffab42",Vector3.ZERO,"glow")
		lanterns.append(lamp)
	base=null
	visible=false

func enter():
	visible=true
	original=ship.transform
	var sea=g.city.sea
	original_sea=sea.material_override
	sea.material_override=sea_mat
	g.city.gate.visible=false
	g.fest.props.target.visible=false
	g.fest.props.card.visible=false
	g.weather.rain.emitting=false
	g.city.env.fog_sky_affect=0.
	for i in lanterns.size():
		var p=Vector3(111.+fposmod(i*13.33,40.),-1.28,6.-fposmod(i*22.3,82.))
		lanterns[i].scale=Vector3.ONE
		lanterns[i].position=p
		lanterns[i].visible=i<29
	tick(0.)

func leave():
	if not visible: return
	visible=false
	g.city.sea.material_override=original_sea
	ship.transform=original

func release():
	var lamp=lanterns[serial%lanterns.size()]
	var other=1. if serial%2==0 else -1.
	lamp.visible=true
	lamp.position=ship.position+Vector3(3.3*other,.075,-2.3)
	lamp.scale=Vector3.ONE*.12
	serial+=1

func tick(dt):
	if not paused: elapsed+=dt
	sunrise=move_toward(sunrise,float(dark),dt*.36)
	var z=-7.-24.*sin(.047*elapsed)
	var x=135.+11.*sin(.066*elapsed)
	ship.position=Vector3(x,-1.34+.05*sin(elapsed*1.42),z)
	ship.rotation=Vector3(.008*sin(elapsed),-.18+.16*sin(elapsed*.073),.024*sin(elapsed*1.24))
	g.camera.position=Vector3(x+4.3,2.45,z+11.55)
	g.camera.fov=52.
	g.camera.look_at(Vector3(x-11.5,2.14,z-23.))
	var city=g.city
	city.lighting(17.64+sunrise*2.7,dt*.27)
	city.env.fog_density=.0024
	city.env.fog_light_color=Color("f29678").lerp(Color("554890"),sunrise)
	city.sky.set_shader_parameter("top",Color("403e88").lerp(Color("081444"),sunrise))
	city.sky.set_shader_parameter("rim",Color("ffb674").lerp(Color("a56192"),sunrise))
	city.sky.set_shader_parameter("dusk",1.)
	city.sky.set_shader_parameter("night",sunrise)
	sea_mat.set_shader_parameter("night",sunrise)
	for i in lanterns.size():
		var lamp=lanterns[i]
		lamp.scale=lamp.scale.move_toward(Vector3.ONE,dt*2.7)
		lamp.position.y=-1.28+.04*sin(1.7*elapsed+lamp.position.z*.62)
		lamp.rotation=Vector3(.08*sin(elapsed+i),0.,.08*cos(.8*elapsed+i))
		lamp.position.z-=dt*(.48+.1*(i%4))
		var gap=lamp.position-ship.position
		if absf(gap.z)<3.9 and absf(gap.x)<2.1: lamp.position.x+=dt*(1.7 if gap.x>=0. else -1.7)
		lamp.position.x+=dt*.18*sin(.4*elapsed+i)
		if lamp.position.z< -76.: lamp.position.z=32.
