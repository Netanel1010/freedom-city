extends RefCounted
const D=preload("res://festival/catalog.gd")
const Grounds=preload("res://festival/grounds.gd")
const HOOP_SPOTS=[Vector3(87,1.74,63.8),Vector3(83.4,1.74,62),Vector3(90.4,1.74,62.8),Vector3(84.3,1.74,64.6),Vector3(87,1.74,66.1)]
const COURSES=[
	[Vector3(106,0,-22),Vector3(111,0,-57),Vector3(151,0,-71),Vector3(185,0,-44),Vector3(161,0,-8),Vector3(182,0,37),Vector3(136,0,58),Vector3(106,0,30)],
	[Vector3(106,0,-30),Vector3(139,0,-43),Vector3(164,0,-74),Vector3(199,0,-28),Vector3(145,0,7),Vector3(122,0,55),Vector3(183,0,74),Vector3(197,0,8)],
	[Vector3(114,0,-27),Vector3(161,0,-4),Vector3(198,0,-44),Vector3(164,0,-76),Vector3(116,0,-67),Vector3(118,0,1),Vector3(159,0,56),Vector3(195,0,22)]]
const DRINKS=[[0,2],[1,3],[1,2,0],[2,0,3],[0,1,2,3],[3,1,0,2],[2,2,1],[3,0,2]]
const STEPS=[-4,1,4,-1]
var g
var props=Grounds.new()
var rng=RandomNumberGenerator.new()
var id=""
var time=0.
var phase=0
var stage=0
var hit=0
var meter=0.
var aim=0.
var center=0.
var delay=0.
var angle=0.
var speed=0.
var power=0.
var course=[]
var launch=Vector3.ZERO
var flight=0.
var shot_origin=Vector3.ZERO
var spot=Vector3.ZERO
var inputs=[]
var recipe=[]
var tiles=[]
var solved=[]
var lit=0
var cursor=0
var turns=0
var progress=0.
var streak=0
var was_right=false
var last_shot=""
var boost=0.
var s:Dictionary:
	get: return g.s

func t(a,b):
	return g.t(a,b)

func prepare(which):
	id=which
	stage=0
	phase=0
	hit=0
	time=0.
	delay=0.
	meter=0.
	progress=0.
	streak=0
	last_shot=""
	g.player.visible=false
	g.car.visible=false
	g.folks.visible=false
	g.camera.fov=57.
	g.camera.snap=true
	props.reset_round()
	g.city.gate.visible=false
	g.show_menu("event")
	match id:
		"boat":
			course=COURSES[s.task_count%COURSES.size()]
			s.task_count+=1
			props.boat.position=Grounds.START
			angle=0.
			speed=0.
			boost=1.
			var previous=Grounds.START
			for i in course.size():
				var delta=course[i]-previous
				var arch=props.hoops[i][0]
				arch.position=course[i]
				arch.rotation.y=atan2(delta.x,delta.z)
				arch.visible=true
				previous=course[i]
			boat_camera()
		"fish":
			g.camera.position=Vector3(94.4,3.7,-10.25)
			g.camera.look_at(Vector3(105,-.76,-15))
			center=rng.randf_range(.28,.77)
		"hoop": new_shot()
		"brew": order()
		"power": grid()

func update(dt):
	time+=dt
	if id in ["boat","fish","hoop"]:
		props.tick(dt,g.city.is_night)
	if id=="boat":
		pilot(Input.get_axis("back","forward"),Input.get_axis("right","left"),Input.is_action_pressed("sprint"),dt)
	elif id=="hoop":
		if phase==2: throw_ball(dt)
		else:
			meter=.5+.5*sin(time*(2.32+.12*stage))
	elif id=="fish":
		if phase==0: meter=.5+.5*sin(time*2.77)
		else:
			drift(dt,Input.is_action_pressed("jump") or Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT))
	elif id=="brew":
		if delay>0.:
			delay-=dt
			if delay<=0.: order()
		else:
			meter-=dt
			if meter<=0.: served(false)

func press(ev):
	if ev is InputEventKey and (ev.echo or not ev.pressed): return
	if ev is InputEventMouseButton and not ev.pressed: return
	var key=ev.physical_keycode if ev is InputEventKey else 0
	var click=ev is InputEventMouseButton and ev.button_index==MOUSE_BUTTON_LEFT
	var confirm=click or (ev is InputEventKey and (ev.is_action("jump") or ev.keycode==KEY_ENTER))
	match id:
		"hoop":
			if confirm and phase<2: shoot()
		"fish":
			if confirm and phase==0:
				if absf(meter-center)>.145:
					g.audio.play("door",.7)
					center=.91-center*.82
					return
				g.audio.play("select",1.37)
				phase=1
				time=0.
				meter=.47
				progress=.12
		"brew":
			if delay>0: return
			if key in [KEY_1,KEY_2,KEY_3,KEY_4]: ingredient(key-KEY_1)
			elif click:
				var p=g.hud.get_local_mouse_position()-g.hud.size*.5
				if absf(p.x)<348 and p.y>=57 and p.y<=191: ingredient(int((p.x+348)/174))
		"power":
			if click:
				var p=g.hud.get_local_mouse_position()-g.hud.size*.5+Vector2(240,205)
				if not Rect2(0,0,480,480).has_point(p): return
				cursor=int(p.x/120)+4*int(p.y/120)
			elif ev is InputEventKey:
				if key==KEY_UP or ev.is_action("forward"): cursor=posmod(cursor-4,16)
				if key==KEY_DOWN or ev.is_action("back"): cursor=(cursor+4)%16
				if key==KEY_LEFT or ev.is_action("left"): cursor=posmod(cursor-1,16)
				if key==KEY_RIGHT or ev.is_action("right"): cursor=(cursor+1)%16
			if confirm: rotate_cell(cursor)

func pilot(throttle,turn,fast,dt):
	var boosting=fast and boost>.02 and throttle>0
	boost=clampf(boost+dt*(-.38 if boosting else .09),0.,1.)
	speed=move_toward(speed,throttle*(22. if boosting else 14.7) if throttle>=0 else throttle*6.,dt*(13. if throttle else 7.))
	angle+=turn*dt*(2.22-.034*absf(speed))
	var boat=props.boat
	boat.rotation=Vector3(.021*sin(time*6.)+.005*speed,angle,-turn*speed*.012)
	var dir=Vector3.FORWARD.rotated(Vector3.UP,angle)
	boat.position+=dir*speed*dt
	boat.position.x=clampf(boat.position.x,102.8,208.)
	boat.position.z=clampf(boat.position.z,-92.,95.)
	for i in props.wake.size():
		var m=props.wake[i]
		var f=fposmod(i*.19+time*1.86,1.)
		m.visible=speed>2.
		m.position=Vector3((1 if i%2 else -1)*(.86+f*1.65),.11+.12*sin(f*PI),1.8+f*.46*speed)
		m.scale=Vector3(.21+.39*f,.15,.72)*(1.1-f)
	for i in course.size():
		if i>=stage:
			props.hoops[i][1].material_override=props.paint("ffae22" if i==stage else "1fa691","glow",false)
	boat_camera()
	if time>=(130. if s.rules[3] else 80.):
		g.fest.result(false,0,0,t("Time ran out","הזמן נגמר"))
		return
	if boat.position.slide(Vector3.UP).distance_to(course[stage])<4.48:
		props.hoops[stage][0].visible=false
		stage+=1
		g.audio.play("coin",.8+.06*stage)
		if stage==course.size(): g.fest.result(true,roundi(time*100),85+maxi(0,int(50.-time)),t("All eight rings","כל שמונה הטבעות"))

func boat_camera():
	var dir=Vector3.FORWARD.rotated(Vector3.UP,angle)
	g.camera.fov=62.+absf(speed)*.53
	g.camera.position=props.boat.position-dir*8.9+Vector3.UP*4.5
	g.camera.look_at(props.boat.position+dir*6.+Vector3.UP*1.17)

func new_shot():
	phase=0
	time=0.
	var p=HOOP_SPOTS[stage]+Vector3.UP*.21
	shot_origin=p
	var forward=(Grounds.RIM-p).slide(Vector3.UP).normalized()
	g.camera.position=p-forward*2.85+Vector3.UP*.38
	g.camera.fov=48.
	g.camera.look_at(Grounds.RIM-Vector3.UP*.54)
	props.sphere.position=p
	center=[.54,.32,.7,.38,.63][stage]
	meter=0.

func shoot():
	g.audio.play("select",.79 if phase==0 else 1.15)
	if phase==0:
		aim=meter-center
		phase=1
		center=[.53,.67,.29,.74,.39][stage]
		time=0.
		meter=0.
		return
	power=meter-center
	var forward=(Grounds.RIM-shot_origin).slide(Vector3.UP).normalized()
	spot=Grounds.RIM+forward*power*2.35+forward.cross(Vector3.UP)*aim*2.35
	flight=.96+shot_origin.distance_to(Grounds.RIM)*.031
	launch=(spot-shot_origin)/flight+Vector3.UP*4.905*flight
	time=0.
	phase=2
	was_right=false

func throw_ball(dt):
	var p=shot_origin+launch*time-Vector3.UP*4.905*time*time
	if time>=flight and not was_right:
		was_right=true
		var ok=spot.distance_to(Grounds.RIM)<(.47 if s.rules[3] else .318)
		if ok:
			hit+=1
			last_shot=t("Basket!","סל!")
			g.audio.play("coin")
		else:
			last_shot=t("Miss","החטאה")
			g.audio.play("door",1.42)
	if time>flight:
		var tail=time-flight
		if spot.distance_to(Grounds.RIM)<(.47 if s.rules[3] else .318):
			p=Grounds.RIM-Vector3.UP*(4.6*tail+4.905*tail*tail)
		else:
			p=spot+Vector3(1.4*signf(aim),1.24,2.1)*tail-Vector3.UP*4.905*tail*tail
	props.sphere.position=p
	props.sphere.rotate_x(-dt*5.)
	if time<flight+.65: return
	stage+=1
	if stage==5:
		g.fest.result(hit>=2,hit,hit*13+(25 if hit==5 else 0),t("%d baskets from five shots","%d קליעות מתוך חמש זריקות")%hit)
	else:
		new_shot()

func drift(dt,pull):
	meter=clampf(meter+dt*(.61 if pull else -.51),0.,1.)
	center=.5+.24*sin(time*1.67)+.08*sin(time*2.82)
	var inside=absf(meter-center)<(.225 if s.reel else .167)
	progress=clampf(progress+dt*(.24 if inside else -.077),0.,1.)
	props.floater.position.y+=-.12 if pull else 0.
	if progress>=1.:
		var species=rng.randi_range(0,3)
		if g.city.is_night and rng.randf()>.42: species=5
		if g.weather.wet>.3 and rng.randf()>.4: species=4
		var weight=rng.randi_range(35,160)+species*89
		var value=D.VALUES[species]+int(weight/60.)
		s.fishbook|=1<<species
		s.caught+=1
		s.fish_value+=value
		var name=D.FISH[species][int(g.input.cfg.he)]
		g.fest.result(true,weight,6,name+"    %.2f kg   •   "%(weight*.01)+t("$%d at market","$%d במכירה בשוק")%value)
	elif time>16.:
		g.fest.result(false,0,0,t("The fish slipped away","הדג ברח"))

func order():
	if stage>=5:
		g.fest.result(hit>=3,hit,hit*12+streak*3,t("%d orders served","הוגשו %d הזמנות")%hit)
		return
	recipe=DRINKS[rng.randi_range(0,1) if stage==0 else rng.randi_range(2,7)]
	inputs=[]
	meter=(9. if s.rules[3] else 6.)-.43*stage
	delay=0.

func served(correct):
	if delay>0.: return
	was_right=correct
	stage+=1
	delay=.76
	if correct:
		hit+=1
		streak+=1
		g.audio.play("coin",1.+streak*.06)
	else:
		streak=0
		g.audio.play("door",.79)

func ingredient(n):
	if delay>0 or inputs.size()>=recipe.size(): return
	inputs.append(n)
	g.audio.play("select",.68+n*.21)
	if recipe[inputs.size()-1]!=n: served(false)
	elif inputs.size()==recipe.size(): served(true)

# Build a random spanning tree on a 4x4 switchboard, then turn its connectors.
func grid():
	solved.clear()
	solved.resize(16)
	solved.fill(0)
	var visited=[5]
	var stack=[5]
	while not stack.is_empty():
		var i=stack.back()
		var choices=[]
		for d in 4:
			var j=neighbor(i,d)
			if j>=0 and j not in visited: choices.append(d)
		if choices.is_empty():
			stack.pop_back()
			continue
		var dir=choices[rng.randi()%choices.size()]
		var next=neighbor(i,dir)
		solved[i]|=1<<dir
		solved[next]|=1<<((dir+2)%4)
		stack.append(next)
		visited.append(next)
	tiles=solved.duplicate()
	for i in 16:
		for n in rng.randi_range(0,3): tiles[i]=turned(tiles[i])
	cursor=5
	turns=0
	powered()
	if lit==65535:
		var leaf=0
		while D.bits(tiles[leaf])!=1: leaf+=1
		tiles[leaf]=turned(tiles[leaf])
		powered()

func neighbor(i,d):
	if (i%4==0 and d==3) or (i%4==3 and d==1): return -1
	var j=i+STEPS[d]
	return j if j>=0 and j<16 else -1

func turned(mask):
	return ((mask<<1)&15)|(mask>>3)

func powered():
	lit=1<<5
	var stack=[5]
	while not stack.is_empty():
		var i=stack.pop_back()
		for d in 4:
			if not (tiles[i] & (1<<d)): continue
			var j=neighbor(i,d)
			if j<0 or lit & (1<<j): continue
			if tiles[j] & (1<<((d+2)%4)):
				lit|=1<<j
				stack.append(j)

func rotate_cell(i):
	tiles[i]=turned(tiles[i])
	turns+=1
	powered()
	g.audio.play("select",.7+D.bits(lit)*.043)
	if lit==65535:
		g.fest.result(true,turns,55+maxi(0,48-turns),t("All 16 lamps connected","כל 16 הנורות מחוברות"))
