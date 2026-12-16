extends RefCounted
const Adventure=preload("res://quay/data.gd")
const FestivalData=preload("res://festival/catalog.gd")
const START={
	"cash":86,"energy":88.,"food":82.,"joy":62.,"rep":0,"xp":0,
	"day":1,"hour":16.25,"snacks":1,"job":0,"sequence":0,"fuel":78.,"condition":100.,
	"inside":false,"ride":false,"pos":[-8.85,.04,18.8],"yaw":0.,"angle":0.,
	"auto":[-4.34,0.,11.85],"light":false,"km":0.,
	"met":[],"target":"","sales":0,"spent":0,"earned":0,"desk":0,"rested":0,
	"cart":false,"stock":0,"rate":1,"staff":false,"rent":0,"owned":false,
	"lamp":0,"last_sales":0,"last_income":0,"last_rent":0,"upgrade":false,"drives":0,"race":0,"time":0.,"best":0.,"visits":[],"shifts":0
}
var data=Adventure.init(FestivalData.init_state(START.duplicate(true)))
var paths={}
var path="A"

func reset():
	data=Adventure.init(FestivalData.init_state(START.duplicate(true)))
	path="A"
	paths={}

func store():
	paths[path]=data.duplicate(true)
	return {"active":path,"paths":paths.duplicate(true)}

func restore(saved):
	paths=saved.paths.duplicate(true)
	path=saved.active
	data=paths[path].duplicate(true)

func advance(hours):
	data.hour+=hours
	if data.rules[1]: data.energy=100.
	if data.rules[0]: data.food=100.
	if not data.rules[1]: data.energy=clampf(data.energy-hours*2.65,0.,100.)
	if not data.rules[0]: data.food=clampf(data.food-hours*3.15,0.,100.)
	data.joy=clampf(data.joy-hours*(.3 if data.food>12 else 1.7),0.,100.)
	var result=0
	while data.hour>=24.:
		data.hour-=24.
		data.last_rent=0
		if not data.owned and not data.rules[5]:
			var bill=mini(12,data.cash)
			spend(bill)
			data.rent+=bill
			data.last_rent=bill
			result-=bill
		if data.cart:
			var units=mini(data.stock,demand())
			var income=units*[8,11,15][data.rate] - (12 if data.staff else 0)
			data.last_sales=units
			data.last_income=income
			data.stock-=units
			data.sales+=units
			if income>=0: earn(income)
			else: spend(mini(data.cash,-income))
			result+=income
		data.day+=1
		data.daily=0
	return result

func earn(amount):
	data.cash+=amount
	data.earned+=amount

func spend(amount):
	if amount<0 or data.cash<amount: return false
	data.cash-=amount
	data.spent+=amount
	return true

func demand():
	return maxi(1,6+int(data.day*7)%5-2*data.rate+int(data.rep/4.)+(4 if data.staff else 0)+(3 if data.upgrade else 0))

func split():
	if paths.has("B"): return false
	paths["A"]=data.duplicate(true)
	paths["B"]=data.duplicate(true)
	path="B"
	data=paths.B.duplicate(true)
	return true

func swap():
	if not paths.has("B") or not paths.has("A"): return false
	paths[path]=data.duplicate(true)
	path="A" if path=="B" else "B"
	data=paths[path].duplicate(true)
	return true

func totals(d):
	return [d.cash,1+int(d.cart)+int(d.owned),d.xp,
		"%d • %s"%[d.day,current_time(d)],d.rep,"%d%%"%roundi((d.joy+d.energy+d.food)/3.)]

func cart_cost():
	return maxi(125,195-data.rep*12)

func price():
	return [8,6,9,7][int(data.day)%4]

func eat():
	if data.snacks<1 or data.food>=100: return false
	data.snacks-=1
	data.food=minf(100,data.food+33)
	data.joy=minf(100,data.joy+4)
	return true

func current_time(d=null):
	if d==null: d=data
	return "%02d:%02d"%[int(d.hour),int(d.hour*60.)%60]

static func valid_state(d):
	if not FestivalData.valid(d) or not Adventure.valid(d): return false
	for key in START:
		if not d.has(key): return false
		if typeof(START[key]) in [TYPE_FLOAT,TYPE_INT]:
			if typeof(d[key]) not in [TYPE_FLOAT,TYPE_INT] or not is_finite(d[key]) or abs(d[key])>1e8: return false
			if typeof(START[key])==TYPE_INT:
				if d[key]!=floor(d[key]) or (d[key]<0 and key!="last_income"): return false
				d[key]=int(d[key])
		elif typeof(START[key])!=typeof(d[key]): return false
	for field in ["pos","auto"]:
		if d[field].size()!=3: return false
		for coordinate in d[field]:
			if typeof(coordinate) not in [TYPE_FLOAT,TYPE_INT] or not is_finite(coordinate) or abs(coordinate)>200: return false
		var indoor=field=="pos" and d.inside
		if field=="pos" and d.isle:
			if abs(d.pos[0]-166)>12.5 or abs(d.pos[2]+128)>12.5 or d.pos[1]<-.3 or d.pos[1]>10: return false
			continue
		if abs(d[field][0]+(150 if indoor else 0))>(6.3 if indoor else 97.) or abs(d[field][2])>(4.86 if indoor else 84.): return false
		if d[field][1]<-.3 or d[field][1]>10: return false
	for field in ["energy","joy","food","condition","fuel"]:
		if d[field]<0 or d[field]>100: return false
	for entry in d.met+d.visits:
		if not entry is String: return false
	return d.hour>=0 and d.hour<24 and d.lamp<=2 and d.job<=4 and d.sequence<4 and d.rate<=2 and d.race<=7 and not (d.inside and d.ride) and d.target in ["","home","park","pier","cafe","market","garage","car","hoop","fish","boat","yard","dock"]
