extends Node
var game
var passed=0
var failed=0
var images=false
var output=""
var events=[]
var capture
var audio_peak=0.

func check(ok,what):
	if ok: passed+=1
	else: failed+=1
	record(("PASS " if ok else "FAIL ")+what)

func record(msg):
	print(msg)
	events.append(msg)

func wait_ticks(n=3):
	for i in n:
		await get_tree().physics_frame

func tap(code):
	var key=InputEventKey.new()
	key.keycode=code
	key.physical_keycode=code
	key.pressed=true
	game._input(key)

func shot(id):
	if not images: return
	game.notice_time=0.
	game.anim=1.
	for i in 4: await RenderingServer.frame_post_draw
	var img=get_viewport().get_texture().get_image()
	check(img.save_png(output+"/"+id+".png")==OK,"capture "+id)

func move_to(p,yaw=0.):
	game.player.position=p+Vector3.UP*.026
	game.player.velocity=Vector3.ZERO
	game.player.person.rotation.y=yaw
	game.camera.reset(yaw)
	game.nearby()

func run(g):
	game=g
	var args=OS.get_cmdline_user_args()
	images=DisplayServer.get_name()!="headless" and args.has("--shots")
	output=ProjectSettings.globalize_path("res://../qa")
	for arg in args:
		if arg.begins_with("--out="): output=arg.substr(6)
	record("Freedom City / "+Engine.get_version_info().string+" / "+DisplayServer.get_name())
	if DisplayServer.get_name()=="headless": Engine.max_fps=0
	if args.has("--listen"):
		await preload("res://qa/listen.gd").new().run(self,g)
		await finish()
		return
	if args.has("--welcome"):
		await preload("res://qa/welcome.gd").new().run(self,g)
		await finish()
		return
	if args.has("--tour"):
		await preload("res://qa/tour.gd").new().run(self,g,args)
		return
	if args.has("--adventure"):
		var expedition=preload("res://qa/adventure.gd").new()
		await expedition.run(self,g)
		await finish()
		return
	if args.has("--evening"):
		var evening=preload("res://qa/evening.gd").new()
		await evening.run(self,g)
		await finish()
		return
	if args.has("--festival"):
		var tests=preload("res://qa/festival.gd").new()
		await tests.run(self,g)
		await finish()
		return
	if args.has("--roadtest"):
		await road_test()
		return
	if args.has("--perf"):
		await benchmark()
		return
	if args.has("--fps-check"):
		await check_fps()
		return
	capture=AudioEffectCapture.new()
	capture.buffer_length=.6
	AudioServer.add_bus_effect(0,capture)
	g.slots.clear()
	await wait_ticks(8)
	check(g.mode=="title" and g.menus!=null,"boot")
	var traffic=g.folks.cars[0]
	traffic.s=56.5
	for i in 44: g.folks.tick(1./60.,g.player.position,g.car,false,0)
	check(traffic.speed==0 and traffic.s<58.01,"traffic stops at red")
	for i in 48: g.folks.tick(1./60.,g.player.position,g.car,false,2)
	check(traffic.speed>6. and traffic.s>58.,"traffic resumes on green")
	await shot("title")
	if images:
		tap(KEY_DOWN)
		tap(KEY_DOWN)
		tap(KEY_ENTER)
		check(g.mode=="settings","keyboard menu selection")
	else: g.choose("settings")
	g.choose("set_he")
	check(not g.input.cfg.he,"English switch")
	g.choose("bindings")
	g.choose("bind_act")
	tap(KEY_G)
	check(g.input.keys.act==KEY_G,"physical rebind")
	g.choose("set_defaults")
	g.back()
	await shot("settings_en")
	g.choose("set_he")
	g.back()
	g.new_game()
	await wait_ticks(6)
	check(g.playing and g.mode=="play" and g.s.cash==86,"new game")
	await shot("street")
	var cap=Engine.max_fps
	tap(KEY_F3)
	check(not g.input.cfg.show_fps and Engine.max_fps==cap,"F3 hides FPS without changing frame cap")
	g.show_menu("video")
	g.choose("set_show_fps")
	check(g.input.cfg.show_fps and Engine.max_fps==cap,"graphics menu restores FPS")
	g.show_menu("play")
	var initial=g.player.position
	Input.action_press("forward")
	await wait_ticks(30)
	Input.action_release("forward")
	await wait_ticks(12)
	check(g.player.position.z<initial.z-1.3,"third person movement")
	Input.action_press("jump")
	await wait_ticks(10)
	Input.action_release("jump")
	check(g.player.position.y>.4,"jump")
	await wait_ticks(36)
	Input.action_press("crouch")
	await wait_ticks(16)
	Input.action_release("crouch")
	check(g.player.person.lower>.8,"crouch animation")
	move_to(Vector3(-9,0,21))
	Input.action_press("left")
	await wait_ticks(64)
	Input.action_release("left")
	check(g.player.position.x> -12. and g.player.position.x< -11.1,"wall collision")
	g.camera.reset(-PI/2)
	await wait_ticks(4)
	check(g.camera.actual<1.25 and g.camera.position.x> -12,"camera shortened at wall")
	tap(KEY_C)
	await wait_ticks()
	check(g.camera.first and not g.player.person.visible,"first person camera")
	tap(KEY_C)
	tap(KEY_E)
	await wait_ticks()
	check(g.s.inside and g.player.position.x< -140,"enter apartment")
	await shot("apartment")
	move_to(g.PLACES.desk+Vector3(.0,0,.52))
	tap(KEY_E)
	check(g.mode=="desk","desk prompt")
	g.choose("work")
	check(g.s.cash==124 and g.s.xp==9,"freelance pay")
	move_to(g.PLACES.bed+Vector3(0,0,1.2))
	tap(KEY_E)
	g.choose("sleep")
	check(g.s.day==2 and g.s.energy==100 and g.s.cash==112,"rest, day rollover, rent")
	move_to(g.PLACES.exit)
	tap(KEY_E)
	await wait_ticks()
	check(not g.s.inside and g.player.position.x> -11,"exit apartment")
	g.s.hour=21.3
	await wait_ticks()
	check(g.city.is_night and g.city.lights[0].visible,"night lights")
	move_to(Vector3(-4,0,20))
	await shot("night")
	g.s.hour=15.8
	var npc=g.folks.people[4]
	var prev=npc.node.position
	npc.wait=0
	await wait_ticks(28)
	check(npc.node.position.distance_to(prev)>.1,"walking resident")
	move_to(npc.node.position+Vector3.RIGHT)
	tap(KEY_E)
	check(g.mode=="talk" and g.s.met.size()==1,"meet and remember")
	g.back()
	move_to(Vector3(-8.7,0,-15),PI/2)
	await wait_ticks()
	await shot("sol")
	tap(KEY_E)
	check(g.mode=="cafe","shop interaction")
	await shot("cafe")
	var money=g.s.cash
	g.s.cash=1
	g.choose("buy")
	check(g.s.cash==1 and g.s.snacks==1,"reject insufficient funds")
	g.s.cash=money
	var price=g.life.price()
	g.choose("buy")
	check(g.s.cash==money-price and g.s.snacks==2,"purchase and balance")
	tap(KEY_E)
	g.choose("accept")
	check(g.s.job==1 and g.objective()=="pier","delivery start")
	g.timer=39.99
	await wait_ticks(3)
	check(g.timer<1. and g.disk.read(0).paths.A.job==1,"timed autosave")
	g.show_menu("pause")
	g.show_menu("save")
	g.choose("save_2")
	g.show_menu("load")
	g.choose("load_2")
	check(g.mode=="play" and g.s.job==1,"save and load menu roundtrip")
	tap(KEY_M)
	check(g.mode=="map","map toggle")
	await shot("map")
	tap(KEY_M)
	g.save(1)
	g.s.cash=0
	check(g.load_game(1) and g.s.cash==money-price and g.s.job==1,"manual save, mission restored")
	g.save(1)
	var f=FileAccess.open(g.disk.file(1),FileAccess.WRITE)
	f.store_string("broken")
	f.close()
	check(g.load_game(1) and g.disk.recovered and g.s.job==1,"corrupt primary backup")
	var broken=FileAccess.open(g.disk.file(3),FileAccess.WRITE)
	broken.store_string("[]")
	broken.close()
	check(g.disk.parse(g.disk.file(3))==null,"reject invalid JSON schema")
	move_to(Vector3(-6.2,0,11.9))
	tap(KEY_F)
	check(g.car.driving and not g.player.visible,"enter car")
	await wait_ticks()
	var z=g.car.position.z
	Input.action_press("forward")
	await wait_ticks(69)
	check(g.car.speed>6 and g.car.position.z<z-3 and g.s.fuel<78,"drive, fuel")
	tap(KEY_F)
	check(g.car.driving,"prevent fast exit")
	await shot("drive")
	Input.action_press("right")
	await wait_ticks(18)
	Input.action_release("right")
	Input.action_release("forward")
	check(g.car.rotation.y<-.06,"steering")
	Input.action_press("jump")
	await wait_ticks(60)
	Input.action_release("jump")
	check(abs(g.car.speed)<.1,"handbrake")
	g.car.position=Vector3(-10.82,0,20)
	g.car.rotation.y=0.
	await wait_ticks(2)
	tap(KEY_F)
	check(not g.car.driving and g.player.position.x>g.car.position.x,"alternate exit at wall")
	move_to(Vector3(85,0,-52),-1.25)
	await wait_ticks()
	await shot("light")
	tap(KEY_E)
	var before=g.s.cash
	check(g.mode=="pier","recipient available")
	g.choose("cash")
	check(g.s.job==2 and g.s.cash==before+96 and g.s.xp==44,"delivery completed, paid")
	var other=preload("res://core/life.gd").new()
	other.data.job=1
	check(g.story.complete(other,true)==64 and other.data.rep==4 and other.cart_cost()<g.life.cart_cost(),"contacts reward discounts business")
	g.choose("cash")
	check(g.s.cash==before+96,"no second payout")
	tap(KEY_ESCAPE)
	var paused=g.s.hour
	await wait_ticks(6)
	check(g.mode=="pause" and g.s.hour==paused,"pause clock")
	tap(KEY_ESCAPE)
	tap(KEY_TAB)
	await shot("bag")
	check(g.mode=="bag","inventory")
	var snacks=g.s.snacks
	g.choose("eat")
	check(g.s.snacks==snacks-1 and g.s.food>50,"consume inventory item")
	g.back()
	check(g.audio.music.playing and g.audio.engine.playing and g.audio.streams.music.data.size()>1000,"audio streams running")
	check(g.save() and g.disk.read(0)!=null,"autosave slot")
	# Compare a cart owner to the original employee. Persist both together.
	var equity=g.s.cash
	tap(KEY_P)
	g.choose("split")
	check(g.life.path=="B" and g.s.cash==equity,"copy point to B")
	g.choose("open_cart")
	var after_cost=g.s.cash
	check(g.s.cart and g.city.cart.visible and after_cost<equity and g.s.stock==12,"open cart")
	g.choose("price")
	check(g.s.rate==2,"set price")
	g.choose("staff")
	var wanted=g.life.demand()
	g.life.advance(24)
	check(g.s.stock==12-mini(12,wanted) and g.s.sales>0 and g.s.last_income==mini(12,wanted)*15-12,"daily trading, wages and stock")
	g.choose("order")
	check(g.s.stock>=10,"restock")
	tap(KEY_P)
	await shot("parallel")
	g.choose("swap")
	check(g.s.cash==equity and not g.s.cart and not g.city.cart.visible,"A isolated from B")
	g.save(2)
	check(g.load_game(2) and g.life.path=="A","restore parallel save")
	g.choose("swap")
	check(g.life.path=="B" and g.s.staff and g.s.stock>=10,"B survives reload")
	g.life.advance(120.)
	check(g.s.last_income<0 and g.save(),"save day with negative trade balance")
	g.choose("swap")
	g.s.cash=600
	g.choose("own")
	g.life.advance(24.)
	check(g.s.owned and g.s.cash==80 and g.s.last_rent==0,"property purchase stops rent")
	g.choose("lamp")
	check(g.s.lamp==1,"apartment lighting")
	g.choose("swap")
	g.show_menu("business")
	await shot("business")
	g.back()
	g.back()
	g.choose("swap")
	check(g.mode=="play","return from business menus")
	move_to(g.PLACES.park+Vector3(0,0,2.4))
	g.s.energy=50.
	g.choose("break")
	check(g.s.energy>60.,"park rest")
	g.s.hour=16.3
	move_to(g.PLACES.market,-.0)
	await wait_ticks()
	tap(KEY_E)
	check(g.mode=="market","market reachable")
	g.choose("music_job")
	check(g.s.job==3 and g.objective()=="park","soundcheck accepted")
	move_to(Vector3(28,0,-25.7))
	await wait_ticks(3)
	tap(KEY_E)
	check(g.mode=="park","sculpture prompt")
	g.choose("tone_2")
	check(g.s.sequence==0,"wrong motif resets")
	g.choose("tone_0")
	check(g.s.sequence==1 and g.save(1),"persist partial motif")
	await shot("music")
	for n in [2,1,0]:
		g.choose("tone_"+str(n))
	check(g.s.job==4 and g.city.stage_light.visible and g.s.cash==162,"soundcheck payoff")
	move_to(g.PLACES.garage)
	tap(KEY_E)
	check(g.mode=="garage","garage reachable")
	g.choose("trial")
	check(g.s.race==1 and g.objective()=="gate","trial offered")
	g.car.position=Vector3(-70,0,-26)
	move_to(Vector3(-68,0,-26))
	tap(KEY_F)
	Input.action_press("forward")
	await wait_ticks(30)
	Input.action_release("forward")
	await wait_ticks(7)
	check(g.s.race==2 and g.s.time>0.,"first gate by driving")
	await shot("trial")
	g.s.time=54.99
	await wait_ticks(2)
	check(g.s.race==0 and g.s.best==0.,"trial timeout")
	g.choose("trial")
	g.car.stop()
	for p in g.story.GATES:
		g.car.position=p
		await wait_ticks(2)
	check(g.s.race==0 and g.s.best>0. and g.s.cash==252,"all seven gates in order, payout")
	g.car.position=Vector3(0,0,14)
	g.car.rotation.y=0
	g.s.day=1
	g.s.hour=19.6
	await wait_ticks(12)
	check(g.weather.rain.emitting and g.weather.wet>.8,"rain front and wet road")
	await shot("rain")
	g.s.hour=5.8
	await wait_ticks(4)
	check(g.weather.fog>.9 and not g.weather.rain.emitting,"morning mist")
	g.s.hour=14.
	g.s.fuel=0.
	Input.action_press("forward")
	await wait_ticks(38)
	Input.action_release("forward")
	check(g.car.speed>0. and g.car.speed<=3.,"empty tank recovery speed")
	g.car.stop()
	g.choose("service")
	check(g.s.fuel==100 and g.s.condition==100 and g.s.cash==230,"mobile service cost")
	tap(KEY_C)
	check(g.camera.view_mode==1,"wide driving camera")
	tap(KEY_C)
	check(g.camera.view_mode==2,"hood camera")
	g.car.position=Vector3(-8.3,0,18.)
	g.car.rotation.y=PI/2
	g.car.speed=14.
	var before_hit=g.s.condition
	await wait_ticks(17)
	check(g.car.position.x> -10.1 and g.s.condition<before_hit,"vehicle wall contact and damage")
	g.save(1)
	check(g.load_game(1) and g.car.driving,"resume in vehicle")
	g.new_game()
	await wait_ticks(4)
	for code in [KEY_W,KEY_SHIFT]:
		send_key(code,true)
	await wait_ticks(258)
	for code in [KEY_W,KEY_SHIFT]:
		send_key(code,false)
	await wait_ticks(16)
	record("Keyboard route end "+str(g.player.position)+" / "+g.focus_id)
	check(g.player.position.z< -12. and g.player.position.z> -18. and g.focus_id=="cafe","continuous keyboard sprint from spawn to cafe")
	tap(KEY_E)
	g.choose("accept")
	g.input.cfg.he=false
	move_to(Vector3(-5.1,0,-4.1),.26)
	await wait_ticks(5)
	await shot("english")
	g.input.cfg.he=true
	g.show_menu("video")
	g.choose("set_quality")
	check(g.input.cfg.quality==3 and g.get_viewport().msaa_3d==2,"ultra preset")
	g.choose("set_quality")
	check(g.input.cfg.quality==-2 and not g.city.sun.shadow_enabled and g.camera.far==110.,"potato preset")
	g.choose("set_quality")
	check(g.input.cfg.quality==-1 and g.camera.far==164.,"very low preset")
	g.choose("set_quality")
	check(g.input.cfg.quality==0 and not g.city.sun.shadow_enabled,"low preset")
	g.choose("set_quality")
	g.choose("set_quality")
	g.choose("set_scale")
	check(g.get_viewport().scaling_3d_scale==.375,"minimum resolution scale")
	g.menus.change("scale")
	check(g.get_viewport().scaling_3d_scale==.5,"resolution scale")
	g.input.cfg.scale=1.
	g.graphics()
	g.show_menu("sound")
	g.choose("set_effects")
	check(g.input.cfg.effects!=.75,"sound slider")
	g.audio.play("coin")
	if DisplayServer.get_name()!="headless":
		capture.clear_buffer()
		var until=Time.get_ticks_msec()+250
		while Time.get_ticks_msec()<until:
			await get_tree().process_frame
		var samples=capture.get_buffer(capture.get_frames_available())
		for sample in samples: audio_peak=maxf(audio_peak,maxf(absf(sample.x),absf(sample.y)))
		check(audio_peak>.0001,"game audio bus peak %.5f"%audio_peak)
	AudioServer.remove_bus_effect(0,AudioServer.get_bus_effect_count(0)-1)
	await finish()

func check_fps():
	# Run twice against the same isolated QA directory, without --fixed-fps.
	var g=game
	var resume=FileAccess.file_exists(g.input.path)
	g.input.load_options()
	g.graphics()
	g.new_game()
	check(g.input.cfg.show_fps!=resume,"initial FPS preference or saved hidden state")
	if resume:
		await shot("hidden")
		tap(KEY_F3)
		check(g.input.cfg.show_fps,"F3 restores counter after restart")
		await finish()
		return
	for limit in [170,144,120,60,30]:
		Engine.max_fps=limit
		await get_tree().create_timer(2.25).timeout
		var fps=Engine.get_frames_per_second()
		record("Cap %d, engine FPS %d"%[limit,fps])
		check(fps>0 and fps<=limit+3,"live frame rate at cap %d"%limit)
		await shot("fps_%d"%limit)
	tap(KEY_ESCAPE)
	g.choose("settings")
	g.choose("video")
	await shot("graphics")
	g.choose("set_show_fps")
	check(not g.input.cfg.show_fps,"disabled via graphics menu")
	await finish()

func road_test():
	var g=game
	g.new_game()
	g.car.position=Vector3(-71,0,-23)
	move_to(Vector3(-69,0,-23))
	await wait_ticks(3)
	g.choose("trial")
	tap(KEY_F)
	check(g.car.driving,"take wheel")
	var path=[Vector2(-71,-61),Vector2(0,-61),Vector2(0,0),Vector2(71,0),Vector2(71,61),Vector2(0,61),Vector2(0,25)]
	var step=0
	var point=g.s.race
	var start=g.car.position
	# Seek each corner through the actual gas and steering actions. No position,
	# yaw or velocity overrides after setting the initial grid.
	for i in 3540:
		var at=Vector2(g.car.position.x,g.car.position.z)
		if at.distance_to(path[step])<8.65 and step<path.size()-1: step+=1
		var delta=path[step]-at
		var turn=wrapf(atan2(-delta.x,-delta.y)-g.car.rotation.y,-PI,PI)
		var power=clampf(absf(turn)*1.88,0.,1.)
		Input.action_release("left")
		Input.action_release("right")
		Input.action_press("left" if turn>0 else "right",power)
		if g.car.speed<11.6: Input.action_press("forward")
		else: Input.action_release("forward")
		await get_tree().physics_frame
		if point!=g.s.race:
			record("gate %d at %s, %.2f s"%[point,str(at),g.s.time])
			point=g.s.race
		if g.s.race==0: break
	for id in ["forward","left","right"]: Input.action_release(id)
	record("Finish %s, elapsed %.2f, %.3f km, integrity %.1f"%[str(g.car.position),g.s.time,g.s.km,g.s.condition])
	check(g.s.best>0. and g.s.km>.35 and start.distance_to(g.car.position)>30,"complete circuit through controls")
	await finish()

func send_key(code,down):
	var key=InputEventKey.new()
	key.physical_keycode=code
	key.keycode=code
	key.pressed=down
	Input.parse_input_event(key)

func benchmark():
	var g=game
	g.new_game()
	g.input.cfg.sync=false
	g.input.cfg.limit=0
	var potato=OS.get_cmdline_user_args().has("--potato")
	if potato:
		g.input.cfg.quality=-2
		g.input.cfg.shadow=0
		g.input.cfg.scale=.5
	g.graphics()
	g.input.cfg.he=true
	record("GPU "+RenderingServer.get_video_adapter_name())
	for i in 12: await RenderingServer.frame_post_draw
	var view_image=get_viewport().get_texture().get_image()
	var dims=view_image.get_size()
	view_image.save_png(output+"/resolution.png")
	record("Window "+str(DisplayServer.window_get_size())+" | frame pixels "+str(dims)+" | scale "+str(get_viewport().scaling_3d_scale))
	record("Native display "+str(DisplayServer.screen_get_size())+" | refresh "+str(DisplayServer.screen_get_refresh_rate())+" Hz")
	record("Potato • shadows off, VSync off, uncapped, Forward+" if potato else "High, MSAA 2x, medium shadows, VSync off, uncapped, Forward+")
	var csv=PackedStringArray(["scene,frame,ms"])
	var scenes=["walk","drive","night_rain","boat"]
	if OS.get_cmdline_user_args().has("--after-work"):
		g.show_menu("pause")
		g.choose("dusk")
		scenes=["sunset","pond","sand"]
	if OS.get_cmdline_user_args().has("--quay"):
		scenes=["arrival","sunyard","island"]
	for scene in scenes:
		if scene=="arrival":
			move_to(Vector3(-8.85,0,24.58))
			Input.action_press("forward")
		elif scene=="sunyard":
			Input.action_release("forward")
			move_to(Vector3(22,0,40))
			g.choose("piece_0")
		elif scene=="island":
			g.adv.cancel()
			g.s.restored=true
			g.choose("cross")
		elif scene=="sunset":
			g.dusk.select(0)
		elif scene=="pond":
			g.dusk.select(1)
			g.dusk.pond.looping=true
		elif scene=="sand":
			g.dusk.select(2)
			g.dusk.sand.brush=1
			g.dusk.sand.start(Vector2(900,450))
		elif scene=="walk":
			move_to(Vector3(-8.8,0,39))
			Input.action_press("forward")
		elif scene=="drive":
			Input.action_release("forward")
			g.car.position=Vector3(0,0,48)
			move_to(Vector3(-2,0,48))
			g.command("ride")
			Input.action_press("forward")
		elif scene=="boat":
			Input.action_release("forward")
			g.s.hour=16.25
			g.city.lighting(g.s.hour,0.)
			g.weather.tick(g.s,g.here(),g.city)
			g.fest.begin("boat")
			Input.action_press("forward")
		else:
			Input.action_release("forward")
			g.car.stop()
			g.car.position=Vector3(0,0,8)
			g.command("ride")
			move_to(Vector3(-8.8,0,31))
			g.s.hour=19.53
			Input.action_press("forward")
		var warmup=Time.get_ticks_usec()
		while Time.get_ticks_usec()-warmup<1200000:
			await RenderingServer.frame_post_draw
		var frame_ms=[]
		var engine_start=Engine.get_frames_drawn()
		var start=Time.get_ticks_usec()
		var last=start
		while last-start<5000000:
			await RenderingServer.frame_post_draw
			var now=Time.get_ticks_usec()
			var ms=(now-last)*.001
			last=now
			if scene=="sand":
				var a=(now-start)*.000005
				g.dusk.sand.move(Vector2(800,450)+Vector2.from_angle(a)*(100.+7.*a))
			frame_ms.append(ms)
			csv.append("%s,%d,%.3f"%[scene,frame_ms.size(),ms])
		var count=frame_ms.size()
		frame_ms.sort()
		record("Engine drawn delta %d | Engine fps %d | end position %s | draw calls %d"%[Engine.get_frames_drawn()-engine_start,Engine.get_frames_per_second(),str(g.fest.props.boat.position if scene=="boat" else g.here()),int(Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME))])
		record("%s | %d frames | %.3f s | %.2f fps | median %.2f ms | p95 %.2f ms | p99 %.2f ms | max %.2f ms"%[scene,count,(last-start)*.000001,count*1e6/(last-start),frame_ms[count/2],frame_ms[int(count*.95)],frame_ms[int(count*.99)],frame_ms.back()])
	var f=FileAccess.open(output+"/frames.csv",FileAccess.WRITE)
	f.store_string("\n".join(csv))
	f.close()
	f=FileAccess.open(output+"/performance.txt",FileAccess.WRITE)
	f.store_string("\n".join(events))
	f.close()
	g.close_game()

func finish():
	record("RESULT %d passed / %d failed"%[passed,failed])
	var log_file=FileAccess.open(output+("/road_test.txt" if OS.get_cmdline_user_args().has("--roadtest") else "/festival.txt" if OS.get_cmdline_user_args().has("--festival") else "/evening.txt" if OS.get_cmdline_user_args().has("--evening") else "/checks.txt"),FileAccess.WRITE)
	if log_file:
		log_file.store_string("\n".join(events))
		log_file.close()
	game.dusk.music.silence()
	game.audio.silence()
	var end=Time.get_ticks_msec()+180
	while Time.get_ticks_msec()<end:
		OS.delay_msec(7)
		await get_tree().process_frame
	get_tree().quit(0 if failed==0 else 1)
