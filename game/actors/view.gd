extends Camera3D
var yaw=0.
var tilt=-.17
var zoom=4.35
var motion=true
var manual=0.
var first=false
var actual=0.
var focus=Vector3.ZERO
var snap=true
var view_mode=0
var sphere=SphereShape3D.new()
var cast=PhysicsShapeQueryParameters3D.new()

func _ready():
	near=.055
	far=510.
	sphere.radius=.18

func look(delta,scale):
	yaw=wrapf(yaw-delta.x*.0026*scale,-PI,PI)
	tilt=clampf(tilt-delta.y*.0022*scale,-1.04,.66)
	manual=1.3

func reset(heading=0.):
	yaw=heading
	tilt=-.17
	manual=0.
	snap=true

func swap(driving):
	if driving:
		view_mode=(view_mode+1)%3
	else:
		first=not first
	snap=true

func follow(dt,player,car,inside):
	var driving=car.driving
	manual-=dt
	var facing=car.rotation.y
	var velocity=absf(car.speed) if motion else 0.
	if driving and manual<=0:
		yaw=lerp_angle(yaw,facing,1.-exp(-dt*(7.4 if velocity>1. else 2.7)))
		tilt=lerpf(tilt,-.215,1.-exp(-dt*3.7))
	var distance=zoom if not inside else 3.1
	var target=player.position+Vector3.UP*(1.49-player.person.lower*.31)
	if driving:
		target=car.position+Vector3.UP*1.46
		distance=6.62+.041*velocity if view_mode==0 else 9.2
		if view_mode==2:
			target=car.to_global(Vector3(0,1.27,-1.56))
			distance=0.
	elif first:
		target.y+=.16
		distance=0.
	player.person.visible=not first
	if snap:
		focus=target
	else:
		focus.x=target.x
		focus.z=target.z
		focus.y=lerpf(focus.y,target.y,1.-exp(-dt*18.))
	rotation=Vector3(tilt,yaw,0)
	if distance>0.:
		cast.shape=sphere
		cast.transform=Transform3D(Basis.IDENTITY,focus)
		cast.motion=basis.z*distance
		cast.collision_mask=5 if driving else 7
		var result=get_world_3d().direct_space_state.cast_motion(cast)
		if result.size()>0: distance=maxf(0.,distance*result[0]-.06)
	actual=distance if snap or actual>distance else lerpf(actual,distance,1.-exp(-dt*12.))
	position=focus+basis.z*actual
	if not driving and actual<.46: player.person.visible=false
	fov=lerpf(fov,72.+velocity*.39 if driving else 68.,1.-exp(-dt*4.))
	if snap: reset_physics_interpolation()
	snap=false

func cinematic(t):
	fov=54.
	position=Vector3(69.+sin(t*.069)*2.4,9.9+sin(t*.12)*.9,-22.+sin(t*.086)*3.)
	look_at(Vector3(82,6.7,-56))

