extends RefCounted

func start(g,id):
	g.choose("festival")
	g.choose("event_"+id)
	g.choose("begin")

func run(q,g):
	var f=g.fest
	f.rng.seed=817
	await q.wait_ticks(6)
	var cfg=ConfigFile.new()
	cfg.set_value("keys","act",KEY_J)
	var legacy_keys=preload("res://core/controls.gd").new()
	legacy_keys.path=g.disk.folder+"legacy_keys.cfg"
	cfg.save(legacy_keys.path)
	legacy_keys.load_options()
	q.check(legacy_keys.keys.act==KEY_J and legacy_keys.keys.festival==KEY_K,"legacy J remap preserved")
	g.input.apply_keys()
	var old=q.output+"/legacy.json"
	if FileAccess.file_exists(old):
		var data=g.disk.parse(old)
		q.check(data!=null and data.paths.A.cash==199 and data.paths.B.cash==114 and data.paths.B.stamps==0,"migrate both v1 branches")
		if data!=null:
			q.check(g.disk.write(3,data) and g.disk.read(3).paths.B.records.size()==9,"v1 to v2 round trip")
	g.new_game()
	var malformed=g.s.duplicate(true)
	malformed.task="cab"
	malformed.leg=4
	q.check(not f.D.valid(malformed),"reject bad route index")
	await q.wait_ticks(4)
	q.tap(KEY_J)
	q.check(g.mode=="festival","J opens activity board")
	await q.shot("board")
	if q.images:
		q.tap(KEY_LEFT)
		q.tap(KEY_ENTER)
		q.check(g.mode=="detail" and f.selected_event=="hoop","Hebrew grid keyboard navigation")
		await q.shot("hoop_intro")
		q.tap(KEY_ESCAPE)
		await q.wait_ticks(3)
	g.choose("motor")
	q.check(g.s.cash==86 and g.s.engine_level==0,"upgrade cannot overdraw")
	g.choose("claim")
	q.check(not g.s.festival_claimed,"prize requires 9 stamps")
	g.show_menu("play")
	for key in f.D.SITES:
		q.move_to(f.D.SITES[key])
		q.tap(KEY_E)
		q.check(g.mode==("festival" if key=="festival" else "detail"),key+" walk-up")
		g.show_menu("play")
	g.choose("event_boat")
	g.choose("nav_boat")
	q.check(g.goal_point()==f.D.SITES.boat and g.save() and g.load_game(0) and g.s.target=="boat","navigate to marina after reload")
	q.move_to(Vector3(-8.85,0,18.8))
	start(g,"hoop")
	q.tap(KEY_F3)
	q.check(not g.input.cfg.show_fps,"toggle FPS inside a round")
	q.tap(KEY_F3)
	q.tap(KEY_ESCAPE)
	var before=f.time
	await q.wait_ticks(4)
	q.check(g.mode=="event_pause" and before==f.time,"freeze on pause")
	q.tap(KEY_ESCAPE)
	await q.wait_ticks(9)
	await q.shot("hoop")
	for i in 5:
		f.meter=f.center if i!=1 else 1.
		q.tap(KEY_SPACE)
		f.meter=f.center
		q.tap(KEY_SPACE)
		for tick in 132:
			if f.phase!=2 or g.mode!="event": break
			await q.wait_ticks(1)
	q.check(g.mode=="score" and f.hit==4 and g.s.cash==158 and g.s.records[1]==4,"4 baskets, one miss, correct first payout")
	await q.shot("score")
	start(g,"fish")
	f.meter=f.center
	q.tap(KEY_SPACE)
	for i in 421:
		if g.mode!="event": break
		if f.meter<f.center: Input.action_press("jump")
		else: Input.action_release("jump")
		if i==94: await q.shot("fish")
		await q.wait_ticks(1)
	Input.action_release("jump")
	q.check(g.mode=="score" and g.s.fishbook>0 and g.s.fish_value>0,"hold and release to land fish")
	var balance=g.s.cash+g.s.fish_value
	g.show_menu("play")
	q.move_to(g.PLACES.market)
	q.tap(KEY_E)
	g.menus.build()
	q.check(g.menus.options.any(func(row): return row[0]=="sell_catch"),"market has sale")
	g.choose("sell_catch")
	g.choose("sell_catch")
	q.check(g.s.cash==balance and g.s.fish_value==0,"cannot sell catch twice")
	start(g,"brew")
	await q.shot("brew")
	for i in 5:
		for n in f.recipe.duplicate(): q.tap(KEY_1+n)
		await q.wait_ticks(49)
	q.check(g.mode=="score" and f.hit==5 and f.streak==5,"five customer streak")
	start(g,"power")
	await q.shot("grid")
	q.check(f.lit!=65535,"grid scrambled")
	for i in 16:
		if g.mode!="event": break
		for j in 4:
			if f.cursor%4!=i%4: q.tap(KEY_RIGHT)
			if f.cursor/4!=i/4: q.tap(KEY_DOWN)
		for j in 3:
			if f.tiles[i]==f.solved[i] or g.mode!="event": break
			q.tap(KEY_SPACE)
	q.check(g.mode=="score" and f.lit==65535,"powered every lamp via keys")
	for route in 3:
		start(g,"boat")
		Input.action_press("forward")
		Input.action_press("sprint")
		await q.wait_ticks(38)
		Input.action_release("forward")
		Input.action_release("sprint")
		q.check(f.speed>6 and f.boost<1. and f.props.boat.position.z<7.,"speedboat throttle and boost")
		if not route: await q.shot("race")
		for tick in 4802:
			if g.mode!="event": break
			var v=f.course[f.stage]-f.props.boat.position
			var turn=wrapf(atan2(-v.x,-v.z)-f.angle,-PI,PI)
			f.time+=1./60.
			f.pilot(1. if absf(turn)<.7 else 0.,clampf(turn*2.5,-1.,1.),false,1./60.)
		q.check(g.mode=="score" and f.stage==8 and f.last.won,"course %d through eight rings in %.1fs"%[route,f.time])
	start(g,"boat")
	f.time=79.99
	balance=g.s.cash
	await q.wait_ticks(3)
	q.check(g.mode=="score" and not f.last.won and balance==g.s.cash,"boat timeout")
	start(g,"power")
	q.tap(KEY_ESCAPE)
	g.choose("leave_event")
	q.check(g.mode=="festival" and g.player.visible and g.car.visible and g.folks.visible,"abandon restores district")
	start(g,"cab")
	q.move_to(g.car.position+Vector3(2,0,0))
	q.tap(KEY_F)
	q.check(g.car.driving and g.objective()=="task","taxi boarding")
	g.car.position=f.destination()
	await q.wait_ticks(4)
	q.check(g.s.leg==1 and g.load_game(0) and g.s.leg==1 and g.car.driving,"autosave and reload with passenger")
	await q.wait_ticks(4)
	await q.shot("taxi")
	g.car.position=f.destination()
	await q.wait_ticks(3)
	q.check(g.mode=="score" and f.last.amount==94+120 and g.s.daily==f.D.specials(1),"taxi tips plus daily three-activity bonus")
	start(g,"cab")
	g.car.position=f.destination()
	await q.wait_ticks(3)
	g.car.position=f.destination()
	await q.wait_ticks(3)
	q.check(g.mode=="score" and f.last.amount==74,"no repeat stamp or daily payment")
	g.choose("play")
	q.tap(KEY_F)
	q.check(not g.car.driving,"taxi exit")
	start(g,"relay")
	q.move_to(f.destination())
	q.tap(KEY_E)
	q.check(g.s.leg==1 and g.load_game(0) and g.s.leg==1,"resume parcel route")
	await q.wait_ticks(3)
	await q.shot("delivery")
	for i in 2:
		q.move_to(f.destination())
		q.tap(KEY_E)
	q.check(g.mode=="score" and f.last.id=="relay" and f.last.amount==130,"all three deliveries")
	start(g,"run")
	for i in 9:
		q.move_to(f.destination())
		await q.wait_ticks(3)
		if i in [2,5]:
			q.check(g.s.leg==i,"raised ring needs jump")
			Input.action_press("jump")
			await q.wait_ticks(9)
			Input.action_release("jump")
		q.check(g.s.leg==i+1 or (i==8 and g.mode=="score"),"park ring %d"%(i+1))
	q.check(g.mode=="score" and f.last.id=="run","finish park circuit")
	start(g,"hunt")
	await q.shot("hunt")
	g.choose("cancel_task")
	q.check(g.s.task=="","route cancelled")
	start(g,"hunt")
	for i in 8:
		if g.s.task!="hunt": break
		q.move_to(f.destination())
		await q.wait_ticks(4)
	q.check(g.s.tokens==255 and g.s.stamps==511 and g.s.task=="","all 8 collectibles and 9 stamps")
	g.choose("festival")
	await q.shot("full_pass")
	g.choose("club")
	balance=g.s.cash
	g.choose("claim")
	g.choose("claim")
	q.check(g.s.cash==balance+400 and g.s.wing and g.s.festival_claimed,"one-time championship prize")
	g.choose("tune")
	await q.shot("tune")
	g.choose("paintshop")
	await q.shot("paint")
	if q.images: q.check(f.studio.hue==1 and g.s.paint_id==0,"preview before purchase")
	g.choose("coat_1")
	q.check(g.mode=="tune" and g.s.paint_id==1,"buy preview and return to workshop")
	g.choose("play")
	q.check(not f.studio.visible and g.camera.position.x> -110,"leave showroom")
	for key in ["grip","motor","motor","reel","gym","hi_fi"]: g.choose(key)
	q.check(g.s.paint_id==1 and g.s.grip and g.s.engine_level==2 and g.s.reel and g.s.gym and g.s.hi_fi,"all upgrades purchased")
	q.check(g.load_game(0) and g.s.stamps==511 and g.s.engine_level==2 and g.s.gym and g.s.fishbook>0,"persist upgrades and collections")
	q.check(f.props.trophies.all(func(p): return p.visible) and f.props.gym.visible and f.props.champion.visible,"apartment trophy shelf and gym")
	q.move_to(g.PLACES.home)
	q.tap(KEY_E)
	await q.wait_ticks(4)
	q.move_to(Vector3(-150,0,.24),PI/2)
	await q.wait_ticks(10)
	await q.shot("apartment")
	q.move_to(f.props.gym.position)
	var xp=g.s.xp
	q.tap(KEY_E)
	q.move_to(Vector3(-145.58,0,.93))
	var energy=g.s.energy
	q.tap(KEY_E)
	await q.wait_ticks(4)
	q.check(g.audio.music.pitch_scale<.9,"stereo changes playback")
	q.check(g.s.inside and g.s.xp==xp+8 and g.s.energy>energy,"home exercise and music")
	g.choose("split")
	g.choose("coat_4")
	g.choose("swap")
	q.check(g.s.paint_id==1 and g.life.paths.B.paint_id==4,"branch-specific customisation")
	g.input.cfg.he=false
	g.choose("festival")
	await q.shot("board_en")
	var yesterday=f.D.specials(g.s.day)
	g.life.advance(24.)
	q.check(g.s.daily==0 and yesterday!=f.D.specials(g.s.day),"new day rotates daily challenges")
	g.new_game()
	start(g,"run")
	q.move_to(f.destination())
	await q.wait_ticks(4)
	Input.action_press("sprint")
	for tick in 2800:
		if g.mode!="play": break
		var v=f.destination()-g.player.position
		g.camera.yaw=atan2(-v.x,-v.z)
		Input.action_press("forward")
		if f.jump_ring() and v.length()<3.25 and g.player.is_on_floor():
			Input.action_press("jump")
		else: Input.action_release("jump")
		await q.wait_ticks(1)
	Input.action_release("jump")
	Input.action_release("forward")
	Input.action_release("sprint")
	q.record("Sprint finished at "+str(g.player.position))
	q.check(g.mode=="score" and f.last.id=="run" and f.last.won,"continuous sprint and jump between all rings")
