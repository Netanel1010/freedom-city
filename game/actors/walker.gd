extends CharacterBody3D

var person=preload("res://actors/person.gd").new()
var shape=CollisionShape3D.new()
var crouched=false
var step_time=0.
var grace=0.
var jump_wait=0.
signal footstep

func _ready():
	collision_layer=8
	collision_mask=7|16 # Invisible island limits block walking but allow the camera through.
	shape.shape=CapsuleShape3D.new()
	shape.shape.radius=.335
	shape.shape.height=1.85
	shape.position.y=.935
	add_child(shape)
	add_child(person)
	person.build("e85526","263344","c6835a","342439",true)
	floor_snap_length=.32

func enable(on):
	visible=on
	shape.disabled=not on
	velocity=Vector3.ZERO
	jump_wait=0.

func tick(dt,yaw,stats):
	var axis=Input.get_vector("left","right","forward","back")
	var direction=Vector3(axis.x,0,axis.y).rotated(Vector3.UP,yaw)
	crouched=Input.is_action_pressed("crouch")
	var fast=Input.is_action_pressed("sprint") and stats.energy>4 and stats.food>3
	var speed=(8.65 if stats.gym else 7.75) if fast else 4.82
	if Input.is_action_pressed("walk"): speed=2.18
	if crouched: speed=1.92
	var v=Vector2(velocity.x,velocity.z).move_toward(Vector2(direction.x,direction.z)*speed,dt*((37. if direction.is_zero_approx() else 32.) if is_on_floor() else 13.))
	velocity=Vector3(v.x,velocity.y-21.*dt,v.y)
	if is_on_floor(): grace=.135
	else: grace-=dt
	if Input.is_action_just_pressed("jump"): jump_wait=.14
	if jump_wait>0 and grace>0 and not crouched:
		velocity.y=6.45
		grace=0
		jump_wait=0
	jump_wait-=dt
	move_and_slide()
	var actual=get_real_velocity().slide(Vector3.UP).length()
	if direction.length_squared()>.01:
		person.rotation.y=lerp_angle(person.rotation.y,atan2(-direction.x,-direction.z),1.-exp(-16.*dt))
	person.animate(dt,actual,crouched,not is_on_floor())
	if actual>1 and is_on_floor():
		step_time-=dt
		if step_time<=0:
			footstep.emit()
			step_time=clampf(1.44/actual,.22,.56)
		if fast and not stats.rules[1]: stats.energy=maxf(0.,stats.energy-dt*.25)
