extends RefCounted
var frames=[]
var interval=0.
var summary=""
func tick(g,dt):
	if not g.input.cfg.detail or g.mode!="play":
		frames.clear()
		interval=0.
		return
	frames.append(dt)
	interval+=dt
	if interval<2.:return
	frames.sort()
	var slow=0.
	var count=maxi(1,ceili(frames.size()*.01))
	for i in count: slow+=frames[-1-i]
	summary="AVG  %.0f    •    1%% LOW  %.0f\n%.2f ms   /   %d draws\n%d objects   /   %d active"%[frames.size()/interval,count/maxf(.001,slow),1000.*interval/frames.size(),Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME),Performance.get_monitor(Performance.RENDER_TOTAL_OBJECTS_IN_FRAME),Performance.get_monitor(Performance.PHYSICS_3D_ACTIVE_OBJECTS)]
	frames.clear()
	interval=0.

func draw(h):
	h.rect(h.w-311,199,267,108,h.SHADE,12)
	if not summary: h.label(h.t("Measuring…","מדידה…"),h.w-175,248,19,h.MINT,.5,h.bold,228)
	var i=0
	for line in summary.split("\n"):
		h.label(line,h.w-66,222+i*30,18,h.MINT,1,h.bold,228)
		i+=1
