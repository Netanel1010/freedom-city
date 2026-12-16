extends RefCounted

func run(q,g):
	var d=g.dusk
	var capture=AudioEffectCapture.new()
	capture.buffer_length=.7
	AudioServer.add_bus_effect(0,capture)
	var file=g.disk.file(0)
	var before=FileAccess.get_sha256(file) if FileAccess.file_exists(file) else ""
	await q.wait_ticks(5)
	g.menus.build()
	q.check(g.mode=="title" and g.menus.options.any(func(r): return r[0]=="free"),"title offers Free Life")
	await q.shot("welcome")
	g.choose("dusk")
	await q.wait_ticks(65)
	q.check(g.mode=="evening" and not g.playing and g.audio.music.volume_db< -60.,"standalone with music crossfade")
	await q.shot("evening")
	q.tap(KEY_1)
	q.check(d.bay.visible and d.kind==0,"sunset")
	var n=d.bay.serial
	q.tap(KEY_SPACE)
	q.check(d.bay.serial==n+1 and d.music.idx>0,"lantern and note")
	await q.wait_ticks(58)
	await q.shot("sunset")
	d.action("still")
	var p=d.bay.ship.position
	d.action("sky")
	await q.wait_ticks(182)
	q.check(d.bay.ship.position==p and d.bay.sunrise>.99,"stationary view and night sky")
	await q.shot("moonlight")
	q.tap(KEY_H)
	q.check(d.hidden,"hide controls")
	q.tap(KEY_ESCAPE)
	q.check(not d.hidden and d.kind==0,"restore controls")
	q.tap(KEY_ESCAPE)
	q.tap(KEY_2)
	d.pond.beats.fill(-1)
	q.tap(KEY_SPACE)
	for i in [0,2,5,4,3,7,1]:
		q.tap(KEY_1+i)
		await q.wait_ticks(10)
	q.check(d.pond.looping and d.pond.beats.count(-1)<22,"record notes")
	d.pond.tap(Vector2(450,518))
	await q.shot("pond")
	var notes=d.music.idx
	for i in 24: d.pond.tick(.42)
	q.check(d.music.idx>notes,"notes replay")
	q.tap(KEY_S)
	var score=d.pond.beats.duplicate()
	d.recorded=[]
	d.read_song()
	q.check(d.recorded==score,"read saved notes")
	if q.images:
		capture.clear_buffer()
		q.tap(KEY_4)
		var until=Time.get_ticks_msec()+240
		while Time.get_ticks_msec()<until: await g.get_tree().process_frame
		var peak=0.
		for v in capture.get_buffer(capture.get_frames_available()): peak=maxf(peak,maxf(absf(v.x),absf(v.y)))
		q.check(peak>.001 and peak<1.,"pond master audio peak %.4f"%peak)
	AudioServer.remove_bus_effect(0,AudioServer.get_bus_effect_count(0)-1)
	d.action("reset_notes")
	q.check(d.pond.beats.count(-1)==24,"clear phrase")
	d.action("load_song")
	q.check(d.pond.beats==score and d.pond.looping,"restore loop")
	d.action("music")
	await q.wait_ticks(95)
	q.check(not d.music.music_on and d.music.pad.all(func(a): return not a.playing),"mute background harmony")
	d.action("music")
	q.tap(KEY_ESCAPE)
	q.tap(KEY_3)
	var s=d.sand
	q.tap(KEY_SPACE)
	s.start(Vector2(1070,450))
	for i in 300:
		var angle=i*.048
		s.move(Vector2(800,450)+Vector2.from_angle(angle)*(270.-i*.78))
	s.drawing=false
	s.start(Vector2(84,600))
	for i in 230: s.move(Vector2(84+6.3*i,623.+84.*sin(i*.048)))
	s.drawing=false
	q.tap(KEY_Z)
	q.check(s.strokes.size()==1 and s.undone.size()==1,"rake undo")
	q.tap(KEY_Y)
	q.check(s.strokes.size()==2 and s.brush==1,"redo")
	await q.wait_ticks(4)
	await q.shot("sand")
	if q.images:
		var count=d.history.size()
		q.tap(KEY_P)
		await q.wait_ticks(8)
		q.check(d.history.size()==count+1 and not d.busy,"save rendered postcard")
		q.tap(KEY_ESCAPE)
		d.action("album")
		q.check(d.photo and d.photo.get_width()>0,"load local postcard")
		await q.shot("album")
	q.tap(KEY_ESCAPE)
	q.tap(KEY_ESCAPE)
	q.check(g.mode=="title" and not g.playing and not s.art.visible,"back to title")
	q.check((FileAccess.get_sha256(file) if FileAccess.file_exists(file) else "")==before,"standalone leaves campaign file untouched")
	g.new_game()
	g.fest.begin("relay")
	await q.wait_ticks(8)
	q.tap(KEY_ESCAPE)
	var state=JSON.stringify(g.s)
	var camera=g.camera.transform
	var car=g.car.transform
	var boat=d.bay.ship.transform
	g.choose("dusk")
	q.tap(KEY_1)
	q.tap(KEY_SPACE)
	d.freeze=true
	var t=d.elapsed
	await q.wait_ticks(10)
	q.check(d.elapsed==t,"pause when unfocused")
	q.tap(KEY_ENTER)
	await q.wait_ticks(8)
	q.tap(KEY_ESCAPE)
	g.input.cfg.he=false
	await q.shot("evening_en")
	q.tap(KEY_ESCAPE)
	q.check(g.mode=="pause" and JSON.stringify(g.s)==state and g.s.task=="relay","task, time, wallet, needs unchanged")
	q.check(g.camera.transform.is_equal_approx(camera) and g.car.transform==car and d.bay.ship.transform==boat,"restore scene and camera")
	q.tap(KEY_ESCAPE)
	await q.wait_ticks(5)
	q.check(g.mode=="play" and g.s.elapsed>0.,"resume street route")
	g.choose("cancel_task")
	q.move_to(g.PLACES.home)
	q.tap(KEY_E)
	g.s.hi_fi=true
	g.fest.sync()
	g.choose("listen")
	await q.wait_ticks(10)
	q.check(g.s.inside and d.home_beat>=0 and d.music.home.any(func(a):return a.playing),"personal music on apartment stereo")
