extends "res://city/geometry.gd"

const D=preload("res://festival/catalog.gd")
var display=preload("res://actors/car_model.gd").new()
var previous
var old_fov
var hue=-1
var wing=false
var gold=false
var shadow_disc

func build():
	visible=false
	position=Vector3(-150,0,42)
	add_child(display)
	display.build()
	display.rotation.y=-2.27
	box(Vector3(0,-.36,0),Vector3(42,.16,28),"142436")
	box(Vector3(0,4,-6),Vector3(42,11,.2),"102538")
	box(Vector3(0,7,0),Vector3(42,.25,28),"192d3c")
	for i in range(-16,17):
		box(Vector3(i*1.26,2,-5.78),Vector3(.13,9,.11),"215361",Vector3(0,0,-.38))
		box(Vector3(i*1.26,-.27,1),Vector3(.016,.01,22),"3e616b")
	for i in 12: box(Vector3(0,-.27,-5+i*1.26),Vector3(40,.01,.016),"3e616b")
	for i in [-1,1]:
		box(Vector3(0,2.87+i*1.18,-5.64),Vector3(40,.036,.12),"4ddacf",Vector3.ZERO,"glow")
		for j in 4:
			box(Vector3(i*(3.35+j*.31),2.87,-5.62),Vector3(.18,1.26,.12),"f7a326",Vector3(0,0,-.38),"glow")
	box(Vector3(0,2.87,-5.55),Vector3(5.98,2.12,.12),"071827")
	sign_text("S P A R K    /    A U T O",Vector3(0,2.86,-5.4),.48,"fff3d2")
	tube(Vector3(0,-.16,0),6.36,.25,"fc9638",Vector3.ZERO,"glow")
	tube(Vector3(0,-.07,0),6.31,.094,"324654")
	tube(Vector3(0,-.018,0),5.97,.032,"536479")
	shadow_disc=ball(Vector3(0,.004,0),Vector3(2.34,.019,4.6),"152235")
	for p in [Vector3(-3,3,3),Vector3(3,3,2),Vector3(0,4,-3)]:
		var light=OmniLight3D.new()
		light.position=p
		light.omni_range=10.
		light.light_energy=6.2
		light.light_color=Color("fff4da" if p.z>0 else "7de9ff")
		add_child(light)

func switch(g,active):
	if visible==active: return
	visible=active
	if active:
		previous=g.camera.transform
		old_fov=g.camera.fov
		g.camera.fov=41.
		display.rotation.y=-2.28
		hue=-1
		update_view(g,0.)
	else:
		g.camera.transform=previous
		g.camera.fov=old_fov

func update_view(g,dt):
	var k=g.s.paint_id
	var preview=g.s.wing
	if g.hud.selected<g.hud.buttons.size():
		var key=g.hud.buttons[g.hud.selected][0]
		if key.begins_with("coat_"): k=int(key.right(1))
		if key=="wing": preview=true
	if k!=hue or preview!=wing or gold!=g.s.festival_claimed:
		hue=k
		wing=preview
		gold=g.s.festival_claimed
		display.customize(D.PAINT[hue],wing,gold)
	display.rotation.y+=dt*.34
	shadow_disc.rotation.y=display.rotation.y
	var shift=(1. if g.input.cfg.he else -1.)*2.62
	g.camera.position=position+Vector3(shift,3.38,8.35)
	g.camera.look_at(position+Vector3(shift,.94,0))
