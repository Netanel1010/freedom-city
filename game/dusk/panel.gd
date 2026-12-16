extends RefCounted
const MILK=Color("fff2d4")
const SOFT=Color("c3d9e0")
const GOLD=Color("ffc576")
const MINT=Color("7de5c1")
const INK=Color("0b2432")
const GLASS=Color("091c2ce8")
var d
var h
var he
var clock=0.

func t(a,b): return d.t(a,b)
func label(msg,p,sz=20,color=MILK,anchor=.5,limit=0):
	h.label(msg,p.x,p.y,sz,color,anchor,h.bold,limit)
func dot(p,r,c): h.draw_circle(p,r,c,true,-1,true)

func chip(id,title,p,width):
	var hot=h.selected==h.buttons.size()
	h.buttons.append([id,Rect2(p,Vector2(width,48))])
	h.rect(p.x,p.y,width,48,GOLD if hot else GLASS,15)
	label(title,p+Vector2(width/2.,23),20,INK if hot else MILK,.5,width-22)

func vignette(p,n,hot):
	var tint=[GOLD,Color("ffada0"),MINT][n]
	dot(p,80,Color("17384a") if not hot else Color("254c55"))
	if n==0:
		var y=sin(clock)*4.
		dot(p+Vector2(0,-14+y),33,tint)
		for i in 5:
			var offset=cos(clock*.5+i)*8
			var a=p+Vector2(offset,4+i*10)
			h.rule(a-Vector2(56-i*4,0),a+Vector2(56-i*4,0),INK,8)
			h.rule(a-Vector2(42-i*7,0),a+Vector2(42-i*7,0),GOLD,3)
	elif n==1:
		for i in 9:
			var a=TAU*i/9.+clock*.048
			var points=PackedVector2Array()
			for k in 24:
				points.append(p+(Vector2(33,0)+Vector2.from_angle(k*TAU/24.)*Vector2(25,10)).rotated(a))
			h.draw_colored_polygon(points,tint)
		dot(p,22,GOLD)
		dot(p,11,MILK)
	else:
		for i in 5:
			h.draw_arc(p-Vector2(9,4),26+i*9,.72+clock*.05,TAU+.21+clock*.05,60,tint,3.,true)
		dot(p-Vector2(8,4),16,MILK)
		dot(p+Vector2(38,21),11,GOLD)

func home():
	h.rect(0,0,h.w,h.h,Color("05112191"))
	var c=h.size*.5
	label(t("After work","אחרי העבודה"),c-Vector2(0,294),61,MILK)
	label(t("The city can wait. Take as much or as little time as you like.","העיר יכולה לחכות. אפשר להישאר כמה שמתחשק."),c-Vector2(0,231),24,SOFT)
	for i in 3:
		var x=c.x+(i-1)*( -393 if he else 393)
		var y=c.y-164
		var key=["water","keys","garden"][i]
		var hot=h.selected==i
		h.buttons.append([key,Rect2(x-186,y,372,358)])
		h.rect(x-186,y,372,358,GOLD if hot else Color("0a2233ee"),26)
		if hot: h.rect(x-183,y+3,366,352,Color("143443"),23)
		var p=Vector2(x,y+116)
		vignette(p,i,hot)
		label(["01","02","03"][i],p+Vector2(-145,-80),16,SOFT)
		var title=[t("Harbour lights","אורות במפרץ"),t("Water music","בריכת הצלילים"),t("Sand garden","גן בחול")][i]
		label(title,p+Vector2(0,110),32,MILK)
		label([t("Drift and float a lantern","שטים בין פנסים בשקיעה"),t("Play a melody with flowers","מנגנים מנגינה בין פרחי המים"),t("Draw and smooth the sand","מציירים ומחליקים את החול")][i],p+Vector2(0,159),21,SOFT)
		label(t("Enter","כניסה"),p+Vector2(0,207),19,GOLD)
	var y=c.y+247
	var back=t("Back to menu","חזרה לתפריט") if d.origin=="title" else t("Back to the city","חזרה לעיר")
	chip("album",t("Postcards","אלבום גלויות"),Vector2(c.x+95,y),214)
	chip("music",t("Music on","מוזיקה פעילה") if d.music.music_on else t("Music off","מוזיקה כבויה"),Vector2(c.x-74,y),151)
	chip("end_dusk",back+"   Esc",Vector2(c.x-309,y),217)

func album():
	h.rect(0,0,h.w,h.h,INK)
	var center=h.size*.5
	if not d.photo:
		label(t("Your postcards","הגלויות שלך"),center-Vector2(0,40),42,GOLD)
		label(t("Press P in any activity to save the view here.","לחיצה על P במהלך פעילות תשמור כאן גלויה."),center+Vector2(0,35),24)
	else:
		var tex=d.photo
		var s=tex.get_size()
		var dims=s*minf((h.w-132)/s.x,(h.h-210)/s.y)
		var pos=center-dims*.5
		h.rect(pos.x-11,pos.y-11,dims.x+22,dims.y+22,MILK,5)
		h.draw_texture_rect(tex,Rect2(pos,dims),false)
	if d.hidden or d.history.is_empty(): return
	label("%d/%d"%[d.index+1,d.history.size()],center+Vector2(0,h.h*.5-55),22,GOLD)
	if d.history.size()>1:
		chip("previous",t("Previous","הקודמת"),Vector2(center.x-233,h.h-79),146)
		chip("next",t("Next","הבאה"),Vector2(center.x+87,h.h-79),146)

func draw(hud):
	h=hud
	he=h.he
	clock=d.elapsed
	if d.kind<0:
		home()
		return
	if d.kind==1: d.pond.draw(h,d.hidden or d.busy)
	if d.kind==3: album()
	if d.busy: return
	if d.freeze:
		h.rect(0,0,h.w,h.h,Color("0b2134ce"))
		label(t("Click to return","לחיצה כדי לחזור"),h.size*.5,31)
		return
	if not d.hidden:
		chip("dusk_home",t("Back    Esc","חזרה    Esc"),Vector2(34,30),150)
		if d.kind==3: return
		chip("music",t("Music on","מוזיקה פועלת") if d.music.music_on else t("Music off","מוזיקה כבויה"),Vector2(h.w-531,30),160)
		chip("hide",t("Hide    H","הסתרה    H"),Vector2(h.w-357,30),140)
		chip("photo",t("Postcard    P","גלויה    P"),Vector2(h.w-203,30),169)
		var p=Vector2(h.w*.5,h.h-90.)
		match d.kind:
			0:
				chip("sky",t("Sunset","שקיעה") if d.bay.dark else t("Night","לילה"),p-Vector2(359,0),159)
				chip("light",t("Float a lantern    Space","הנחת פנס    רווח"),p-Vector2(185,0),370)
				chip("still",t("Drift","שיט") if d.bay.paused else t("Still view","עצירת השיט"),p+Vector2(200,0),159)
			1:
				chip("loop",t("Stop loop","עצירת הלולאה") if d.pond.looping else t("Record loop","הקלטה בלולאה"),p+Vector2(187,0),213)
				chip("reset_notes",t("Clear notes","ניקוי התווים"),p+Vector2(15,0),158)
				chip("store_song",t("Update   S","עדכון מנגינה   S") if d.recorded else t("Save song   S","שמירת מנגינה   S"),p-Vector2(210,0),211)
				if d.recorded: chip("load_song",t("Play saved","נגינת השמירה"),p-Vector2(400,0),176)
				h.rect(h.w*.5-261,30,522,48,GLASS,15)
				label(t("Click the water or play keys 1–8","לנגינה לוחצים על המים או על המקשים \u20661–8\u2069"),Vector2(h.w*.5,53),20,MILK,.5,500)
			2:
				chip("undo",t("Undo   Z","ביטול   Z"),p-Vector2(305,0),141)
				var tool=[t("Pencil","ציור"),t("Rake","מגרפה"),t("Smooth","החלקה")][d.sand.brush]
				chip("tool",tool+"    •    "+t("Switch   Space","החלפה   רווח"),p-Vector2(149,0),298)
				chip("redo",t("Redo   Y","שחזור   Y"),p+Vector2(164,0),141)
				h.rect(h.w*.5-212,30,424,48,GLASS,15)
				label(t("Drag anywhere to draw","גוררים את העכבר כדי לצייר בחול"),Vector2(h.w*.5,53),20)
	if d.tip>0.:
		h.rect(h.w*.5-205,101,410,49,GLASS,14)
		label(d.saved_tip,Vector2(h.w*.5,124),20,MINT)
