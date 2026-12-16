extends Node3D
var rain=GPUParticles3D.new()
var rainfall=0.
var wet=0.
var fog=0.
var windy=false

func _ready():
	var drops=ParticleProcessMaterial.new()
	drops.emission_shape=ParticleProcessMaterial.EMISSION_SHAPE_BOX
	drops.emission_box_extents=Vector3(15,1,15)
	drops.direction=Vector3(.17,-1,.05)
	drops.spread=2.
	drops.initial_velocity_min=18.
	drops.initial_velocity_max=24.
	drops.gravity=Vector3(0,-8,0)
	rain.process_material=drops
	rain.amount=1800
	rain.lifetime=.85
	rain.visibility_aabb=AABB(Vector3(-22,-24,-22),Vector3(44,40,44))
	var piece=BoxMesh.new()
	piece.size=Vector3(.014,.37,.014)
	var m=StandardMaterial3D.new()
	m.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
	m.albedo_color=Color(.78,.89,1.,.36)
	m.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
	piece.material=m
	rain.draw_pass_1=piece
	rain.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	rain.emitting=false
	add_child(rain)

func tick(s,pos,city):
	# Three-hour rain fronts and morning mist follow the save's local clock.
	var phase=fposmod(s.hour+2.*(s.day-1),12.)
	var outside=not s.inside
	rainfall=(smoothstep(6.6,7.25,phase)*(1.-smoothstep(8.75,9.45,phase)))
	fog=(smoothstep(4.,5.,s.hour)*(1.-smoothstep(7.,8.5,s.hour))) if outside else 0.
	if s.rules[4]==1: rainfall=0.
	if s.rules[4]==2: rainfall=.83
	wet=rainfall if outside else 0.
	position=pos+Vector3(-1,11.5,0)
	rain.emitting=wet>.06
	rain.amount_ratio=wet
	city.env.fog_density+=wet*.0095+fog*.017
	city.sun.light_energy*=1.-wet*.68
	city.env.fog_light_color=city.env.fog_light_color.lerp(Color("7794a6") if not city.is_night else Color("20394a"),wet*.83)
	city.env.fog_sky_affect=.58*wet+.62*fog
	for material in city.grounds:
		material.set_shader_parameter("wet",wet)
