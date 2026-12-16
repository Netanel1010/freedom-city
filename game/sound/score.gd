extends Node
var streams={}
var layers={}
var effects=[]
var cfg
var drops
var swell=0.
var rainfall
var engine
var air
var music
var sea
var fx_index=0
var rng=RandomNumberGenerator.new()
const RATE=22050

func synth(name,seconds,freq,style,loop=false):
	var length=int(RATE*seconds)
	var bytes=PackedByteArray()
	bytes.resize(length*2)
	var low=0.
	for i in length:
		var t=float(i)/RATE
		var x=TAU*freq*t
		var a=0.
		var noise=rng.randf_range(-1.,1.)
		low=lerpf(low,noise,.063)
		match style:
			"note":
				a=(sin(x)+.31*sin(2*x)+.12*sin(3*x))*exp(-t*5./seconds)*minf(1.,t*180.)
			"thud":
				a=(low*3.+sin(x*(1.-t*.8))*.65+noise*.09)*exp(-t*7./seconds)
			"air":
				a=low*(.73+.21*sin(TAU*t/seconds))+.03*noise
			"engine":
				a=.4*sin(x)+.27*sin(2*x)+.11*sin(4*x)+.06*sin(7*x)+.18*low
		bytes.encode_s16(i*2,int(clampf(a,-1.,1.)*20500.))
	var stream=AudioStreamWAV.new()
	stream.mix_rate=RATE
	stream.format=AudioStreamWAV.FORMAT_16_BITS
	stream.data=bytes
	if loop:
		stream.loop_end=length
		stream.loop_mode=AudioStreamWAV.LOOP_FORWARD
	streams[name]=stream

func build(settings):
	cfg=settings
	rng.seed=225
	synth("select",.13,440.,"note")
	synth("coin",.47,659.25,"note")
	synth("door",.38,97,"thud")
	synth("step",.14,116,"thud")
	synth("motor",1.,55,"engine",true)
	synth("breeze",5.,0,"air",true)
	synth("trill",.28,523.25,"note")
	synth("wood",.19,172.,"thud")
	var shower=preload("res://sound/shower.gd")
	streams.rain=shower.make(rng,8.3)
	streams.drops=shower.make(rng,11.7,true)
	compose()
	for n in 7:
		var a=AudioStreamPlayer.new()
		add_child(a)
		effects.append(a)
	music=layer("music")
	air=layer("breeze")
	rainfall=layer("rain")
	drops=layer("drops")
	engine=layer("motor")
	sea=AudioStreamPlayer3D.new()
	sea.stream=streams.breeze
	sea.position=Vector3(98,1,0)
	sea.unit_size=29
	sea.max_distance=110.
	sea.pitch_scale=.62
	add_child(sea)
	sea.volume_db=-70.
	sea.play()

func layer(id):
	var a=AudioStreamPlayer.new()
	a.stream=streams[id]
	a.volume_db=-65.
	add_child(a)
	a.play()
	return a

func compose():
	# Sixteen bars, three voices. A pentatonic guitar motif over moving bass.
	var result=AudioStreamWAV.new()
	var notes=[0,7,14,7,16,14,7,11, -3,4,12,16,19,16,12,4, -5,2,11,14,19,14,11,2, -7,0,9,12,16,14,12,9]
	var n=int(.32*RATE)
	var bytes=PackedByteArray()
	var length=notes.size()*n*2
	bytes.resize(length*2)
	for j in notes.size()*2:
		var f=TAU*164.814*pow(2.,notes[j%32]/12.)
		var bass=TAU*82.407*pow(2.,notes[(j%32)/8*8]/12.)
		for i in n:
			var t=float(i)/RATE
			var ring=t+.32*(j%8)
			var tone=sin(f*t)+.24*sin(f*2.*t)
			var a=.35*tone*minf(t*62.,1.)*exp(-t*13.)+.37*sin(bass*ring)*exp(-ring*1.54)*minf(1.,ring*7.)
			if j>=32: a+=.13*sin(f*.5*t)*sin(t*PI/.32)
			bytes.encode_s16(2*(j*n+i),int(a*22300))
	result.data=bytes
	result.format=AudioStreamWAV.FORMAT_16_BITS
	result.mix_rate=RATE
	result.loop_end=length
	result.loop_mode=AudioStreamWAV.LOOP_FORWARD
	streams.music=result

func play(id,pitch=1.):
	var a=effects[fx_index]
	fx_index=(fx_index+1)%effects.size()
	a.stream=streams[id]
	a.pitch_scale=pitch*rng.randf_range(.968,1.032)
	a.volume_db=linear_to_db(maxf(.0001,cfg.effects*(.18 if id=="step" else .29 if id=="select" else .41)))
	a.play()

var crossfade=1.
func fade_to(a,level,rate):
	# Evening already fades in over 625 ms. Keep that independent of weather smoothing.
	layers[a]=lerpf(layers.get(a,0.),level,rate)
	a.volume_linear=maxf(.00001,layers[a]*crossfade)

func mix(dt,driving,speed,inside,menu,wet,shore,stereo=false,quiet=0.):
	AudioServer.set_bus_volume_linear(0,clampf(cfg.master,0.,1.))
	swell+=dt
	var smooth=1.-exp(-dt*2.35)
	crossfade=1.-quiet
	music.pitch_scale=.84 if stereo else 1.
	var rain=cfg.weather*wet
	fade_to(rainfall,rain*(.104 if inside else .245-.04*shore),smooth)
	fade_to(drops,rain*(.041 if inside else .19+.14*wet),smooth)
	drops.pitch_scale=lerpf(drops.pitch_scale,.62 if inside else 1.-.12*shore,smooth)
	fade_to(music,cfg.music*(.78 if stereo else .54 if menu else .35),smooth)
	fade_to(air,cfg.ambient*(.045 if inside else .22),smooth)
	var tide=.61+.14*sin(swell*.83)+.07*sin(swell*1.39)
	fade_to(sea,cfg.ambient*(0. if inside else tide),smooth)
	fade_to(engine,cfg.vehicles*(.205 if driving else 0.),1.-exp(-dt*8.))
	engine.pitch_scale=lerpf(engine.pitch_scale,.82+minf(2.1,absf(speed)*.078),1.-exp(-dt*6.))

func silence():
	for child in get_children():
		child.stop()
		child.stream=null
