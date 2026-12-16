extends RefCounted
# Progress belongs to each life. No input restrictions, timers or tutorial inventory.
const D=preload("res://quay/data.gd")
var origin
var heading
var point
var key=""
var hint=""

func reset(g):
	origin=g.here()
	heading=g.camera.yaw
	point=null

func toggle(g):
	g.s.lesson=0 if g.s.lesson==10 else 10
	if g.s.lesson==0:
		g.s.guided=true
		if g.s.task=="": g.s.target=""
	reset(g)
	g.show_menu("play")
	g.save()

func active(g):
	return g.s.lesson<10 and g.objective()=="expedition" and not g.s.isle and not g.car.driving

func tick(g):
	if not active(g): return
	var s=g.s
	var k=g.input
	var a=g.adv
	var pos=g.here()
	if s.lesson==0 and pos.distance_to(origin)>.9:
		s.lesson=1
		heading=g.camera.yaw
	if s.lesson==1 and absf(angle_difference(g.camera.yaw,heading))>.09: s.lesson=2
	if s.lesson>=2 and s.lesson<6:
		if not s.built and s.supply[0]<2 and not s.supply[3]: s.lesson=2
		elif not s.built and s.supply[1]<1: s.lesson=3
		elif not s.bonds[0] and not s.supply[2]: s.lesson=4
		else:s.lesson=5 if not s.bonds[0] else 6
	if s.lesson in [7,8]:
		if s.built:s.lesson=9
		elif (s.supply[0]<2 and not s.supply[3]) or not s.supply[1]:s.lesson=2
		elif s.supply[3]:s.lesson=8
	point=null
	key=k.key("act")
	match s.lesson:
		0:
			key=" ".join([k.key("forward"),k.key("left"),k.key("back"),k.key("right")])
			hint=g.t("Walk along the street","בואו נלך ברחוב")
		1:
			key=g.t("Mouse","עכבר")
			hint=g.t("Look left or right","הזיזו את העכבר לצדדים")
		2,3,4:
			var kind=s.lesson-2
			hint=[g.t("Pick up wood","אספו עץ"),g.t("Pick up stone","אספו אבן"),g.t("Pick fruit for Pip","קטפו פרי בשביל פיפ")][kind]
			for i in D.NODES.size():
				if D.NODES[i][0]>120:continue
				var p=a.art.pickups[i].position
				if D.NODES[i][2]==kind and i not in s.picked and (point==null or pos.distance_squared_to(p)<pos.distance_squared_to(point)):point=p
		5:
			point=a.art.critters[0].position
			hint=g.t("Give Pip a fruit","תנו פרי לפיפ")
		6:
			key=k.key("bag")
			hint=g.t("Look inside your bag","פתחו את התיק")
		7:
			key=k.key("craft")
			hint=g.t("Make two boards","צרו שני לוחות בסדנה")
		8:
			if pos.distance_to(D.YARD)>3. and a.project<0:
				point=D.YARD
				key=k.key("forward")
				hint=g.t("Explore Sunyard","לכו אל חצר השמש")
			elif a.project<0:
				key=k.key("craft")
				hint=g.t("Choose Pip’s nest","בחרו קן לפיפ")
			else: hint=g.t("Place your nest","הניחו את הקן")
		9:
			key="Esc"
			hint=g.t("Save game • Continue later","שמרו משחק כדי להמשיך אחר כך")

func draw(h):
	var g=h.g
	var rtl=int(h.he)
	h.rect(41,38,518,112,h.SHADE,17)
	var x=104+rtl*390
	var p=Vector2(x,94)
	h.draw_circle(p,45,h.SUN,true,-1,true)
	h.label(key,x,94,24,h.INK,.5,h.bold,79)
	var left=173+rtl*252
	h.label(hint,left,78,26,h.PAPER,rtl,h.bold,366)
	h.label(g.t("First steps   %d / 10    •    F1  Skip","צעדים ראשונים   %d / 10    •    F1 דילוג")%(g.s.lesson+1),left,116,17,h.MINT,rtl,h.bold,362)
	if point!=null:
		var d=point.distance_to(g.here())
		h.pin(point+Vector3.UP*2.55,d,true)
