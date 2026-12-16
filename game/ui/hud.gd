extends Control
const PAPER=Color("fff5dd")
const SUN=Color("ffb842")
const MINT=Color("6fe4c3")
const DIM=Color("b5cad0")
const INK=Color("0c2330")
const SHADE=Color("081c29ee")
const ROAD=Color("8ca5ac")
const Route=preload("res://core/route.gd")
var g
var festive=preload("res://festival/panels.gd").new()
var selected=0
var buttons=[]
var regular=SystemFont.new()
var bold=SystemFont.new()
var heavy=SystemFont.new()
var fade=GradientTexture2D.new()
var he=false
var w
var h

func _ready():
	for font in [regular,bold,heavy]:
		font.font_names=PackedStringArray(["Segoe UI","Arial","Noto Sans Hebrew"])
		font.subpixel_positioning=TextServer.SUBPIXEL_POSITIONING_ONE_HALF
	regular.font_weight=500
	bold.font_weight=700
	heavy.font_names=PackedStringArray(["Arial Black","Segoe UI Black","Arial"])
	heavy.font_weight=900
	if OS.has_feature("web"):
		var typeface=load("res://ui/Heebo.ttf")
		var web_fonts=[]
		for weight in [500,700,900]:
			var style=FontVariation.new()
			style.base_font=typeface
			style.variation_opentype={TextServerManager.get_primary_interface().name_to_tag("weight"):float(weight)}
			web_fonts.append(style)
		regular=web_fonts[0]
		bold=web_fonts[1]
		heavy=web_fonts[2]
	fade.gradient=Gradient.new()
	fade.gradient.offsets=PackedFloat32Array([0.,.42,.78,1.])
	fade.gradient.colors=PackedColorArray([Color("06141ffc"),Color("071c2ced"),Color("08223778"),Color("071c2c00")])
	fade.width=512
	fade.height=2
	mouse_filter=Control.MOUSE_FILTER_IGNORE

func t(en,iw):
	return g.t(en,iw)

func navigate(ev):
	if buttons.is_empty(): return
	if ev is InputEventMouseMotion or ev is InputEventMouseButton:
		var p=get_local_mouse_position()
		for i in buttons.size():
			if buttons[i][1].has_point(p):
				selected=i
				if ev is InputEventMouseButton and ev.button_index==MOUSE_BUTTON_LEFT and ev.pressed:
					g.choose(buttons[i][0])
				return
	if ev is InputEventKey and ev.pressed:
		if g.mode=="festival":
			var direction=-1 if he else 1
			match ev.keycode:
				KEY_UP,KEY_W: selected=selected-3 if selected>=3 else selected+9
				KEY_DOWN,KEY_S: selected=selected+3 if selected<9 else mini(2,selected-9)
				KEY_LEFT,KEY_A: selected=posmod(selected-direction,buttons.size())
				KEY_RIGHT,KEY_D: selected=posmod(selected+direction,buttons.size())
				KEY_TAB: selected=(selected+1)%buttons.size()
				KEY_ENTER,KEY_KP_ENTER,KEY_SPACE: g.choose(buttons[selected][0])
			return
		match ev.keycode:
			KEY_UP,KEY_W,KEY_LEFT: selected=posmod(selected-1,buttons.size())
			KEY_DOWN,KEY_S,KEY_RIGHT,KEY_TAB: selected=(selected+1)%buttons.size()
			KEY_ENTER,KEY_KP_ENTER,KEY_SPACE: g.choose(buttons[selected][0])
			_: return

var panels={}
func rect(x,y,a,b,c,r=0):
	if r==0: draw_rect(Rect2(x,y,a,b),c)
	else:
		var id=Vector2i(c.to_rgba32(),r)
		var style=panels.get(id)
		if style==null:
			style=StyleBoxFlat.new()
			style.bg_color=c
			style.set_corner_radius_all(r)
			if panels.size()<64: panels[id]=style
		draw_style_box(style,Rect2(x,y,a,b))

# x is the edge or centre of the line. Let Godot's text server shape Hebrew.
func label(string,x,y,px=22,col=PAPER,align=0,font=null,limit=0):
	if not font: font=bold
	if px<=26:px=mini(30,roundi(px*g.input.cfg.text*.01))
	var txt=str(string)
	var width=font.get_string_size(txt,HORIZONTAL_ALIGNMENT_LEFT,-1,px).x
	if limit>0 and width>limit:
		px=maxi(13,int(px*limit/width))
		width=font.get_string_size(txt,HORIZONTAL_ALIGNMENT_LEFT,-1,px).x
	var origin=Vector2(round(x-width*align),round(y+(font.get_ascent(px)-font.get_descent(px))*.5))
	draw_string(font,origin,txt,HORIZONTAL_ALIGNMENT_LEFT,-1,px,col)

func rule(a,b,c,th=2.):
	draw_line(a,b,c,th,true)

func emblem(p,k):
	draw_circle(p,k*.94,SUN,true,-1,true)
	for i in 3:
		rule(p+Vector2(-1,.05+i*.28)*k,p+Vector2(1,.05+i*.28)*k,INK,k*.11)
	draw_colored_polygon(PackedVector2Array([p+Vector2(-.63,.72)*k,p+Vector2(.22,-.5)*k,p+Vector2(-.02,.26)*k,p+Vector2(.74,.72)*k]),INK)

func _draw():
	if not g or g.adv.photo:return
	w=size.x
	h=size.y
	he=g.input.cfg.he
	buttons.clear()
	if g.mode=="evening":
		g.dusk.panel.draw(self)
		return
	if g.mode in ["festival","event"]:
		festive.draw(self)
		if g.mode=="event" and g.input.cfg.show_fps: fps_badge()
	elif g.mode=="play":
		hud()
	else:
		g.menus.build()
		if g.mode=="title": title_screen()
		else: modal()
	if g.notice_time>0:
		var message=g.notice
		var a=clampf(bold.get_string_size(message,HORIZONTAL_ALIGNMENT_LEFT,-1,23).x+86,320,940)
		var y=72+maxf(0.,.28-g.notice_time)*-320.
		rect(w/2-a/2,y-29,a,58,SHADE,13)
		rect(w/2-a/2+9,y-15,5,30,MINT,2)
		label(message,w/2,y,23,PAPER,.5)

func item(row,x,y,width,height,main=false):
	var hot=selected==buttons.size()
	buttons.append([row[0],Rect2(x,y,width,height)])
	var bg=SUN if hot else Color("193746ed")
	var c=INK if hot else PAPER
	rect(x,y,width,height,bg,8)
	var align=1. if he else 0.
	var inward=-1. if he else 1.
	var start=x+width*align+inward*21.
	var end=x+width*(1.-align)-inward*21.
	var mid=y+height*.48
	var space=width-67.
	if row[0].begins_with("coat_"):
		draw_circle(Vector2(start+inward*12,mid),14,INK,true,-1,true)
		draw_circle(Vector2(start+inward*12,mid),11,Color(g.fest.D.PAINT[int(row[0].right(1))]),true,-1,true)
		start+=inward*42
	if row[2]!="":
		var valwidth=minf(width*.47,bold.get_string_size(row[2],HORIZONTAL_ALIGNMENT_LEFT,-1,roundi(.2*g.input.cfg.text)).x)
		label(row[2],end,mid,20,c if hot else MINT,1.-align,bold,valwidth+1)
		space=width-64-valwidth
	elif main or hot:
		rule(Vector2(end-inward*19,mid),Vector2(end,mid),c,2.7)
		for sign_y in [-1,1]:
			rule(Vector2(end-inward*7,mid+sign_y*7),Vector2(end,mid),c,2.7)
	label(row[1],start,mid,26 if main else 22,c,align,bold,space)

func title_screen():
	draw_texture_rect(fade,Rect2(0,0,maxf(920,w*.69),h),false)
	var x=97.-24.*exp(-g.anim*4.4)
	var y=h*.5-337
	emblem(Vector2(x+22,y+19),23.)
	label("S O U T H    Q U A Y",x+65,y+18,18,MINT)
	label("FREEDOM",x-6,y+125,99,PAPER,0,heavy)
	label("CITY",x-6,y+222,123,SUN,0,heavy)
	for i in 4:
		var p=Vector2(x+355,y+220)+Vector2(i*35,0)
		draw_colored_polygon(PackedVector2Array([p+Vector2(-18,42),p+Vector2(14,-42),p+Vector2(36,-42),p+Vector2(4,42)]),Color(SUN,1.-i*.21))
	label(t("Your City. Your Choices. Your Future.","העיר שלך. הבחירות שלך. העתיד שלך."),x+int(he)*440,y+311,24,PAPER,int(he),regular)
	var k=y+346
	for row in g.menus.options:
		item(row,x,k,440,49,true)
		k+=57
	label(("FC   /   WEB     " if g.web.WEB else "FC   /   WINDOWS     ")+str(ProjectSettings.get_setting("application/config/version")),x,h-41,15,DIM)
	rect(w-358,h-92,308,49,SHADE,9)
	draw_circle(Vector2(w-331,h-67),6,MINT)
	label(t("SOUTH QUAY     /     16:54","רציף דרום     /     16:54"),w-186,h-69,19,PAPER,.5)

func modal():
	if not g.fest.studio.visible: rect(0,0,w,h,Color("051323a8"))
	var m=g.menus
	var map_open=g.mode=="map"
	var bindings=g.mode=="bindings"
	var width=934 if bindings else 664
	if map_open: width=526
	var gap=56. if map_open or bindings else 61.
	var rows=ceilf(m.options.size()/2.) if bindings else m.options.size()
	if g.mode in ["bag","workshop","rules","pause","video"]: gap=51.
	var height=192+rows*gap+41*m.fields.size()
	if map_open: height=704
	var x=(w-width)*.5
	if g.fest.studio.visible: x=w-714 if he else 50
	if map_open: x=w*.5+105 if he else w*.5-631
	var y=(h-height)*.5+12.*exp(-14.*g.anim)
	var a=int(he)
	rect(x,y,width,height,SHADE,21)
	rect(x+32,y+2,width-64,4,SUN,2)
	emblem(Vector2(x+(1-a)*(width-79)+39,y+59),21)
	label(m.title,x+32+(width-64)*a,y+58,40,PAPER,a,bold,width-106)
	if m.subtitle!="":
		var start=x+32+(width-64)*a
		if regular.get_string_size(m.subtitle,HORIZONTAL_ALIGNMENT_LEFT,-1,21).x>width-64:
			var words=m.subtitle.split(" ")
			var part=""
			var offset=95.
			for word in words:
				if regular.get_string_size(part+" "+word,HORIZONTAL_ALIGNMENT_LEFT,-1,21).x>width-68:
					label(part,start,y+offset,21,DIM,a,regular,width-66)
					part=""
					offset+=27
				part+=(" " if part!="" else "")+word
			label(part,start,y+offset,21,DIM,a,regular,width-66)
		else: label(m.subtitle,start,y+104,21,DIM,a,regular,width-66)
	var top=y+151
	for pair in m.fields:
		label(pair[0],x+37+(width-74)*a,top+4,22,DIM,a,regular)
		if pair.size()==3:
			for j in 2:
				var left=x+(42 if he else 242)+j*192
				var active=(j==0 and g.life.path=="A") or (j==1 and g.life.path=="B")
				rect(left,top-14,181,38,Color("1d454d") if active else Color("183040"),4)
				label(pair[j+1],left+91,top+4,22,MINT if active else PAPER,.5,bold,172)
		else:
			label(pair[1],x+37+(width-74)*(1-a),top+4,23,PAPER,1-a,bold,356)
		top+=41
	for i in m.options.size():
		var col=i%2 if bindings else 0
		var line=i/2 if bindings else i
		var span=(width-77)*.5 if bindings else width-64
		var xx=x+32+col*(span+13)
		item(m.options[i],xx,top+line*gap,span,gap-9)
	if map_open:
		var left=w*.5-630 if he else w*.5-72
		rect(left,y,702,704,SHADE,18)
		map_draw(Vector2(left+351,y+350),3.25,true)
	if selected>=buttons.size(): selected=0

func map_draw(mid,k,large):
	var p=g.here()
	if g.s.inside: p=g.PLACES.home
	var pos2=Vector2(p.x,p.z)
	var center=mid
	var span=103*k
	rect(mid.x-span,mid.y-span,span*2,span*2,Color("194655"),10)
	rect(mid.x-97*k,mid.y-85*k,193*k,170*k,Color("25414d"))
	rect(mid.x+80*k,mid.y-85*k,16*k,170*k,Color("856e56"))
	rect(mid.x+11*k,mid.y-50*k,35*k,40*k,Color("317860"))
	for n in [-1,0,1]:
		rect(mid.x+(-5+n*70)*k,mid.y-84*k,10*k,168*k,ROAD)
		rect(mid.x-97*k,mid.y+(-5+n*60)*k,176*k,10*k,ROAD)
	var goal=g.objective()
	if goal=="task" and g.s.task=="hunt": goal=""
	if g.s.isle:goal=""
	if large and selected<g.menus.options.size():
		var hovered=g.menus.options[selected][0]
		if hovered.begins_with("nav_"): goal=hovered.trim_prefix("nav_")
	for key in ["home","cafe","pier","park","market","garage","car"]:
		var loc=g.car.position if key=="car" else g.PLACES[key]
		var pt=center+Vector2(loc.x,loc.z)*k
		var hot=key==goal
		if hot:
			draw_arc(pt,14 if large else 10,0,TAU,32,SUN,2.,true)
		draw_circle(pt,8 if large else (5 if hot else 3.4),SUN if hot else MINT if key=="car" else PAPER,true,-1,true)
		if large:
			var name=g.menus.place(key)
			var a=1 if loc.x>40. else 0
			var tw=bold.get_string_size(name,HORIZONTAL_ALIGNMENT_LEFT,-1,18).x+20
			var tag_y=pt.y+(-31 if key=="car" else 20)
			rect(pt.x-tw*a,tag_y-13,tw,28,INK,5)
			label(name,pt.x+(10 if not a else -10),tag_y,18,SUN if hot else PAPER,a)
	if goal!="" and goal!="exit":
		var pos=g.goal_point() if goal==g.objective() else g.car.position if goal=="car" else g.PLACES[goal]
		var route=Route.path(pos2,Vector2(pos.x,pos.z))
		for i in range(1,route.size()):
			rule(mid+route[i-1]*k,mid+route[i]*k,Color(SUN,.88),3.5 if large else 2.)
		if goal in ["gate","task","expedition","yard","dock"] or goal in g.fest.D.SITES: draw_circle(mid+route.back()*k,6,SUN)
	var at=center+pos2*k
	draw_circle(at,13 if large else 9,INK,true,-1,true)
	var points=PackedVector2Array()
	for v in [Vector2(0,-12),Vector2(8,8),Vector2(0,5),Vector2(-8,8)]:
		points.append(at+v.rotated(-g.camera.yaw)*(1. if large else .79))
	draw_colored_polygon(points,Color.WHITE)
	label("N",mid.x,mid.y-span+12,16,PAPER,.5)

func fps_badge():
	var fps=Engine.get_frames_per_second()
	rect(w-172,146,130,42,SHADE,11)
	label(str(roundi(fps)) if fps>0 else "—",w-106,166,24,MINT,1,bold,56)
	label("FPS",w-58,167,17,DIM,1)

func hud():
	var s=g.s
	var c=g.input
	var goal=g.objective()
	var driving=g.car.driving
	var target=g.goal_point()
	var distance=target.distance_to(g.here())
	var name=g.adv.caption() if goal=="expedition" else g.fest.caption() if goal=="task" else g.menus.place(goal)
	if goal=="cafe" and s.job==0: name=t("First Light  /  Meet Noa at Sol","אור ראשון  /  פגישה עם נועה בקפה סול")
	if goal=="pier" and s.job==1: name=t("Take the parcel to Eli","מסירת החבילה לאלי במגדלור")
	if goal=="market" and s.job==2: name=t("Soundcheck  /  Talk to Tal at the market","בדיקת סאונד  /  פגישה עם טל בשוק")
	if goal=="park" and s.job==3: name=t("Tune the park sculpture","כיוון הצלילים בפסל שבפארק")
	if goal=="gate":
		name=t("Gate %d of 7    /    %.1f s left","שער %d מתוך 7    /    נותרו %.1f שנ׳")%[s.race,maxf(0.,55.-s.time)]
	var guiding=g.coach.active(g)
	if guiding:g.coach.draw(self)
	elif goal!="":
		rect(41,38,448,91,SHADE,13)
		rect(41,49,5,69,SUN,2)
		label(g.fest.title(s.task) if goal=="task" else t("DESTINATION","יעד נוכחי"),68+int(he)*390,64,17,SUN,int(he))
		label(name,68+int(he)*390,97,23,PAPER,int(he),bold,394)
		if s.task!="hunt": pin(target+Vector3.UP*2.58,distance)
	elif not s.inside and s.best==0:
		rect(41,38,402,61,SHADE,12)
		label(t("Quay Run at Spark Auto   •   Open map","מרוץ הרציף במוסך ספארק • פתיחת מפה")+"   ["+c.key("map")+"]",241,68,20,SUN,.5,bold,374)
	var chip_y=141 if goal!="" else 110 if s.best==0 and not s.inside else 38
	if not guiding:
		rect(41,chip_y,262,43,SHADE,10)
		rect(51,chip_y+6,42,31,SUN,6)
		label(c.key("festival"),72,chip_y+20,18,INK,.5,bold,37)
		label(t("Quay festival","פסטיבל הנמל"),163,chip_y+20,19,PAPER,.5,bold,121)
		label("%d / 9"%g.fest.D.bits(s.stamps),262,chip_y+20,18,MINT,.5)
	rect(w-349,38,307,98,SHADE,14)
	label("$%d"%s.cash,w-327,69,31,MINT)
	label(t("Day %d","יום %d")%s.day+"   "+g.life.current_time(),w-63,69,21,PAPER,1)
	for i in 2:
		var x=w-327+i*139
		label([t("Energy","אנרגיה"),t("Food","שובע")][i],x+int(he)*121,99,15,DIM,int(he))
		rect(x,115,123,6,Color("405660"),2)
		rect(x,115,1.23*[s.energy,s.food][i],6,[MINT,SUN][i],2)
	if c.cfg.show_fps:
		fps_badge()
	if c.cfg.detail:g.monitor.draw(self)
	if not s.inside and not s.isle:
		rect(41,h-293,254,252,SHADE,17)
		map_draw(Vector2(168,h-180),1.065,false)
		label("SOUTH QUAY",58,h-61,15,PAPER)
		label("["+c.key("map")+"]",276,h-61,16,MINT,1)
	else:
		rect(41,h-102,265,60,SHADE,11)
		label(t("Echo Isle","אי ההד") if s.isle else t("Mare   /   Apartment 22","מארה   /   דירה 22"),173,h-75,23,PAPER,.5)
	var prompts=[]
	if g.adv.project>=0:
		rect(w*.5-310,h-193,620,56,SHADE,11)
		var help=t("Place • E    Rotate • R    Cancel • Esc","הצבה E   סיבוב R   ביטול Esc") if g.adv.project!=7 else t("Remove • E    Cancel • Esc","פירוק E   ביטול Esc")
		help=help.replace("E ",c.key("act")+" ")
		if not g.adv.allowed:help=t("Blocked • Move or turn   /   Esc cancels","המקום חסום • זוזו או הסתובבו   /   Esc לביטול")
		label(help,w*.5,h-167,22,MINT if g.adv.allowed else Color("ff9074"),.5)
	elif g.focus_id!="": prompts.append([c.key("act"),g.menus.place(g.focus_id)])
	if g.near_auto or driving: prompts.append([c.key("ride"),t("Exit car","יציאה מהרכב") if driving else t("Drive","נהיגה")])
	var y=h-102
	for item_data in prompts:
		rect(w*.5-158,y,316,52,SHADE,12)
		rect(w*.5-146,y+8,48,36,SUN,7)
		label(item_data[0],w*.5-122,y+25,21,INK,.5,bold,43)
		label(item_data[1],w*.5+20,y+25,22,PAPER,.5,bold,222)
		y-=59
	var hints=["["+c.key("bag")+"]  "+t("Bag","תיק"),"["+c.key("camera")+"]  "+t("View","מצלמה"),"[ESC]  "+t("Pause","השהיה")]
	if not s.inside and not guiding:
		rect(41,chip_y+50,262,43,SHADE,10)
		label("["+c.key("craft")+"]   "+t("Craft & build","יצירה ובנייה"),172,chip_y+70,20,MINT,.5)
	var width=366
	var x=w-width-42
	rect(x,h-94,width,52,SHADE,12)
	for i in hints.size():
		label(hints[i],x+62+120*i,h-69,17,PAPER,.5,bold,112)
	if driving:
		rect(w-350,h-222,308,117,SHADE,14)
		label("%03d"%roundi(abs(g.car.speed)*3.6),w-325,h-182,50,PAPER)
		label("KM/H",w-213,h-177,17,SUN)
		label("R" if g.car.speed<-.1 else "D",w-65,h-183,28,MINT,1)
		label(t("Fuel %d%%     Body %d%%","דלק %d%%     תקינות %d%%")%[s.fuel,s.condition],w-197,h-132,19,PAPER,.5)

func pin(world,distance,close=false):
	if distance<2.9 and not close:return
	var on=g.camera.unproject_position(world)
	if g.camera.is_position_behind(world):
		var side=g.camera.to_local(world).x
		on=Vector2(w-65. if side>=0 else 65.,h*.54)
	on.x=clampf(on.x,63,w-63)
	var top=219 if g.input.cfg.show_fps and on.x>w-214 else 171
	on.y=clampf(on.y,267 if on.x<340 else top,h-191)
	var y=on.y+(3.*sin(g.total*2.9) if g.input.cfg.motion else 0.)
	draw_circle(Vector2(on.x,y),19,INK,true,-1,true)
	draw_arc(Vector2(on.x,y),18,0.,TAU,40,SUN,2.5,true)
	var pts=PackedVector2Array()
	for point in [Vector2(0,-10),Vector2(8,0),Vector2(0,10),Vector2(-8,0)]:
		pts.append(Vector2(on.x,y)+point)
	draw_colored_polygon(pts,SUN)
	rect(on.x-39,y+22,78,29,SHADE,6)
	label("%d m"%roundi(distance),on.x,y+36,17,PAPER,.5)
