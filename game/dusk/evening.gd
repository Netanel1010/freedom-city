extends Node
var g
var music=preload("res://dusk/sound.gd").new()
var bay=preload("res://dusk/harbour.gd").new()
var sand=preload("res://dusk/sand.gd").new()
var pond=preload("res://dusk/pond.gd").new()
var panel=preload("res://dusk/panel.gd").new()
var origin=""
var kind=-1
var hidden=false
var busy=false
var freeze=false
var history=[]
var index=0
var photo
var old_view
var old_mask
var old_fov
var old_time
var marks=[]
var saved_tip=""
var tip=0.
var elapsed=0.
var directory
var recorded=[]
var home_clock=0.
var home_beat=-1

func setup(game):
	g=game
	directory=g.disk.folder+"moments/"
	for node in [bay,music,sand]: add_child(node)
	bay.build(g)
	music.setup(g)
	sand.build()
	pond.music=music
	panel.d=self
	read_song()
	if recorded: pond.beats=recorded.duplicate()

func read_song():
	var path=directory+"melody.json"
	if not FileAccess.file_exists(path): return
	var file=FileAccess.open(path,FileAccess.READ)
	if not file or file.get_length()>512: return
	var data=JSON.parse_string(file.get_as_text())
	if not data is Array or data.size()!=24: return
	for i in 24:
		var n=data[i]
		if typeof(n) not in [TYPE_INT,TYPE_FLOAT] or n!=floor(n) or n< -1 or n>7: return
		data[i]=int(n)
	if data.count(-1)<24: recorded=data

func save_song():
	if pond.beats.count(-1)==24:
		message(t("Start the loop, then play some notes","מפעילים לולאה ומנגנים כמה צלילים"))
		return
	if DirAccess.make_dir_recursive_absolute(directory)==OK:
		var file=FileAccess.open(directory+"melody.json",FileAccess.WRITE)
		if file:
			file.store_string(JSON.stringify(pond.beats))
			file.flush()
			var ok=file.get_error()==OK
			file.close()
			if ok:
				recorded=pond.beats.duplicate()
				message(t("Saved for the apartment stereo","נשמר במערכת השמע בדירה"))
				return
	message(t("Could not save the melody","שמירת המנגינה נכשלה"))

func home_song(dt,on):
	if recorded.is_empty() or not on:
		if home_beat>=0:
			for voice in music.home: voice.stop()
			home_beat=-1
			home_clock=0.
		return
	g.audio.music.volume_db-=22.
	home_clock-=dt
	if home_clock<=0.:
		home_clock+=.42
		home_beat=(home_beat+1)%24
		var n=recorded[home_beat]
		if n>=0:
			var voice=music.home[home_beat%6]
			voice.pitch_scale=pow(2.,music.STEPS[n]/12.)
			voice.volume_db=linear_to_db(maxf(.00001,g.input.cfg.music*.78))
			voice.play()

func t(a,b): return g.t(a,b)

func enter():
	origin=g.mode
	old_view=g.camera.transform
	old_mask=g.camera.cull_mask
	old_fov=g.camera.fov
	old_time=g.city.weather_time
	marks=[g.city.gate.visible,g.fest.props.target.visible,g.fest.props.card.visible]
	g.notice_time=0.
	g.show_menu("evening")
	history.clear()
	for name in DirAccess.get_files_at(directory) if DirAccess.dir_exists_absolute(directory) else []:
		if name.begins_with("quay_") and name.ends_with(".png"): history.append(name)
	history.sort()
	history.reverse()
	select(-1)

func select(i):
	if busy: return
	freeze=false
	tip=0.
	hidden=false
	sand.show_art(i==2)
	kind=i
	g.camera.cull_mask=old_mask if kind in [-1,0] else 0
	g.hud.selected=-1 if i>=0 else 0
	g.hud.buttons.clear()
	if i==0 or i==-1:
		if not bay.visible: bay.enter()
	else: bay.leave()
	if i==3:
		index=0
		read_photo()
	else: photo=null

func leave():
	if busy: return
	bay.leave()
	sand.show_art(false)
	g.city.sky.set_shader_parameter("dusk",0.)
	g.city.weather_time=old_time
	g.city.lighting(g.s.hour if g.playing else 16.9,0.)
	if g.playing: g.weather.tick(g.s,g.here(),g.city)
	g.camera.transform=old_view
	g.camera.fov=old_fov
	g.camera.cull_mask=old_mask
	g.city.gate.visible=marks[0]
	g.fest.props.target.visible=marks[1]
	g.fest.props.card.visible=marks[2]
	photo=null
	g.show_menu(origin)

func tick(dt):
	if freeze: return
	tip=maxf(0.,tip-dt)
	elapsed+=dt
	if bay.visible: bay.tick(dt)
	if kind==1: pond.tick(dt)

func message(text):
	saved_tip=text
	tip=2.6

func read_photo():
	photo=null
	if history.is_empty(): return
	index=posmod(index,history.size())
	var file=directory+history[index]
	if FileAccess.file_exists(file):
		var img=Image.load_from_file(file)
		if img and not img.is_empty(): photo=ImageTexture.create_from_image(img)

func postcard():
	if busy or kind not in [0,1,2] or DisplayServer.get_name()=="headless": return
	busy=true
	sand.drawing=false
	g.hud.queue_redraw()
	await RenderingServer.frame_post_draw
	await RenderingServer.frame_post_draw
	var img=g.get_viewport().get_texture().get_image()
	var stamp=Time.get_datetime_string_from_system().replace(":","-")
	var name="quay_"+stamp+"_"+str(Time.get_ticks_msec())+".png"
	if img.get_width()>1920:
		img.resize(1920,roundi(img.get_height()*1920./img.get_width()),Image.INTERPOLATE_LANCZOS)
	var ok=DirAccess.make_dir_recursive_absolute(directory)==OK and not FileAccess.file_exists(directory+name) and img.save_png(directory+name)==OK
	if ok:
		history.push_front(name)
		music.note(4,.37)
		message(t("Postcard saved to your album","הגלויה נשמרה באלבום שלך"))
	else: message(t("Could not save this postcard","לא ניתן לשמור את הגלויה"))
	busy=false

func action(key):
	match key:
		"dusk": enter()
		"end_dusk": leave()
		"dusk_home": select(-1)
		"water": select(0)
		"keys": select(1)
		"garden": select(2)
		"album": select(3)
		"previous": index-=1; read_photo()
		"next": index+=1; read_photo()
		"music": music.music_on=not music.music_on
		"still": bay.paused=not bay.paused
		"sky": bay.dark=not bay.dark
		"light":
			bay.release()
			music.note([0,4,3,2,5,1,4,3][bay.serial%8])
		"loop": pond.looping=not pond.looping
		"reset_notes": pond.beats.fill(-1)
		"store_song": save_song()
		"load_song":
			if recorded:
				pond.beats=recorded.duplicate()
				pond.step=23
				pond.clock=.42
				pond.looping=true
		"tool": sand.brush=(sand.brush+1)%3
		"undo": sand.undo()
		"redo": sand.redo()
		"photo": postcard()
		"hide": hidden=not hidden
		"unfreeze": freeze=false
		_: return
	if key not in ["light","photo","dusk","end_dusk"]: music.note(0,.18)

func button_at(p):
	for item in g.hud.buttons:
		if item[1].has_point(p): return item[0]
	return ""

func input(ev):
	if busy: return
	var h=g.hud
	var p=h.get_local_mouse_position()
	if freeze:
		if (ev is InputEventKey or ev is InputEventMouseButton) and ev.pressed: freeze=false
		return
	if ev is InputEventKey:
		if not ev.pressed or ev.echo: return
		var key=ev.physical_keycode
		if key==KEY_ESCAPE:
			if hidden: hidden=false
			elif kind<0: leave()
			else: select(-1)
			return
		if kind<0:
			if key in [KEY_1,KEY_2,KEY_3]: select(key-KEY_1)
			elif key==KEY_LEFT or key==KEY_RIGHT:
				var d=1 if (key==KEY_LEFT)==g.input.cfg.he else -1
				h.selected=posmod(h.selected+d,maxi(1,h.buttons.size()))
			else: h.navigate(ev)
			return
		match key:
			KEY_H: hidden=not hidden
			KEY_M: action("music")
			KEY_P: postcard()
			KEY_S: if kind==1: save_song()
			KEY_SPACE:
				if kind==0: action("light")
				elif kind==1: action("loop")
				elif kind==2: action("tool")
			KEY_Z: if kind==2: sand.undo()
			KEY_Y: if kind==2: sand.redo()
			KEY_LEFT: if kind==3: action("previous")
			KEY_RIGHT: if kind==3: action("next")
			_:
				if kind==1 and key>=KEY_1 and key<=KEY_8:
					pond.play(key-KEY_1,pond.PADS[key-KEY_1],true)
		return
	if ev is InputEventMouseMotion:
		if kind==2 and sand.drawing: sand.move(p/h.size*Vector2(1600,900))
		else:
			h.selected=0 if kind<0 else -1
			h.navigate(ev)
		return
	if not ev is InputEventMouseButton: return
	if not ev.pressed:
		sand.drawing=false
		return
	if ev.button_index==MOUSE_BUTTON_RIGHT:
		if kind==2: sand.undo()
		elif kind>=0: hidden=not hidden
		return
	if ev.button_index!=MOUSE_BUTTON_LEFT: return
	var control=button_at(p) if not hidden else ""
	if control!="": action(control)
	elif kind==0: action("light")
	elif kind==1: pond.tap(p-h.size*.5+Vector2(800,450))
	elif kind==2: sand.start(p/h.size*Vector2(1600,900))
