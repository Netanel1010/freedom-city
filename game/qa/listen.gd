extends RefCounted
func run(q,g):
	g.new_game()
	var c=g.input.cfg
	c.music=0.
	c.ambient=0.
	g.s.rules[4]=2
	var fx=AudioEffectCapture.new()
	fx.buffer_length=6.
	AudioServer.add_bus_effect(0,fx)
	await q.get_tree().create_timer(1.6).timeout
	fx.clear_buffer()
	await q.get_tree().create_timer(4.2).timeout
	var frames=fx.get_buffer(fx.get_frames_available())
	var bytes=PackedByteArray()
	bytes.resize(frames.size()*2)
	var peak=0.
	for i in frames.size():
		peak=maxf(peak,absf(frames[i].x))
		bytes.encode_s16(i*2,int(frames[i].x*32767.))
	q.check(peak>.002 and peak<.9,"rain bus peak %.5f"%peak)
	var file=AudioStreamWAV.new()
	file.mix_rate=roundi(AudioServer.get_mix_rate())
	file.format=AudioStreamWAV.FORMAT_16_BITS
	file.data=bytes
	q.check(file.save_to_wav(q.output+"/rain.wav")==OK,"rain capture")
	g.s.inside=true
	await q.get_tree().create_timer(1.8).timeout
	q.check(g.weather.wet==0 and g.weather.rainfall>.7 and g.audio.rainfall.volume_linear<.09,"indoor rain")
	c.weather=0.
	await q.get_tree().create_timer(2.4).timeout
	q.check(g.audio.rainfall.volume_linear<.002 and g.audio.drops.volume_linear<.002,"weather fades out")
	AudioServer.remove_bus_effect(0,AudioServer.get_bus_effect_count(0)-1)
