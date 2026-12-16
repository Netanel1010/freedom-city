extends RefCounted
const D=preload("res://festival/catalog.gd")
const WHITE=Color("fff4de")
const DIM=Color("b8d2d7")
const GOLD=Color("ffbd4e")
const BLUE=Color("152f40")
const INK=Color("081b27")
const MINT=Color("63e7c3")
const DARK=Color("0b2030f8")
const RED=Color("ff7858")
const TINT=[Color("4ed2e1"),Color("ff935e"),Color("58dab1"),GOLD,Color("ddb1ff"),Color("b7e56b"),Color("ffb476"),Color("7bcdff"),GOLD]
var h
var g
var f
var mid
var he
var a

func t(x,y): return g.t(x,y)
func disk(p,r,color): h.draw_circle(p,r,color,true,-1,true)
func line(p,q,color,width=3.): h.draw_line(p,q,color,width,true)
func circle(p,r,color,width=3.): h.draw_arc(p,r,0.,TAU,44,color,width,true)
func poly(points,color): h.draw_colored_polygon(PackedVector2Array(points),color)
func txt(string,p,size=22,color=WHITE,align=.5,limit=0):
	h.label(string,p.x,p.y,size,color,align,h.bold,limit)

func draw(hud):
	h=hud
	g=h.g
	f=g.fest
	mid=h.size*.5
	he=h.he
	a=int(he)
	match g.mode:
		"festival": board()
		"event":
			match f.id:
				"power": power()
				"brew": brew()
				"boat": boat()
				"hoop","fish": meter()
			h.rect(44,h.size.y-79,156,42,DARK,9)
			txt(t("Esc   Pause","Esc   הפסקה"),Vector2(122,h.size.y-59),17,DIM)

func symbol(i,p,c):
	match i:
		0:
			poly([p+Vector2(-25,-2),p+Vector2(26,-2),p+Vector2(15,11),p+Vector2(-15,11)],c)
			line(p+Vector2(-12,-8),p+Vector2(-5,-18),c,4)
			line(p+Vector2(-5,-18),p+Vector2(10,-18),c,4)
			line(p+Vector2(10,-18),p+Vector2(16,-5),c,4)
			for j in [-1,0,1]: line(p+Vector2(j*16-7,18),p+Vector2(j*16+5,16),c,3)
		1:
			circle(p,22,c,3.6)
			for k in [-1,1]:
				h.draw_arc(p+Vector2(26*k,0),17,(1. if k>0 else 0.)*PI-.98,(1. if k>0 else 0.)*PI+.98,18,c,3.,true)
			line(p-Vector2(0,20),p+Vector2(0,20),c)
			line(p-Vector2(22,0),p+Vector2(22,0),c)
		2:
			poly([p+Vector2(-24,0),p+Vector2(-10,-12),p+Vector2(5,-11),p+Vector2(16,0),p+Vector2(5,11),p+Vector2(-10,12)],c)
			poly([p+Vector2(10,0),p+Vector2(24,-13),p+Vector2(24,13)],c)
			disk(p+Vector2(-12,-3),2.8,INK)
			circle(p+Vector2(-19,-18),3.4,c,2)
		3:
			h.rect(p.x-24,p.y-3,48,17,c,5)
			h.rect(p.x-5,p.y-20,10,4,c,2)
			for k in [-1,1]:
				line(p+Vector2(18*k,0),p+Vector2(12*k,-12),c,4)
				disk(p+Vector2(15*k,5),3.1,INK)
				h.rect(p.x+15*k-4,p.y+10,8,10,c,3)
			line(p-Vector2(13,12),p+Vector2(13,-12),c,4)
		4:
			for k in [-1,1]:
				var q=p+Vector2(k*21,-11)
				line(p-Vector2(0,22),q,c)
				line(q,p,c)
				line(q,q+Vector2(0,22),c)
				line(q+Vector2(0,22),p+Vector2(0,22),c)
			line(p,p+Vector2(0,22),c)
			line(p+Vector2(-11,-16),p+Vector2(11,-6),c)
		5:
			for k in [-1,1]:
				var q=p+Vector2(14*k,0)
				circle(q,5,c)
				line(q,q+Vector2(-4*k,-19),c,4)
				line(q,q+Vector2(-4*k,19),c,4)
			line(p-Vector2(9,0),p+Vector2(9,0),c,5)
		6:
			circle(p+Vector2(13,2),9,c,4)
			h.rect(p.x-20,p.y-7,33,23,c,6)
			for k in [-1,0,1]: line(p+Vector2(k*9-3,-13),p+Vector2(k*9,-23),c,3)
			line(p+Vector2(-23,21),p+Vector2(19,21),c)
		7:
			poly([p+Vector2(5,-26),p+Vector2(-17,3),p+Vector2(-2,3),p+Vector2(-7,25),p+Vector2(18,-4),p+Vector2(3,-4)],c)
		8:
			disk(p,12,c)
			for k in 8:
				var dir=Vector2.from_angle(k*PI/4)
				line(p+dir*16,p+dir*24,c,4)

func board():
	var m=g.menus
	m.build()
	var p=mid-Vector2(590,378)
	h.rect(0,0,h.size.x,h.size.y,Color("04111cba"))
	h.rect(p.x,p.y,1180,756,DARK,23)
	var head=p+Vector2(40+1100*a,52)
	txt(m.title,head,44,WHITE,a)
	txt(t("Pick a challenge • Earn all nine stamps","בחירת אתגר • אוספים תשע חותמות"),head+Vector2(0,48),21,DIM,a)
	var status=p+Vector2(936-725*a,53)
	txt("%d / 9"%D.bits(g.s.stamps),status-Vector2(66,0),28,GOLD)
	txt("$%d"%g.s.cash,status+Vector2(71,0),28,MINT)
	for j in 9:
		var x=status.x-134+j*30.
		h.rect(x,status.y+31,24,7,GOLD if g.s.stamps&(1<<j) else Color("315369"),3)
	var daily=f.D.specials(g.s.day)
	var today=p+Vector2(588,67)
	h.rect(today.x-146,today.y-38,292,76,BLUE,11)
	txt(t("Daily trio  •  $120","שלישייה יומית  •  $120"),today-Vector2(0,16),20,GOLD)
	txt((t("Complete","הושלם") if g.s.daily==daily else t("Win the marked events","נצחו באתגרים המסומנים"))+"    %d/3"%D.bits(g.s.daily),today+Vector2(0,15),17,MINT)
	for i in 9:
		var col=2-i%3 if he else i%3
		var pos=p+Vector2(34+col*375,143+(i/3)*147)
		var hot=h.selected==i
		var key=D.IDS[i]
		var color=TINT[i]
		var bg=Color("1b3949") if not hot else GOLD
		var fg=INK if hot else WHITE
		var stamp=g.s.stamps&(1<<i)
		var x=pos.x+114+a*133
		var loc=f.text(D.LOCS[i])
		h.buttons.append([m.options[i][0],Rect2(pos,Vector2(360,134))])
		h.rect(pos.x,pos.y,360,134,bg,14)
		var center=pos+Vector2(57+246*a,66)
		disk(center,39,INK)
		symbol(i,center,color)
		txt(f.title(key),Vector2(x,pos.y+37),25,fg,a,223)
		txt(loc,Vector2(x,pos.y+70),18,INK if hot else DIM,a)
		var value=D.stat(key,g.s.records[i])
		var rec=t("Best   ","שיא    ")+"\u2066"+value+"\u2069" if g.s.records[i] else t("First win  +$20","ניצחון ראשון  +$20")
		if key=="hunt" and not g.s.records[i]: rec=t("8 suns  •  $150 bonus","8 שמשות  •  בונוס $150")
		if daily & (1<<i):
			var badge=pos+Vector2(331-302*a,31)
			disk(badge,14,INK)
			for r in 4:
				var axis=Vector2.from_angle(r*PI/4)
				line(badge-axis*8,badge+axis*8,MINT if g.s.daily & (1<<i) else GOLD,2.6)
		if g.s.task==key: rec=t("IN PROGRESS","בביצוע")
		txt(rec,Vector2(x,pos.y+102),17,INK if hot else color,a,226)
		if stamp:
			var dot=pos+Vector2(330-300*a,102)
			disk(dot,11,INK)
			line(dot+Vector2(-6,0),dot+Vector2(-1,5),MINT,2.5)
			line(dot+Vector2(-1,5),dot+Vector2(6,-5),MINT,2.5)
	for i in 4:
		var col=3-i if he else i
		h.item(m.options[9+i],p.x+34+col*281,p.y+599,267,61)
	var hint=t("Select a card to play. Earn trophies for your apartment.","בוחרים כרטיס כדי להתחיל. הגביעים יוצגו על המדף בדירה.")
	if g.s.task!="": hint=t("Active route","מסלול פעיל")+"   •   "+f.title(g.s.task)+"    /    "+t("Choose its card to cancel","לביטול בוחרים בכרטיס שלו")
	if g.s.stamps==511 and not g.s.festival_claimed: hint=t("Open Pass & prizes to collect $400","פותחים פרסים ואוספים כדי לקבל $400")
	txt(hint,p+Vector2(590,704),20,DIM)
	h.emblem(p+Vector2(55,705),18.)
	if h.selected>=h.buttons.size(): h.selected=0

func panel(title,description):
	h.rect(0,0,h.size.x,h.size.y,Color("071323bf"))
	h.rect(mid.x-446,mid.y-359,892,718,DARK,25)
	txt(title,mid-Vector2(0,305),38,GOLD)
	txt(description,mid-Vector2(0,254),21,DIM,.5,831)

func power():
	panel(f.title("power"),t("Connect every lamp • Click a tile or use arrows and Space","מחברים את כל הנורות • לחיצה על אריח או חצים ומקש הקפיצה"))
	for i in 16:
		var p=mid+Vector2((i%4-1.5)*120,(i/4-1.5)*120+35)
		var active=f.lit&(1<<i)
		var color=MINT if active else Color("7993a3")
		if i==f.cursor: h.rect(p.x-59,p.y-59,118,118,GOLD,13)
		h.rect(p.x-55,p.y-55,110,110,Color("174452") if active else BLUE,11)
		for j in 4:
			if f.tiles[i] & (1<<j):
				var dir=Vector2.from_angle(-PI/2+j*PI/2)
				line(p,p+dir*56,color,10)
				disk(p+dir*49,5.8,color)
		disk(p,21 if i==5 else 15,INK)
		if i==5: symbol(7,p,GOLD)
		else: disk(p,9,color)
	txt("%d/16    •    "%D.bits(f.lit)+t("Turns  %d","סיבובים  %d")%f.turns,mid+Vector2(0,314),22,MINT)

func brew():
	panel(f.title("brew"),t("Repeat the recipe from left to right using 1–4 or the mouse","משחזרים את המתכון משמאל לימין עם 1–4 או עם העכבר"))
	txt(t("Customer  %d/5      •      Served  %d","לקוח  %d/5      •      הוגשו  %d")%[mini(5,f.stage+int(f.delay<=0)),f.hit],mid-Vector2(0,189),23,WHITE)
	var ingredients=[t("Coffee","קפה"),t("Milk","חלב"),t("Cocoa","קקאו"),t("Ice","קרח")]
	var shades=[Color("d78c57"),WHITE,Color("f5bc65"),Color("86d9fc")]
	for i in f.recipe.size():
		var x=mid.x+(i-(f.recipe.size()-1)*.5)*120
		var n=f.recipe[i]
		var done=i<f.inputs.size()
		h.rect(x-50,mid.y-142,100,102,shades[n] if not done else MINT if f.inputs[i]==n else RED,10)
		txt(str(n+1),Vector2(x,mid.y-108),34,INK)
		txt(ingredients[n],Vector2(x,mid.y-68),18,INK)
	h.rect(mid.x-340,mid.y+4,680,9,BLUE,4)
	h.rect(mid.x-340,mid.y+4,680*maxf(0.,f.meter/(9. if g.s.rules[3] else 6.)),9,MINT if f.meter>1.4 else RED,4)
	for i in 4:
		var p=mid+Vector2(-261+i*174,124)
		h.rect(p.x-81,p.y-67,162,134,BLUE,12)
		disk(p-Vector2(0,18),31,shades[i])
		txt(str(i+1),p-Vector2(0,19),30,INK)
		txt(ingredients[i],p+Vector2(0,35),22,WHITE)
	if f.delay>0:
		txt(t("Order ready!","ההזמנה מוכנה!") if f.was_right else t("Order missed","הזמנה הוחמצה"),mid+Vector2(0,264),29,MINT if f.was_right else RED)
	else:
		txt(t("Streak   ×%d","רצף   ×%d")%f.streak,mid+Vector2(0,264),23,GOLD)

func meter():
	var fishing=f.id=="fish"
	var tag=f.title(f.id)
	if not fishing: tag+="    %d/5    •    "%(f.stage+1)+t("Score %d","קליעות %d")%f.hit
	h.rect(mid.x-276,37,552,64,DARK,13)
	txt(tag,Vector2(mid.x,68),26,GOLD)
	var y=h.size.y-132
	h.rect(mid.x-405,y-62,810,157,DARK,18)
	var info=""
	var radius=.108
	if fishing:
		if f.phase==0:
			radius=.145
			info=t("Cast • Press in the green zone","הטלה • לוחצים באזור הירוק")
		else:
			radius=.225 if g.s.reel else .167
			info=t("Hold to move right, release for left","לחיצה ממושכת ימינה, שחרור שמאלה")+"   •   %d s"%ceil(16-f.time)
			h.rect(mid.x-352,y+40,704,10,BLUE,4)
			h.rect(mid.x-352,y+40,704*f.progress,10,GOLD,4)
	else:
		info=[t("1   /   Aim","1   /   כיוון"),t("2   /   Power","2   /   עוצמה"),t("In flight","באוויר")][f.phase]
		if f.last_shot!="" and (f.phase==0 or f.was_right): info+="     •     "+f.last_shot
	txt(info,Vector2(mid.x,y-34),23,WHITE)
	h.rect(mid.x-352,y-1,704,22,Color("305266"),8)
	h.rect(mid.x-352+704*(f.center-radius),y-1,1408*radius,22,MINT,7)
	h.rect(mid.x-356+f.meter*704,y-10,8,40,GOLD,4)
	txt("["+g.input.key("jump")+"]    /    "+t("Left click","לחצן שמאלי בעכבר"),Vector2(mid.x,y+71),18,DIM)

func boat():
	var delta=f.course[f.stage]-f.props.boat.position
	var dir=delta.slide(Vector3.UP).rotated(Vector3.UP,-f.angle).normalized()
	var c=Vector2(185,h.size.y-225)
	disk(c,113,DARK)
	circle(c,104,Color("3f6571"),2.)
	circle(c,56,Color("3f6571"),1.)
	for i in range(f.stage,f.course.size()):
		var d=(f.course[i]-f.props.boat.position).rotated(Vector3.UP,-f.angle)
		var mark=Vector2(d.x,d.z).limit_length(75.)*1.28
		disk(c+mark,8 if i==f.stage else 4,GOLD if i==f.stage else MINT)
	poly([c+Vector2(0,-12),c+Vector2(-7,8),c+Vector2(7,8)],WHITE)
	var v=Vector2(dir.x,dir.z)
	var n=v.orthogonal()
	poly([c+v*97,c+v*74+n*11,c+v*74-n*11],GOLD)
	h.rect(mid.x-255,40,510,66,DARK,12)
	txt(t("Ring  %d/8      •      %.1f s      •      %d m","טבעת  %d/8      •      %.1f שנ׳      •      %d מ׳")%[f.stage+1,maxf(0.,(130. if g.s.rules[3] else 80.)-f.time),roundi(delta.length())],Vector2(mid.x,72),24,GOLD)
	var p=Vector2(h.size.x-209,h.size.y-120)
	h.rect(p.x-164,p.y-63,328,138,DARK,15)
	txt("%03d  km/h"%roundi(absf(f.speed)*3.6),p-Vector2(0,29),34,WHITE)
	h.rect(p.x-139,p.y+4,278,9,BLUE,4)
	h.rect(p.x-139,p.y+4,278*f.boost,9,MINT,4)
	var keys=""
	for action in ["forward","left","back","right"]: keys+=g.input.key(action)
	txt(keys+"  •  "+g.input.key("sprint")+"  "+t("Boost","האצה"),p+Vector2(0,43),19,MINT,.5,291)
