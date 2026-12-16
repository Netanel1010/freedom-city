extends RefCounted
# Different loop lengths keep the wind, surf, drops and canopy out of phase.
const RATE=12000
const BLEND=3600

static func make(rng,seconds,drops=false):
	var n=roundi(seconds*RATE)
	var samples=PackedFloat32Array()
	samples.resize(n+BLEND)
	var slow=0.
	var mid=0.
	var body=0.
	var next=0
	var pitch=0.
	var gain=0.
	var age=0.
	for i in samples.size():
		if drops:
			if i>=next:
				next=i+rng.randi_range(520,3300)
				gain=rng.randf_range(.045,.27)
				pitch=TAU*rng.randf_range(370.,1230.)
				age=0.
			age+=1./RATE
			samples[i]=gain*(sin(pitch*age*(.96+age*1.7))+mid)*minf(age*600.,1.)*exp(-age*65.)
			mid=lerpf(mid,rng.randf_range(-1.,1.),.48)
		else:
			mid=lerpf(mid,rng.randf_range(-1.,1.),.48)
			body=lerpf(body,mid,.29)
			slow=lerpf(slow,body,.08)
			samples[i]=(body-.58*slow)*(.88+.1*sin(TAU*i/n))
	var bytes=PackedByteArray()
	bytes.resize(n*2)
	for i in n:
		var value=samples[i]
		if i<BLEND: value=lerpf(samples[i+n],value,smoothstep(0.,1.,float(i)/BLEND))
		bytes.encode_s16(i*2,roundi(clampf(value,-1.,1.)*29000.))
	var stream=AudioStreamWAV.new()
	stream.mix_rate=RATE
	stream.format=AudioStreamWAV.FORMAT_16_BITS
	stream.data=bytes
	stream.loop_end=n
	stream.loop_mode=AudioStreamWAV.LOOP_FORWARD
	return stream
