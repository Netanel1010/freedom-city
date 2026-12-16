extends RefCounted
const PLACES=preload("res://city/district.gd").PLACES

const GATES=[Vector3(-70,0,-32),Vector3(-36,0,-60),Vector3(0,0,-32),Vector3(36,0,0),Vector3(70,0,34),Vector3(33,0,60),Vector3(0,0,30)]
const NOTES=[0,2,1,0]
const PITCH=[.75,1.,1.25]

func checkpoint(s):
	return GATES[s.race-1]

func trial_update(life,car,dt):
	var s=life.data
	if s.race==0 or not car.driving: return ""
	if s.race>1: s.time+=dt
	if s.time>55.:
		s.race=0
		s.time=0.
		return "fail"
	if car.position.distance_to(checkpoint(s))>=5.3: return ""
	if s.race==GATES.size():
		var first=s.best==0.
		if first or s.time<s.best: s.best=s.time
		life.earn(90 if first else 25)
		s.xp+=15
		s.race=0
		return "win"
	s.race+=1
	return "gate"

func objective(s):
	if s.race>0: return "gate"
	if s.target!="": return s.target
	if s.inside: return "exit"
	return ["cafe","pier","market","park",""][s.job]

func complete(life,contacts):
	var s=life.data
	if s.job!=1: return 0
	s.job=2
	s.target=""
	var amount=64 if contacts else 96
	life.earn(amount)
	s.xp+=35
	s.rep+=4 if contacts else 1
	s.joy=minf(100.,s.joy+9)
	return amount
