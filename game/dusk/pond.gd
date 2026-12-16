extends RefCounted
const PADS=[Vector2(230,515),Vector2(397,342),Vector2(552,567),Vector2(707,385),Vector2(905,531),Vector2(1068,302),Vector2(1226,535),Vector2(1361,359)]
var music
var el=0.
var pulses=[]
var beats=[]
var clock=0.
var step=0
var looping=false
var h
var bg=GradientTexture2D.new()

func _init():
	bg.gradient=Gradient.new()
	bg.gradient.colors=PackedColorArray([Color("153252"),Color("106166"),Color("072637")])
	bg.gradient.offsets=PackedFloat32Array([0.,.58,1.])
	bg.fill_to=Vector2(0,1)
	bg.height=512
	beats.resize(24)
	beats.fill(-1)

func tap(p):
	var best=0
	for i in 8:
		if p.distance_to(PADS[i])<p.distance_to(PADS[best]): best=i
	play(best,p,true)

func play(n,p,by_hand):
	music.note(n,.67 if by_hand else .34)
	if by_hand and looping: beats[step]=n
	if pulses.size()>35: pulses.pop_front()
	pulses.append([p,el,n])

func tick(dt):
	el+=dt
	while not pulses.is_empty() and el-pulses.front()[1]>2.5: pulses.pop_front()
	if looping:
		clock+=dt
		if clock>=.42:
			clock-=.42
			step=(step+1)%beats.size()
			if beats[step]>=0: play(beats[step],PADS[beats[step]],false)

func ellipse(p,r,angle,col):
	var pts=PackedVector2Array()
	for i in 28: pts.append(p+(Vector2.from_angle(i*TAU/28.)*r).rotated(angle))
	h.draw_colored_polygon(pts,col)

func koi(k,t,shadow):
	var pos=h.size*.5-Vector2(800,450)+Vector2(800+sin(t*.32+k*1.71)*560,441+cos(t*.56+k*1.9)*285)
	var yaw=atan2(-sin(t*.56+k*1.9)*159.6,cos(t*.32+k*1.71)*179.2)
	if shadow: pos+=Vector2(13,20)
	var base=Color("f29951") if k==0 else Color("ffebcb")
	var rust=Color("e66138") if k!=2 else Color("334354")
	var ink=Color("07183336")
	var spine=[]
	var q=pos
	for k2 in 24:
		spine.append(q)
		q+=Vector2(-3.15,0).rotated(yaw+sin(t*3.2-k2*.19)*k2*.038)
	for side in [-1,1]:
		ellipse(pos+Vector2(2,side*22).rotated(yaw),Vector2(20,8),yaw-side*.6,ink if shadow else Color(base,.56))
	for j in 24:
		var i=23-j
		var a=yaw+sin(t*3.4-i*.21)*pow(i/24.,1.48)*.72
		var p=spine[i]
		if j==0:
			for side in [-1,1]: ellipse(p+Vector2(-6,side*6).rotated(a),Vector2(19,6),a-side*.54,ink if shadow else Color(base,.74))
		var r=17.*(1.-i/24.)+2.2
		if not shadow or j%4==0: h.draw_circle(p,r,ink if shadow else base,true,-1,true)
	if shadow: return
	for i in [4,9,15]:
		ellipse(spine[i]+Vector2(0,4*sin(i)).rotated(yaw),Vector2(8,6),yaw,rust)
	ellipse(pos+Vector2(7,0).rotated(yaw),Vector2(19,15),yaw,base)
	ellipse(pos+Vector2(8,0).rotated(yaw),Vector2(10,7),yaw,rust)
	for side in [-1,1]: h.draw_circle(pos+Vector2(13,side*11).rotated(yaw),2.35,Color("163041"))

func pad(p,i,hide):
	var strength=0.
	for wave in pulses:
		if wave[2]==i: strength=maxf(strength,exp(-(el-wave[1])*2.3))
	p+=Vector2(sin(el+i)*2,cos(el*.64+i)*4.)
	var r=46.+strength*9.
	var bright=Color("ffb868") if i%3==0 else Color("ffd5c9") if i%3==1 else Color("fff5dc")
	var glow=Color("ffcf6b") if strength>.02 else Color("70e8c2")
	h.draw_circle(p+Vector2(2,9),r,Color("0314267e"),true,-1,true)
	h.draw_circle(p,r,Color("24765c"),true,-1,true)
	h.draw_arc(p,r-2,1.,TAU+.84,54,Color("53ad81"),2.,true)
	for j in 11:
		var a=j*TAU/11.+el*.036+i
		h.rule(p,p+Vector2.from_angle(a)*(r-4),Color("99ec9d35"),1.6)
		ellipse(p+Vector2.from_angle(a)*19,Vector2(22,8),a,bright.darkened(.18))
	for j in 8:
		var a=j*TAU/8.-el*.06
		ellipse(p+Vector2.from_angle(a)*13,Vector2(16,7),a,bright)
	h.draw_circle(p,10,Color("ffb343"),true,-1,true)
	h.draw_circle(p,5,Color("fff2a3"),true,-1,true)
	if strength>.005:
		for j in 6: h.draw_circle(p,r+j*9,Color(glow,strength*.09),true,-1,true)
	if not hide:
		h.draw_circle(p+Vector2(0,67),15,Color("061929bf"))
		h.label(str(i+1),p.x,p.y+66,18,Color("f5e0bf"),.5)

func draw(hud,hide):
	h=hud
	h.draw_texture_rect(bg,Rect2(0,0,h.w,h.h),false)
	var offset=h.size*.5-Vector2(800,450)
	h.draw_set_transform(offset)
	for j in 220:
		var x=fposmod(j*167.17+13.*sin(el*.27+j),h.w)-offset.x
		var y=fposmod(j*89.41+3.*sin(j+el*.43),h.h)-offset.y
		var p=Vector2(x,y)
		h.rule(p,p+Vector2(8+14.*sin(j*7.),.64),Color("a7e3ef1c"),1.9)
	h.draw_set_transform(Vector2.ZERO)
	for i in 3:
		koi(i,el*.73+4,true)
		koi(i,el*.73+4,false)
	for i in 32:
		var p=Vector2((i*281)%1700-50,37+sin(i*72.)*50.)
		if i%2: p.y=900.-p.y
		ellipse(p+offset,Vector2(67,45),i*.46,Color("10443e") if i%3 else Color("20705b"))
	for i in 8: pad(PADS[i]+offset,i,hide)
	for wave in pulses:
		var age=el-wave[1]
		for k in 3:
			var r=age*91.-k*21.
			if r>0.: h.draw_arc(wave[0]+offset,r,0.,TAU,76,Color("d2ffdf",.51*exp(-age*1.4)),2.,true)
	for i in 54:
		var p=offset+Vector2((i*157)%1600+sin(el*.57+i)*28.,(i*87)%900+20*cos(el*.53+i))
		var a=.5+.42*sin(el*1.25+i)
		h.draw_circle(p,7,Color("ffe991",a*.14))
		h.draw_circle(p,2.3,Color("ffe787",a))
	if looping and not hide:
		for i in beats.size():
			h.draw_circle(offset+Vector2(524+24*i,736),7 if i==step else 4,Color("ffc061") if i==step else Color("65efc6") if beats[i]>=0 else Color("609797"))
