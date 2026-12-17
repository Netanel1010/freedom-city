extends Node3D
const District=preload("res://city/district.gd")
const PLACES=District.PLACES
const QA=preload("res://qa/suite.gd")
var city=District.new()
var player=preload("res://actors/walker.gd").new()
var weather=preload("res://city/weather.gd").new()
var car=preload("res://actors/vehicle.gd").new()
var camera=preload("res://actors/view.gd").new()
var folks=preload("res://actors/residents.gd").new()
var input=preload("res://core/controls.gd").new()
var life=preload("res://core/life.gd").new()
var story=preload("res://core/missions.gd").new()
var disk=preload("res://core/storage.gd").new()
var file_dialog_open=false
var audio=preload("res://sound/score.gd").new()
var fest=preload("res://festival/festival.gd").new()
var dusk=preload("res://dusk/evening.gd").new()
var hud=preload("res://ui/hud.gd").new()
var menus=preload("res://ui/menus.gd").new()
var mode="title"
var playing=false
var focus_id=""
var friend=-1
var near_auto=false
var notice=""
var notice_time=0.
var anim=0.
var timer=0.
var total=0.
var waiting=""
var slots={}
var adv=preload("res://quay/adventure.gd").new()
var coach=preload("res://quay/coach.gd").new()
var monitor=preload("res://quay/monitor.gd").new()
var web=preload("res://core/web_port.gd").new()
var scaling=preload("res://core/scaling.gd").new()
var qa=false
var last_day=0
var known=false
var s:Dictionary:
	get: return life.data

func _ready():
	web.init(self)
	qa=OS.get_cmdline_user_args().has("--qa")
	if qa:
		disk.folder="user://qa/"
		DirAccess.make_dir_recursive_absolute(disk.folder)
		input.path=disk.folder+"test.cfg"
	else:
		input.load_options()
	input.apply_keys()
	for node in [city,weather,player,car,camera,folks,audio]: add_child(node)
	city.build()
	folks.build()
	fest.setup(self)
	adv.setup(self)
	city.MeshBatches.arrays_by_mesh.clear()
	audio.build(input.cfg)
	add_child(dusk)
	dusk.setup(self)
	player.footstep.connect(step)
	car.bump.connect(func(): audio.play("door",.54))
	var canvas=CanvasLayer.new()
	add_child(canvas)
	canvas.add_child(hud)
	hud.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	hud.g=self
	menus.g=self
	get_tree().auto_accept_quit=false
	scaling.init(self)
	graphics()
	apply_state()
	show_menu("title")
	web.start()
	if qa:
		var suite=QA.new()
		add_child(suite)
		suite.call_deferred("run",self)

func t(en,he):
	return he if input.cfg.he else en

func graphics():
	var c=input.cfg
	var vp=get_viewport()
	scaling.economical(c.quality==-2)
	vp.scaling_3d_scale=c.scale
	camera.far=110. if c.quality< -1 else 164. if c.quality<0 else 510.
	camera.motion=c.motion
	adv.art.detail=c.motion and c.quality>=0
	weather.rain.amount=80 if c.quality==-2 else 220 if c.quality<0 else 600 if c.quality<1 else 1800
	city.sea.material_override.set_shader_parameter("lite",c.quality<1)
	var quality=maxi(0,c.quality)
	vp.msaa_3d=[0,0,1,2][quality]
	if not web.WEB: vp.screen_space_aa=Viewport.SCREEN_SPACE_AA_FXAA if c.quality in [0,1] else Viewport.SCREEN_SPACE_AA_DISABLED
	city.sun.shadow_enabled=c.shadow>0
	city.sun.directional_shadow_max_distance=[50.,64.,115.,170.][c.shadow]
	if not web.WEB: city.env.ssao_enabled=c.quality>1
	city.env.glow_enabled=c.quality>0
	city.lamps_enabled=c.quality>0
	Engine.max_fps=c.limit
	if DisplayServer.get_name()!="headless" and not web.WEB:
		DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_ENABLED if c.sync else DisplayServer.VSYNC_DISABLED)
		if not qa:
			if c.fullscreen: DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)
			elif DisplayServer.window_get_mode()==DisplayServer.WINDOW_MODE_FULLSCREEN: DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)

func step():
	var p=player.position
	var road=abs(p.x)<6. or abs(p.z)<6. or abs(abs(p.x)-70.)<6. or abs(abs(p.z)-60.)<6.
	audio.play("step",(.72 if s.inside or p.x>81 else 1.36 if road else 1.)+randf_range(-.06,.07))

func snapshot():
	s.pos=[player.position.x,player.position.y,player.position.z]
	s.auto=[car.position.x,0,car.position.z]
	s.angle=car.rotation.y
	s.yaw=camera.yaw
	s.ride=car.driving
	s.light=car.lights
	return life.store()

func apply_state():
	player.position=Vector3(s.pos[0],s.pos[1],s.pos[2])
	car.position=Vector3(s.auto[0],0,s.auto[2])
	car.rotation.y=s.angle
	car.reset_physics_interpolation()
	car.driving=s.ride
	car.lights=s.light
	car.stop()
	player.enable(not car.driving)
	player.person.rotation.y=s.yaw
	player.reset_physics_interpolation()
	camera.reset(s.yaw)
	camera.first=false
	camera.view_mode=0
	city.lighting(s.hour,0.)
	car.model.motion(.01,0.,0.,false,s.light or (s.ride and city.is_night))
	timer=0.
	focus_id=""
	near_auto=false
	notice_time=0.
	last_day=s.day
	fest.props.reset_round()
	fest.music_time=0.
	fest.sync()
	adv.reset()
	coach.reset(self)

func save(slot=0,manual=false):
	var finishing=manual and s.lesson==9
	if finishing:s.lesson=10
	var ok=disk.write(slot,snapshot())
	if finishing and not ok:s.lesson=9
	if not ok: toast(t("Save failed • previous file retained","השמירה נכשלה. הקובץ הקודם נשמר"))
	elif finishing:toast(t("Saved! Choose Continue to come back.","נשמר! כדי לחזור בחרו המשך משחק."))
	elif manual: toast(t("Game saved","המשחק נשמר"))
	timer=0.
	return ok

func load_game(slot):
	var saved=disk.read(slot)
	if saved==null:
		toast(t("No valid save found","לא נמצאה שמירה תקינה"))
		return false
	life.restore(saved)
	apply_state()
	playing=true
	show_menu("play")
	toast(t("Recovered from backup","שוחזר מגיבוי") if disk.recovered else t("Welcome back to South Quay","ברוכים השבים לרציף דרום"))
	return true

func new_game():
	life.reset()
	apply_state()
	playing=true
	show_menu("play")
	save()

func toast(text):
	notice=text
	notice_time=3.2

func show_menu(id):
	mode=id
	if id=="bag" and s.lesson==6:s.lesson=7
	anim=0.
	waiting=""
	hud.selected=0
	hud.buttons.clear()
	fest.studio.switch(self,id in ["tune","paintshop"])
	if id!="play" and adv.project>=0: adv.cancel()
	if id in ["load","save","title"]:
		slots.clear()
		for n in 4:
			var d=disk.read(n)
			if d: slots[n]=d.paths[d.active]
	if id=="title":
		playing=false
		weather.rain.emitting=false
		city.env.fog_sky_affect=0.
		city.gate.visible=false
		fest.props.reset_round()
		city.lighting(16.9,0.)
	if not qa:
		if web.api: web.api.mode(id)
		else: Input.mouse_mode=Input.MOUSE_MODE_CAPTURED if id=="play" else Input.MOUSE_MODE_VISIBLE
	hud.queue_redraw()

func _notification(what):
	if not is_node_ready(): return
	if what==NOTIFICATION_WM_CLOSE_REQUEST:
		close_game()
	if what==NOTIFICATION_APPLICATION_FOCUS_OUT and not qa:
		if mode=="play": show_menu("pause")
		elif mode=="event": show_menu("event_pause")
		elif mode=="evening":
			dusk.freeze=true
			dusk.sand.drawing=false

func close_game():
	if mode=="evening":
		dusk.busy=false
		dusk.leave()
	if playing and not save():
		show_menu("pause")
		return
	dusk.music.silence()
	audio.silence()
	await get_tree().create_timer(.1).timeout
	get_tree().quit()

func _input(ev):
	if file_dialog_open: return
	if ev is InputEventJoypadButton and ev.pressed and waiting=="":
		var pad={JOY_BUTTON_START:KEY_ESCAPE,JOY_BUTTON_B:KEY_ESCAPE,JOY_BUTTON_DPAD_UP:KEY_UP,JOY_BUTTON_DPAD_DOWN:KEY_DOWN,JOY_BUTTON_DPAD_LEFT:KEY_LEFT,JOY_BUTTON_DPAD_RIGHT:KEY_RIGHT}
		if mode=="play":
			pad.merge({JOY_BUTTON_X:input.keys.act,JOY_BUTTON_Y:input.keys.ride,JOY_BUTTON_RIGHT_SHOULDER:input.keys.craft,JOY_BUTTON_BACK:input.keys.bag})
		else:pad[JOY_BUTTON_A]=KEY_ENTER
		if pad.has(ev.button_index):
			var code=pad[ev.button_index]
			ev=InputEventKey.new()
			ev.keycode=code
			ev.physical_keycode=code
			ev.pressed=true
	if web.WEB and web.input(ev): return
	if mode=="play" and ev is InputEventKey and ev.pressed and not ev.echo:
		if ev.keycode==KEY_F1 and not KEY_F1 in input.keys.values():
			coach.toggle(self)
			return
		if ev.physical_keycode==KEY_Z and not car.driving:
			adv.unbuild()
			return
		if adv.project>=0:
			if ev.keycode==KEY_ESCAPE:
				adv.cancel()
				return
			if ev.physical_keycode==KEY_R:
				adv.angle=(adv.angle+1)%4
				adv.preview()
				return
	if mode=="evening":
		dusk.input(ev)
		return
	if mode=="event":
		if ev is InputEventKey and ev.pressed and ev.keycode==KEY_ESCAPE: show_menu("event_pause")
		elif ev is InputEventKey and ev.pressed and not ev.echo and ev.is_action("fps"): command("fps")
		elif ev is InputEventKey or ev is InputEventMouseButton: fest.press(ev)
		return
	if waiting!="":
		if ev is InputEventKey and ev.pressed and not ev.echo:
			if ev.keycode!=KEY_ESCAPE and ev.physical_keycode!=0:
				input.bind(waiting,ev.physical_keycode)
			waiting=""
		return
	if ev is InputEventMouseMotion and mode=="play":
		if not web.api or web.api.locked: camera.look(ev.relative,input.cfg.look)
		return
	if ev is InputEventKey and ev.pressed and not ev.echo:
		if ev.keycode==KEY_ESCAPE:
			if mode=="play": show_menu("pause")
			else: back()
			return
		if mode!="play":
			if mode=="workshop" and ev.is_action("craft"):
				show_menu("play")
				return
			if mode=="festival" and ev.is_action("festival"):
				show_menu("play")
				return
			if (mode=="map" and ev.is_action("map")) or (mode=="bag" and ev.is_action("bag")) or (mode=="lives" and ev.is_action("lives")):
				back()
				return
			hud.navigate(ev)
			return
		for id in ["act","ride","camera","map","bag","lights","lives","fps","festival","craft","stats"]:
			if ev.is_action(id):
				command(id)
				return
	if mode!="play": hud.navigate(ev)

func back():
	match mode:
		"title": return
		"plans","journal": show_menu("workshop")
		"detail","club","flat","book","tune": fest.open_board()
		"event_pause": show_menu("event")
		"paintshop": show_menu("tune")
		"bindings","video","sound": show_menu("settings")
		"settings","load","save","confirm": show_menu("pause" if playing else "title")
		"business","assets": show_menu("bag")
		_: show_menu("play")

func command(id):
	match id:
		"stats": menus.change("detail")
		"craft": adv.workbench()
		"fps": menus.change("show_fps")
		"festival": fest.open_board()
		"act":
			nearby()
			if fest.handoff(): return
			if adv.interact(): return
			if focus_id in ["listen","workout"]:
				fest.action(focus_id)
				return
			if focus_id=="festival":
				fest.open_board()
				return
			if focus_id in ["fish","boat","hoop"]:
				if s.target==focus_id: s.target=""
				fest.details(focus_id)
				return
			if focus_id=="": return
			if focus_id=="exit" or focus_id=="home":
				s.inside=not s.inside
				player.position=Vector3(-150,.04,2.84) if s.inside else Vector3(-9.8,.04,22)
				player.velocity=Vector3.ZERO
				camera.reset(0. if s.inside else -PI/2)
				player.person.rotation.y=camera.yaw
				audio.play("door")
				if s.target=="home": s.target=""
				focus_id=""
				save()
			else:
				if focus_id in ["cafe","market"]: audio.play("select",1.3)
				if focus_id==s.target: s.target=""
				if focus_id=="talk": known=folks.IDS[friend] in s.met
				if focus_id=="talk" and not known:
					s.met.append(folks.IDS[friend])
					s.rep+=1
				show_menu(focus_id)
		"ride":
			adv.cancel()
			nearby()
			if car.driving:
				var exit=car.exit_point(player)
				if exit==null:
					toast(t("Stop in an open space to get out","יש לעצור בשטח פנוי כדי לצאת"))
					return
				player.position=exit
				player.enable(true)
				car.driving=false
				car.stop()
				car.model.motion(.05,0,0,false,false)
			elif near_auto:
				player.enable(false)
				car.driving=true
				s.drives+=1
				if s.target=="car": s.target=""
			else:
				toast(t("Move closer to your car","צריך להתקרב לרכב"))
				return
			camera.reset(car.rotation.y)
			audio.play("door")
			nearby()
		"lights":
			if car.driving:
				car.lights=not car.lights
				toast(t("Headlights on","פנסים דולקים") if car.lights else t("Automatic lights","תאורה אוטומטית"))
		"camera": camera.swap(car.driving)
		_: show_menu(id)

func here():
	return car.position if car.driving else player.position

func nearby():
	focus_id=""
	near_auto=false
	friend=-1
	if car.driving: return
	var pos=player.position
	near_auto=pos.distance_to(car.position)<3.8 and absf(pos.y)<1.3
	var best=2.78
	for id in PLACES:
		if id in ["yard","dock"]:continue
		var d=pos.distance_to(PLACES[id])
		if d<best or (id=="park" and d<4.12):
			best=d
			focus_id=id
	if s.inside:
		if s.gym and pos.distance_to(fest.props.gym.position)<1.6: focus_id="workout"
		if s.hi_fi and pos.distance_to(fest.props.stereo.position.slide(Vector3.UP))<1.87: focus_id="listen"
	for id in fest.D.SITES:
		if pos.distance_to(fest.D.SITES[id])<2.72: focus_id=id
	var interact=adv.nearby(pos)
	if interact!="" and (focus_id=="" or interact=="ferry"): focus_id=interact
	if s.task=="relay" and pos.distance_to(fest.destination())<=4.2: focus_id="handoff"
	if s.cart and pos.distance_to(city.cart.position)<2.72:
		focus_id="business"
	if focus_id=="gather":best=pos.distance_to(adv.art.pickups[adv.pick].position)
	if focus_id in ["","gather"] and not s.inside:
		for p in folks.people:
			var d=pos.distance_to(p.node.position)
			if d<best:
				best=d
				friend=p.id
				focus_id=["cafe","pier","market"][friend] if friend<3 else "talk"

func objective():
	if s.inside: return "exit"
	if s.isle:return "expedition"
	if s.task!="": return "task"
	if s.guided and s.target=="" and s.race==0 and s.job==0: return "expedition"
	return story.objective(s)

func goal_point():
	var id=objective()
	if id=="expedition":
		if coach.active(self) and coach.point!=null:return coach.point
		return adv.guide()
	if id=="task": return fest.pinned()
	if id=="gate": return story.checkpoint(s)
	if id=="car": return car.position
	return PLACES.get(id,fest.D.SITES.get(id,Vector3.ZERO))

func _physics_process(dt):
	if mode=="evening":
		dusk.tick(dt)
		return
	if mode=="event":
		fest.update(dt)
		return
	if mode!="play":
		if not playing:
			fest.props.tick(dt,false)
			camera.cinematic(total)
			city.lighting(16.9,dt)
			folks.tick(dt,player.position,car,city.is_night,city.cross_phase)
		return
	life.advance(dt/[50.,100.,25.][s.rules[6]])
	if car.driving:
		car.tick(dt,s,city.is_night)
		s.km+=car.distance*.001
	else:
		player.tick(dt,camera.yaw,s)
	if player.position.y< -4.:
		player.position=Vector3(-150,.05,2.8) if s.inside else Vector3(-8.85,.04,18.8)
		player.velocity=Vector3.ZERO
	folks.tick(dt,here(),car,city.is_night,city.cross_phase)
	city.lighting(s.hour,dt)
	weather.tick(s,here(),city)
	var event=story.trial_update(life,car,dt)
	if event=="gate":
		audio.play("coin",.8+s.race*.081)
	elif event=="win":
		audio.play("coin")
		toast(t("Quay Run • %.1f s   /   Best %.1f s","מרוץ הרציף • %.1f שנ׳   /   שיא %.1f שנ׳")%[s.time,s.best])
		save()
	elif event=="fail":
		toast(t("Time up • Try again at Spark","הזמן נגמר • אפשר לנסות שוב במוסך"))
	city.gate.visible=s.race>0 and not s.inside
	if s.race:
		city.gate.position=story.checkpoint(s)
		city.gate.rotation.y=PI/2 if s.race%2==0 else 0.
	for device in Input.get_connected_joypads():
		var axes=Vector2(Input.get_joy_axis(device,JOY_AXIS_RIGHT_X),Input.get_joy_axis(device,JOY_AXIS_RIGHT_Y))
		if axes.length()>.2:camera.look(axes*dt*920.,input.cfg.look)
	if input.cfg.assist and not car.driving and camera.manual< -1. and player.velocity.length_squared()>1.:
		camera.tilt=lerpf(camera.tilt,-.17,1.-exp(-dt*2.))
	camera.follow(dt,player,car,s.inside)
	coach.tick(self)
	adv.tick(dt)
	fest.roam(dt)
	if mode!="play": return
	nearby()
	timer+=dt
	if timer>40.: save()
	if s.day!=last_day:
		last_day=s.day
		toast(t("Day %d  •  Rent $%d   /   Sales $%d","יום %d  •  שכירות $%d   /   מכירות $%d")%[s.day,s.last_rent,s.last_income])

func _process(dt):
	scaling.tick()
	monitor.tick(self,dt)
	if web.WEB: web.tick(dt)
	total+=dt
	anim+=dt
	notice_time=maxf(0.,notice_time-dt)
	if fest.studio.visible: fest.studio.update_view(self,dt)
	dusk.music.tick(dt,mode=="evening",dusk.kind,dusk.sand.drawing,dusk.freeze)
	var sailing=mode=="event" and fest.id=="boat"
	audio.mix(dt,sailing or (car.driving and mode=="play"),fest.speed if sailing else car.speed,s.inside,not playing,weather.rainfall if playing else 0.,smoothstep(72.,92.,here().x),playing and s.inside and fest.music_time>0.,dusk.music.mix_level)
	dusk.home_song(dt,playing and s.inside and fest.music_time>0. and mode=="play")
	hud.queue_redraw()

func transfer_save(exporting):
	if web.WEB or file_dialog_open or (exporting and not playing): return
	var title=t("Export save","ייצוא שמירה") if exporting else t("Import save","ייבוא שמירה")
	var kind=DisplayServer.FILE_DIALOG_MODE_SAVE_FILE if exporting else DisplayServer.FILE_DIALOG_MODE_OPEN_FILE
	var name_hint="Freedom-City-"+str(int(Time.get_unix_time_from_system()))+".json" if exporting else ""
	file_dialog_open=true
	var err=DisplayServer.file_dialog_show(title,"",name_hint,false,kind,PackedStringArray(["*.json;Freedom City"]),transfer_selected.bind(exporting))
	if err!=OK:
		file_dialog_open=false
		toast(t("Could not open file picker","לא ניתן לפתוח את חלון הקבצים"))

func transfer_selected(ok,paths,_filter,exporting):
	file_dialog_open=false
	if not ok or paths.is_empty(): return
	var path=str(paths[0])
	if exporting:
		if path.get_extension()=="": path+=".json"
		if FileAccess.file_exists(path):
			toast(t("Choose a new name. Existing file kept.","בחרו שם אחר. הקובץ הקיים נשמר."))
			return
		if not save(): return
		toast(t("Save exported","השמירה יוצאה") if disk.export_copy(path) else t("Export failed","הייצוא נכשל"))
		return
	var slot=disk.import_save(disk.parse(path))
	if slot>0:
		show_menu("load")
		toast(t("Imported to slot %d","השמירה יובאה למקום %d")%slot)
	elif slot==0: toast(t("No free slots. Existing saves kept.","אין מקום פנוי. השמירות הקיימות נשמרו."))
	elif slot==-1: toast(t("Invalid or damaged save","קובץ שמירה פגום או לא מתאים"))
	else: toast(t("Import failed","הייבוא נכשל"))

func choose(id):
	if id in ["import_file","export_file"]:
		transfer_save(id=="export_file")
		return
	if id=="dusk" or mode=="evening":
		dusk.action(id)
		return
	audio.play("select")
	if adv.action(id):return
	if fest.action(id): return
	if id.begins_with("load_"):
		load_game(int(id.right(1)))
	elif id.begins_with("save_"):
		if save(int(id.right(1)),true): show_menu("play")
	elif id.begins_with("nav_"):
		if s.task!="" or s.isle:
			toast(t("Active route • Cancel in the bag to change destination","מסלול פעיל • לשינוי היעד אפשר לבטל את המסלול בתיק"))
			return
		s.target=id.trim_prefix("nav_")
		show_menu("play")
	elif id.begins_with("bind_"):
		waiting=id.trim_prefix("bind_")
	elif id.begins_with("set_"):
		menus.change(id.trim_prefix("set_"))
	else:
		match id:
			"lesson": coach.toggle(self)
			"new":
				if slots.has(0): show_menu("confirm")
				else: new_game()
			"start": new_game()
			"quit":
				if web.api:
					if not playing or save(): web.api.quit()
				else: close_game()
			"title":
				if save(): show_menu("title")
			"back": back()
			"play","settings","video","sound","bindings","map","bag","load","save","lives","assets","business": show_menu(id)
			_: activity(id)

func activity(id):
	var msg=""
	if id.begins_with("tone_") and s.job==3:
		var note=int(id.right(1))
		audio.play("select",story.PITCH[note])
		if note!=story.NOTES[s.sequence]:
			s.sequence=0
			toast(t("Try the four notes again","כדאי לנסות שוב את ארבעת הצלילים"))
			return
		s.sequence+=1
		if s.sequence<4:
			save()
			return
		s.sequence=0
		s.job=4
		s.target=""
		s.rep+=3
		s.xp+=45
		life.earn(82)
		city.sync_state(s)
		msg=t("The park is live!   +$82   +45 XP","המופע התחיל בפארק!   +$82   +45 XP")
		id="tuned"
	match id:
		"tuned": pass
		"music_job":
			if s.job!=2: return
			s.job=3
			s.target=""
			msg=t("Take the controller to Tides Park","לקחת את הבקר לגן הפסלים בפארק הגאות")
		"trial":
			if s.task!="":
				toast(t("Finish or cancel the current route first","צריך לסיים או לבטל את המסלול הפעיל"))
				return
			s.race=1
			s.time=0.
			s.target=""
			msg=t("Drive through the first gate to start the clock","חציית השער הראשון ברכב תפעיל את השעון")
		"cancel_trial":
			s.race=0
			msg=t("Quay Run cancelled","מרוץ הרציף בוטל")
		"split","swap":
			snapshot()
			if id=="split":
				if not life.split(): return
			elif not life.swap(): return
			apply_state()
			msg=t("Now playing life %s","משחקים כעת במסלול %s")%life.path
		"lamp":
			s.lamp=(s.lamp+1)%3
			city.sync_state(s)
			msg=t("Lighting changed","התאורה הוחלפה")
		"own":
			if s.owned or not pay(520): return
			s.owned=true
			s.xp+=50
			msg=t("Apartment 22 is yours • Rent free","דירה 22 בבעלותך • אין יותר שכירות")
		"open_cart":
			if s.cart or not pay(life.cart_cost()): return
			s.cart=true
			s.stock=12
			s.xp+=24
			city.sync_state(s)
			msg=t("Quay coffee is open • Manage it from your bag","עגלת הקפה נפתחה • ניהול דרך התיק")
		"order","price","staff","upgrade":
			if not s.cart: return
			match id:
				"order":
					if not pay(40): return
					s.stock+=10
				"price": s.rate=(s.rate+1)%3
				"staff": s.staff=not s.staff
				"upgrade":
					if s.upgrade or not pay(135): return
					s.upgrade=true
			save()
			return
		"accept":
			if s.job!=0: return
			s.job=1
			s.target=""
			msg=t("Parcel collected • Find Eli at the lighthouse","החבילה בתיק • אלי מחכה ליד המגדלור")
		"cash","contact":
			var reward=story.complete(life,id=="contact")
			if reward==0: return
			msg=t("First Light complete     +$%d   +35 XP","אור ראשון הושלם     +$%d   +35 XP")%reward
		"buy":
			if not pay(life.price()): return
			s.snacks+=1
			msg=t("Focaccia added to your bag","פוקצ׳ה נוספה לתיק")
		"eat":
			if not life.eat():
				toast(t("No food needed or available","אין אוכל בתיק או שמד השובע מלא"))
				return
			msg=t("Lunch break   +33 food","הפסקת אוכל   +33 שובע")
		"sleep":
			life.advance(8.)
			s.energy=100.
			s.rested+=1
			msg=t("Eight hours later","כעבור שמונה שעות")
		"work":
			if s.energy<18:
				toast(t("Rest at home first","צריך לנוח בדירה"))
				return
			var amount=38+mini(20,s.desk*3)
			life.advance(2.)
			s.energy-=10.
			s.xp+=9
			s.desk+=1
			life.earn(amount)
			msg=t("Design delivered   +$%d","העיצוב נמסר   +$%d")%amount
		"break":
			life.advance(.75)
			s.energy=minf(100,s.energy+16.)
			s.joy=minf(100,s.joy+12.)
			msg=t("Sea air   +12 joy","אוויר ים   +12 אושר")
		"service":
			if not pay(22): return
			s.fuel=100.
			s.condition=100.
			msg=t("Service complete • Full tank","הטיפול הושלם והמכל מלא")
		_:
			return
	audio.play("coin")
	show_menu("play")
	toast(msg)
	save()

func pay(cost):
	if life.spend(cost): return true
	toast(t("Not enough money","אין מספיק כסף"))
	return false
