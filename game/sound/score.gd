extends Node
var streams={}
var layers={}
var effects=[]
var cfg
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
	synth("select",.16,659.25,"note")
	synth("coin",.61,987.77,"note")
	synth("door",.38,97,"thud")
	synth("step",.14,116,"thud")
	synth("motor",1.,55,"engine",true)
	synth("breeze",2.,0,"air",true)
	compose()
	for n in 7:
		var a=AudioStreamPlayer.new()
		add_child(a)
		effects.append(a)
	music=layer("music")
	air=layer("breeze")
	rainfall=layer("breeze")
	rainfall.pitch_scale=2.38
	engine=layer("motor")
	sea=AudioStreamPlayer3D.new()
	sea.stream=streams.breeze
	sea.position=Vector3(98,1,0)
	sea.unit_size=29
	sea.max_distance=110.
	sea.pitch_scale=.62
	add_child(sea)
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
	a.pitch_scale=pitch
	a.volume_db=linear_to_db(maxf(.0001,cfg.effects*(.24 if id=="step" else .54)))
	a.play()

func mix(driving,speed,inside,menu,wet,stereo=false,quiet=0.):
	music.pitch_scale=.84 if stereo else 1.
	rainfall.volume_db=linear_to_db(maxf(.0001,cfg.ambient*wet*.88))
	music.volume_db=linear_to_db(maxf(.0001,cfg.music*(.87 if stereo else .68 if menu else .37)))
	air.volume_db=linear_to_db(maxf(.0001,cfg.ambient*(.056 if inside else .26)))
	sea.volume_db=linear_to_db(maxf(.0001,cfg.ambient*(0. if inside else .78)))
	engine.volume_db=linear_to_db(maxf(.0001,cfg.effects*(.23 if driving else 0.)))
	if quiet>0.:
		var fade=linear_to_db(maxf(.00001,1.-quiet))
		for a in [music,rainfall,air,sea,engine]: a.volume_db+=fade
	engine.pitch_scale=.85+fmod(absf(speed),9.)*.129+absf(speed)*.045

func silence():
	for child in get_children():
		child.stop()
		child.stream=null
