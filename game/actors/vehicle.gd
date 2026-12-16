extends CharacterBody3D
var model=preload("res://actors/car_model.gd").new()
var speed=0.
var lateral=0.
var steer=0.
var lights=false
var driving=false
var distance=0.
var braking=false
signal bump

func _ready():
	collision_layer=2
	collision_mask=5
	motion_mode=MOTION_MODE_FLOATING
	var s=CollisionShape3D.new()
	s.shape=BoxShape3D.new()
	s.shape.size=Vector3(2.,1.48,4.36)
	s.position.y=.817
	add_child(s)
	add_child(model)
	model.build()

func stop():
	speed=0.
	lateral=0.
	steer=0.
	velocity=Vector3.ZERO
	braking=false

func tick(dt,stats,night):
	if not driving:
		return
	var forward=Input.get_axis("back","forward")
	var turn=Input.get_axis("right","left")
	var slide=Input.is_action_pressed("jump")
	steer=move_toward(steer,turn,dt*(5.6 if turn else 8.6))
	braking=forward*speed<-.15 or slide
	var vmax=(24.+4.*stats.engine_level) if stats.condition>30. else 12.
	if stats.fuel<=0: vmax=3.
	if braking:
		speed=move_toward(speed,0.,dt*(14. if slide else (24. if stats.grip else 17.8)))
	elif forward:
		speed=move_toward(speed,vmax*forward*(.34 if forward<0 else 1.),dt*(8.8+stats.engine_level*2.15-.19*absf(speed)))
	else:
		speed=move_toward(speed,0.,dt*(1.6+absf(speed)*.11))
	var old=rotation.y
	var rate=clampf(speed*.185,-1.52,1.52)*steer*(1.28 if slide else 1.)
	rotation.y+=rate*dt
	if test_move(global_transform,Vector3.ZERO):
		rotation.y=old
	lateral=lerpf(lateral,steer*absf(speed)*(.34 if slide else (.019 if stats.grip else .049)),1.-exp(-dt*(3.1 if slide else 8.)))
	velocity=-basis.z*speed+basis.x*lateral
	var last=position
	if move_and_slide():
		var impact=0.
		for n in get_slide_collision_count():
			impact=maxf(impact,absf(get_slide_collision(n).get_normal().dot(basis.z)*speed))
		if impact>3.:
			if not stats.rules[7]: stats.condition=maxf(0.,stats.condition-impact*.62)
			bump.emit()
		if impact>.1:
			speed=signf(speed)*maxf(0.,absf(speed)-impact*1.17)
		lateral*=.4
	position.y=0
	distance=position.distance_to(last)
	stats.fuel=maxf(0.,stats.fuel-distance*(.004 if stats.treads else .013))
	model.motion(dt,speed,steer,braking,lights or night)

func exit_point(actor):
	if absf(speed)>1.8: return null
	var space=get_world_3d().direct_space_state
	var probe=PhysicsShapeQueryParameters3D.new()
	probe.shape=actor.shape.shape
	probe.collision_mask=7
	probe.margin=.025
	for offset in [Vector3(-1.68,0,.12),Vector3(1.68,0,.12),Vector3(-1.76,0,1.31),Vector3(1.76,0,1.31),Vector3(0,0,3.04),Vector3(0,0,-3.04)]:
		var spot=to_global(offset)+Vector3.UP*.058
		probe.transform=Transform3D(Basis.IDENTITY,spot+actor.shape.position)
		var ray=PhysicsRayQueryParameters3D.create(position+Vector3.UP,spot+Vector3.UP,5)
		if space.intersect_shape(probe,1).is_empty() and space.intersect_ray(ray).is_empty():
			return spot
	return null
