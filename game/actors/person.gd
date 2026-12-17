extends "res://city/geometry.gd"
var eyes=[]
var hips
var chest
var head
var legs=[]
var knees=[]
var arms=[]
var elbows=[]
var phase=0.
var blend=0.
var lower=0.
var has_pack=false
var shade

func build(coat="e86a32",pants="25334b",skin="bc7957",hair="352739",player=false,hat=false):
	has_pack=player
	var cream="fff0cd"
	hips=joint(Vector3(0,.91,0))
	chest=joint(Vector3(0,.04,0),hips)
	base=chest
	# Rounded windbreaker with a contrasting yoke and standing collar.
	part("stem",Vector3(0,.246,0),Vector3(.52,.47,.334),coat,Vector3(PI,0,0))
	ball(Vector3(0,.439,0),Vector3(.584,.246,.34),coat)
	tube(Vector3(0,.518,0),.265,.124,coat)
	ball(Vector3(0,.028,0),Vector3(.459,.215,.341),pants)
	tube(Vector3(0,.588,0),.18,.18,skin)
	box(Vector3(0,.264,-.163),Vector3(.02,.49,.02),"333946")
	if player:
		ball(Vector3(0,.44,.005),Vector3(.606,.208,.35),cream)
		ball(Vector3(0,.495,.077),Vector3(.439,.17,.34),coat)
		box(Vector3(0,.247,.205),Vector3(.361,.418,.216),"193c4b")
		ball(Vector3(0,.422,.20),Vector3(.393,.21,.239),"214856")
		box(Vector3(0,.174,.326),Vector3(.314,.185,.079),"315e6a")
		box(Vector3(0,.221,.367),Vector3(.31,.015,.014),"efa752")
		box(Vector3(0,.368,.319),Vector3(.112,.087,.019),"ffb44e")
		for i in 3:
			box(Vector3((i-1)*.028,.367,.334),Vector3(.013,.05,.006),"284051",Vector3(0,0,-.36))
	head=joint(Vector3(0,.69,-.018),chest)
	base=head
	ball(Vector3(0,.03,0),Vector3(.342,.408,.338),skin)
	ball(Vector3(0,-.043,-.021),Vector3(.302,.265,.314),skin)
	ball(Vector3(0,.131,.017),Vector3(.374,.272,.376),hair)
	ball(Vector3(0,.051,.113),Vector3(.339,.279,.17),hair)
	for i in (0 if hat else 7):
		ball(Vector3((i-3)*.043,.191+.032*sin(i*.7),-.088),Vector3(.123,.138,.166),hair)
	if hat:
		ball(Vector3(0,.163,0),Vector3(.416,.273,.413),coat)
		ball(Vector3(0,.125,-.17),Vector3(.39,.044,.28),coat)
	ball(Vector3(0,-.019,-.18),Vector3(.058,.079,.052),skin)
	ball(Vector3(0,-.082,-.165),Vector3(.081,.014,.014),"854942")
	for k in [-1,1]:
		base=head
		ball(Vector3(.167*k,-.013,0),Vector3(.055,.108,.071),skin)
		var eye=ball(Vector3(.062*k,.016,-.163),Vector3(.038,.051,.026),"241f30")
		eyes.append(eye)
		if player:
			ball(Vector3(.062*k+.005,.025,-.175),Vector3(.011,.012,.006),"fff9e8")
			ball(Vector3(.038*k,-.078,-.166),Vector3(.024,.012,.014),"854942",Vector3(0,0,.51*k))
		ball(Vector3(.065*k,.065,-.157),Vector3(.071,.02,.018),hair)
		base=chest
		if player:
			ball(Vector3(.177*k,.337,.0),Vector3(.074,.465,.37),"21404d",Vector3(0,0,-k*.19))
		var arm=joint(Vector3(k*.296,.418,0),chest)
		arms.append(arm)
		base=arm
		ball(Vector3(0,-.124,0),Vector3(.194,.417,.21),coat)
		if player:
			tube(Vector3(0,-.131,0),.222,.081,cream)
			tube(Vector3(0,-.176,0),.218,.02,"184052")
		var fore=joint(Vector3(0,-.289,0),arm)
		elbows.append(fore)
		base=fore
		ball(Vector3(0,-.112,0),Vector3(.168,.388,.17),coat)
		tube(Vector3(0,-.244,0),.146,.069,pants)
		ball(Vector3(0,-.329,0),Vector3(.123,.19,.139),skin)
		var leg=joint(Vector3(k*.123,-.027,0),hips)
		legs.append(leg)
		base=leg
		ball(Vector3(0,-.174,0),Vector3(.23,.55,.266),pants)
		var knee=joint(Vector3(0,-.404,0),leg)
		knees.append(knee)
		base=knee
		ball(Vector3(0,-.168,.005),Vector3(.178,.49,.197),pants)
		tube(Vector3(0,-.335,0),.159,.08,"36445a")
		ball(Vector3(0,-.391,-.052),Vector3(.191,.182,.354),"253048")
		ball(Vector3(0,-.44,-.056),Vector3(.199,.093,.363),cream)
		box(Vector3(k*.092,-.384,-.059),Vector3(.015,.035,.123),coat,Vector3(.18,0,0))
	base=null
	if player:batch_rig()

func batch_rig():
	for joint_node in [hips,chest]+legs+knees+arms+elbows:
		MeshBatches.merge(joint_node,joint_node.get_children())
	MeshBatches.merge(head,head.get_children().filter(func(n):return not n in eyes))

func animate(dt,speed,duck=false,air=false):
	blend=lerpf(blend,minf(speed*.26,1.),1.-exp(-dt*14))
	lower=lerpf(lower,1. if duck else 0.,1.-exp(-dt*12))
	phase+=dt*(1.9+minf(11.,speed*1.66+blend*2.8))
	var run=clampf((speed-3.)*.26,0.,1.)
	hips.position.y=.91+absf(sin(phase))*.073*blend+.008*sin(phase)-lower*.28
	chest.rotation.x=-(run*.19+.08*blend+lower*.31)
	chest.rotation.y=sin(phase)*blend*.165
	head.rotation.y=-chest.rotation.y*.72+.08*sin(phase*.5)*(1.-blend)
	for i in 2:
		var side=i*2.-1.
		var wave=sin(phase)*side*blend
		var knee=maxf(0.,-cos(phase)*side)*blend*(.62+run*.55)
		legs[i].rotation.x=wave*(.56+run*.38)+.11*blend+lower*.78
		knees[i].rotation.x=-knee-lower*1.41
		arms[i].rotation.z=side*(.095+run*.12)
		arms[i].rotation.x=-wave*(.56+run*.21)-.17-run*.38
		elbows[i].rotation.x=.31+blend*.35+run*.67
		if air:
			legs[i].rotation.x=.38+side*.42
			knees[i].rotation.x=-.72
			arms[i].rotation.z=side*.85
