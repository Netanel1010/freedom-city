extends RefCounted
var WEB=OS.has_feature("web")
var g
var api
var callbacks=[]
var next=0.
var bench=false

func init(game):
	g=game
	if not WEB: return
	api=JavaScriptBridge.get_interface("Quay")
	if not api: return
	var cfg=g.input.cfg
	cfg.quality=int(api.tier)
	cfg.shadow=0
	cfg.scale=.7 if cfg.quality<1 else .85
	cfg.he=bool(api.he)
	cfg.limit=0
	bench=bool(api.testing)
	callbacks=[JavaScriptBridge.create_callback(send_save),JavaScriptBridge.create_callback(take_save),JavaScriptBridge.create_callback(unlock)]
	api.register(callbacks[0],callbacks[1],callbacks[2])

func start():
	if not api: return
	g.input.cfg.he=bool(api.he)
	g.input.cfg.fullscreen=false
	if not bench:
		if g.slots.has(0): g.load_game(0)
		elif not FileAccess.file_exists(g.disk.file(0)): g.new_game()
	api.ready(OS.is_userfs_persistent())

func unlock(_args):
	if g.mode=="play": g.show_menu("pause")

func send_save(_args):
	if not g.playing:
		api.message("Start or load a game first","יש להתחיל או לטעון משחק")
		return
	if g.save():
		api.download(FileAccess.get_file_as_string(g.disk.file(0)))

func take_save(args):
	var raw=str(args[0])
	if raw.length()>1048576 or g.mode not in ["pause","play","title","load"]:
		api.message("Return to the city or pause first","צריך לחזור לעיר או לתפריט ההשהיה")
		return
	var data=g.disk.decode(raw)
	if data==null:
		api.message("Invalid or damaged save","קובץ שמירה פגום או לא מתאים")
		return
	var slot=0
	for i in [1,2,3]:
		if not FileAccess.file_exists(g.disk.file(i)) and not g.disk.read(i):
			slot=i
			break
	if slot==0:
		api.message("All manual slots are in use. No changes made.","כל השמירות הידניות תפוסות. לא בוצע שינוי.")
		return
	if not g.disk.write(slot,data):
		api.message("Import failed","הייבוא נכשל")
		return
	g.show_menu("load")
	api.message("Imported to slot "+str(slot)+" • Choose Load","יובא למקום "+str(slot)+" • אפשר לטעון אותו")

func tick(dt):
	if not api: return
	next-=dt
	if next>0.: return
	next=.25
	var info={"mode":g.mode,"fps":Engine.get_frames_per_second(),"quality":g.input.cfg.quality}
	if bench:
		info.merge({"pos":g.here(),"car":g.car.position,"drive":g.car.driving,"yaw":g.camera.yaw,"focus":g.focus_id,"state":g.s,"menu":g.hud.buttons.map(func(b): return b[0]),"selected":g.hud.selected,"piece":g.adv.project,"valid":g.adv.allowed,"cell":g.adv.cell,"buttons":g.hud.buttons.map(func(b):return [b[1].get_center().x/g.hud.w,b[1].get_center().y/g.hud.h]),"calls":Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME),"bytes":Performance.get_monitor(Performance.MEMORY_STATIC),"cam":g.camera.position,"viewport":g.get_viewport().size,"active":g.playing,"energy":g.s.energy,"drawn":Engine.get_frames_drawn(),"ms":Time.get_ticks_msec(),"detail":g.input.cfg.detail,"show":g.input.cfg.show_fps,"cap":Engine.max_fps,"scale":g.input.cfg.scale,"first":g.camera.first})
	api.update(JSON.stringify(info))

func input(ev):
	if not api or g.mode!="play": return false
	if ev is InputEventMouseButton and ev.pressed and not bool(api.locked):
		api.lock()
		return true
	return false
