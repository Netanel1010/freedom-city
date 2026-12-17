extends RefCounted
# Fixed viewpoints and real actions. Input/slots are isolated by the QA entry point.
const STOPS=["walk","collect","pip","build","drive","park","rain","island"]
var report={"format":2,"scenes":[]}
var viewport
var g
var q
var acted=false
var action_ms=0.
var gpu_timing=false

func run(suite,game,args):
	q=suite
	g=game
	var web=g.web.WEB
	var potato=args.has("--potato")
	var renderer=RenderingServer.get_current_rendering_method()
	report["renderer"]=renderer
	report["api"]=RenderingServer.get_current_rendering_driver_name()
	gpu_timing=renderer!="gl_compatibility" and not web
	report["gpu_timing_source"]="viewport timestamp" if gpu_timing else "unavailable on Compatibility"
	viewport=g.get_viewport().get_viewport_rid()
	RenderingServer.viewport_set_measure_render_time(viewport,true)
	g.input.cfg.merge({"quality":-2 if potato else 2,"shadow":0 if potato else 2,"scale":.5 if potato else 1.,"sync":false,"limit":0,"he":false},true)
	g.graphics()
	g.new_game()
	g.s.lesson=10
	await q.wait_ticks(8)
	report.merge({"version":ProjectSettings.get_setting("application/config/version"),"engine":Engine.get_version_info().string,"platform":OS.get_name(),"window":str(g.get_viewport().get_visible_rect().size),"pixels":str(DisplayServer.window_get_size()),"scale":g.input.cfg.scale,"preset":"potato" if potato else "high","nodes":g.get_tree().get_node_count(),"colliders":g.find_children("*","CollisionShape3D",true,false).size()})
	for stop in STOPS:
		setup(stop)
		await q.wait_ticks(3)
		await measure(stop)
	Input.action_release("forward")
	report["actions_ok"]=g.s.gathered==3 and g.s.bonds[0]>0 and g.s.built.size()==1 and g.s.km>0.
	RenderingServer.viewport_set_measure_render_time(viewport,false)
	var text=JSON.stringify(report,"  ")
	if web:
		g.show_menu("pause")
		g.web.api.finishTour(text)
	else:
		var dir=ProjectSettings.globalize_path("user://benchmarks")
		for arg in args:
			if arg.begins_with("--out="): dir=q.output
		DirAccess.make_dir_recursive_absolute(dir)
		var path=dir+"/tour-"+report.preset+"-"+str(int(Time.get_unix_time_from_system()))+".json"
		var f=FileAccess.open(path,FileAccess.WRITE)
		if f:
			f.store_string(text)
			f.close()
			print("TOUR ",path," actions=",report.actions_ok)
		else: push_error("Could not write benchmark")
		g.close_game()

func setup(stop):
	Input.action_release("forward")
	acted=false
	action_ms=0.
	match stop:
		"walk": q.move_to(Vector3(-8.85,0,24.58))
		"collect": q.move_to(Vector3(-8.85,0,16.))
		"pip": q.move_to(Vector3(-9,0,1.25))
		"build":
			q.move_to(Vector3(22,0,39))
			g.choose("craft")
			g.choose("piece_0")
		"drive":
			g.car.position=Vector3(0,0,48)
			q.move_to(Vector3(-2,0,48))
			g.command("ride")
		"park":
			g.car.stop()
			g.car.driving=false
			g.player.enable(true)
			q.move_to(Vector3(28,0,-16))
		"rain":
			g.s.hour=19.8
			g.s.rules[4]=2
			q.move_to(Vector3(89,0,-31),-1.3)
		"island":
			g.s.hour=16.2
			g.s.rules[4]=1
			g.s.restored=true
			g.choose("cross")

func interaction():
	var start=Time.get_ticks_usec()
	g.command("act")
	action_ms=maxf(action_ms,(Time.get_ticks_usec()-start)*.001)

func act(stop):
	if stop in ["walk","drive"]: Input.action_press("forward")
	if stop in ["collect","pip","build"]: interaction()

func measure(stop):
	var start=Time.get_ticks_usec()
	while Time.get_ticks_usec()-start<1000000: await RenderingServer.frame_post_draw
	var frames=PackedFloat64Array()
	var sums={"draws":0.,"objects":0.,"primitives":0.,"physics_ms":0.,"cpu_render_ms":0.,"gpu_render_ms":0.,"active_bodies":0.}
	var gpu_samples=0
	var n=0
	start=Time.get_ticks_usec()
	var prev=start
	var next=start
	var index=1
	while prev-start<4000000:
		await RenderingServer.frame_post_draw
		var now=Time.get_ticks_usec()
		frames.append((now-prev)*.001)
		prev=now
		if not acted:
			act(stop)
			acted=true
		if stop=="collect" and index<=2 and now-start>index*1200000:
			q.move_to(g.adv.art.pickups[index].position)
			interaction()
			index+=1
		if now<next:continue
		next=now+100000
		n+=1
		sums.draws+=Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)
		sums.objects+=Performance.get_monitor(Performance.RENDER_TOTAL_OBJECTS_IN_FRAME)
		sums.primitives+=Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME)
		sums.physics_ms+=Performance.get_monitor(Performance.TIME_PHYSICS_PROCESS)*1000.
		sums.active_bodies+=Performance.get_monitor(Performance.PHYSICS_3D_ACTIVE_OBJECTS)
		sums.cpu_render_ms+=RenderingServer.viewport_get_measured_render_time_cpu(viewport)
		if gpu_timing:
			var gpu=RenderingServer.viewport_get_measured_render_time_gpu(viewport)
			if is_finite(gpu) and gpu>0. and gpu<10000.:
				sums.gpu_render_ms+=gpu
				gpu_samples+=1
	for key in sums:
		var samples=gpu_samples if key=="gpu_render_ms" else n
		sums[key]=snappedf(sums[key]/samples,.001) if samples>0 and (sums[key]>0. or key=="active_bodies") else null
	sums["gpu_samples"]=gpu_samples
	sums["max_interaction_ms"]=action_ms if acted and stop in ["collect","pip","build"] else null
	frames.sort()
	var size=frames.size()
	var count=ceili(size*.01)
	var slow=0.
	for i in count:slow+=frames[-1-i]
	var video=Performance.get_monitor(Performance.RENDER_VIDEO_MEM_USED)
	var memory=Performance.get_monitor(Performance.MEMORY_STATIC)
	sums.merge({"scene":stop,"frames":size,"fps":snappedf(size*1e6/(prev-start),.01),"low_1":snappedf(count*1000./slow,.01),"median_ms":frames[size/2],"p95_ms":frames[int(size*.95)],"p99_ms":frames[int(size*.99)],"max_ms":frames[-1],"video_bytes":video if video>0 else null,"engine_static_bytes":memory if memory>0 else null})
	report.scenes.append(sums)
	print("TOUR ",stop," ",sums.fps," FPS / ",sums.draws," draws")
