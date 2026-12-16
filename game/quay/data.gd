extends RefCounted
const MATERIALS=[["Wood","עץ"],["Stone","אבן"],["Fruit","פרי"],["Boards","לוחות"],["Prism","בדולח"]]
const NODES=[
	[-8.85,15.6,0],[-8.9,10.3,1],[-8.9,4.3,2],[9,30,0],[10,40,1],[32,43,2],
	[38,35,0],[48,22,1],[66,12,0],[83,15,2],[83,-7,0],[92,-20,1],[83,-41,2],
	[45,-21,1],[25,-29,0],[28,-42,2],[-49,-54,0],[-65,-35,2],[-69,49,1],
	[156,-119,4],[173,-132,4],[168,-137,2],[177,-118,0],[160,-120,1]]
const FRIENDS=[[-9.1,-.5,0],[30,31,1],[87,-38,2],[167,-130,3]]
const NAMES=[["Pip","פיפ"],["Sorrel","חמציץ"],["Foam","קצף"],["Nova","נובה"]]
const PIECES=[
	["Nest","קן לחבר",[0,1,0,1,0]],
	["Berry patch","ערוגת פירות",[1,0,1,0,0]],
	["Fence","גדר",[1,0,0,0,0]],
	["Bench","ספסל",[0,0,0,1,0]],
	["Cabin","בקתת עץ",[0,2,0,3,0]],
	["Tide lamp","מנורת גאות",[0,1,0,0,1]],
	["Mist collector","משאבת ערפל",[0,2,0,1,1]]]
const START={"lesson":0,"supply":[0,0,0,0,0],"picked":[],"bonds":[0,0,0,0],"built":[],"restored":false,"isle":false,"found":false,"treads":false,"gathered":0,"crafts":0,"tide":0.,"guided":true,"rules":[0,0,0,0,0,0,0,0],"phase":0}
const FREE=[1,1,1,1,1,1,1,1]
const DOCK=Vector3(93,0,-35)
const LAND=Vector3(165,0,-116)
const YARD=Vector3(22,0,40)

static func init(d):
	d.merge(START.duplicate(true))
	return d

static func whole(x,limit):
	return typeof(x) in [TYPE_INT,TYPE_FLOAT] and x>=0 and x<=limit and x==floor(x)

static func valid(d):
	if not d is Dictionary:return false
	if not d.has("lesson"): d.lesson=10
	if not whole(d.lesson,10):return false
	for k in START:
		if not d.has(k): return false
		if typeof(START[k])==TYPE_INT:
			if not whole(d[k],10000000): return false
			d[k]=int(d[k])
		elif typeof(START[k])==TYPE_FLOAT:
			if typeof(d[k]) not in [TYPE_INT,TYPE_FLOAT] or not is_finite(d[k]) or d[k]<0 or d[k]>1e8: return false
		elif typeof(d[k])!=typeof(START[k]): return false
	if d.supply.size()!=5 or d.bonds.size()!=4 or d.rules.size()!=8 or d.built.size()>80 or d.picked.size()>NODES.size(): return false
	for key in ["supply","bonds","rules","picked"]:
		for i in d[key].size():
			if not whole(d[key][i],{"rules":2,"picked":NODES.size()-1,"bonds":3,"supply":1e7}[key]): return false
			d[key][i]=int(d[key][i])
	var occupied={}
	for a in d.built:
		if not a is Array or a.size()!=5: return false
		for i in 5:
			if not whole(a[i],[6,7,6,3,4][i]): return false
			a[i]=int(a[i])
		var cell=Vector2i(a[1],a[2])
		if occupied.has(cell): return false
		occupied[cell]=true
	return not d.isle or (d.restored and not d.inside and not d.ride)

static func site(a):
	return Vector3(14.+2.25*a[1],0,33.+2.25*a[2])

static func stock(d,cost,sign):
	for i in 5:
		if d.supply[i]+sign*cost[i]<0: return false
	for i in 5: d.supply[i]+=sign*cost[i]
	return true
