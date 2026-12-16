extends Node
const STEPS=[0,2,4,7,9,12,14,16]
const RATE=22050
var bank=[]
var home=[]
var pad=[]
var idx=0
var el=0.
var cfg
var breeze
var mix_level=0.
var music_on=true
var chords=[0,3,4,1,0,4,2,3]
var times=0
var next=0.

func voice(wave):
	var a=AudioStreamPlayer.new()
	a.stream=wave
	a.volume_db=-80
	add_child(a)
	return a

func wave(soft):
	var data=AudioStreamWAV.new()
	data.mix_rate=RATE
	data.format=AudioStreamWAV.FORMAT_16_BITS
	var n=RATE*(5 if soft else 2)
	var bytes=PackedByteArray()
	bytes.resize(2*n)
	for i in n:
		var t=float(i)/RATE
		var k=TAU*t*(146.832 if soft else 293.665)
		var attack=smoothstep(0.,.81 if soft else .016,t)
		var amp=attack*exp(-t*(.54 if soft else 2.62))*minf(1.,(n-i)/4300.)
		var tone=.57*sin(k)+.18*sin(k*2.002)+.095*sin(k*3.001)
		if soft: tone+=.15*sin(k*1.004)
		else: tone+=.14*exp(-t*8.)*sin(k*4.03)
		bytes.encode_s16(i*2,int(tone*amp*24800.))
	data.data=bytes
	return data

func setup(game):
	cfg=game.input.cfg
	var pluck=wave(false)
	var bed=wave(true)
	for i in 6: home.append(voice(pluck))
	for i in 16: bank.append(voice(pluck))
	for i in 8: pad.append(voice(bed))
	breeze=voice(game.audio.streams.breeze)
	breeze.pitch_scale=.81

func silence():
	for a in bank+pad+home+[breeze]:
		a.stop()
		a.stream=null

func note(n,level=.57):
	var a=bank[idx%bank.size()]
	idx+=1
	a.pitch_scale=pow(2.,STEPS[n%8]/12.)
	a.volume_db=linear_to_db(maxf(.00001,cfg.effects*level*.64))
	a.play()

func tick(dt,active,kind,moving,suspended):
	if not breeze.stream: return
	mix_level=move_toward(mix_level,float(active),dt*1.6)
	if not active and mix_level==0. and not breeze.playing and next==el: return
	if not active or suspended:
		for a in bank+pad:
			if a.playing:
				a.volume_db-=dt*55.
				if a.volume_db< -59: a.stop()
		breeze.volume_db=maxf(-74.,breeze.volume_db-dt*60.)
		if not active:
			next=el
			if mix_level==0.:
				for a in bank+pad: a.stop()
		if breeze.volume_db< -65: breeze.stop()
		return
	el+=dt
	if not breeze.playing: breeze.play()
	var surf=.19+.10*sin(el*.83)+.046*sin(el*1.81)
	var vol=surf if kind==0 else (.58 if moving else .056) if kind==2 else .10
	breeze.volume_db=lerpf(breeze.volume_db,linear_to_db(maxf(.00001,mix_level*cfg.ambient*vol)),1.-exp(-9.*dt))
	if music_on and el>=next:
		var chord=chords[(times/3)%chords.size()]
		var a=pad[times%pad.size()]
		a.pitch_scale=pow(2.,(STEPS[chord]+[0,7,12][times%3])/12.)
		a.volume_db=linear_to_db(maxf(.00001,cfg.music*(.27 if kind==1 else .48)))
		a.play()
		next=el+[.74,1.24,3.68][times%3]
		times+=1
	if not music_on:
		for a in pad:
			if a.playing:
				a.volume_db-=dt*51.
				if a.volume_db< -59: a.stop()
