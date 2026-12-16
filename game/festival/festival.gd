extends "res://festival/rounds.gd"

var selected_event="boat"
var last={}
var music_time=0.
var studio=preload("res://festival/showroom.gd").new()

func setup(game):
	g=game
	g.add_child(props)
	props.build()
	g.add_child(studio)
	studio.build()
	rng.randomize()

func sync():
	props.sync(s)
	g.car.model.customize(D.PAINT[s.paint_id],s.wing,s.festival_claimed)
	g.city.sync_state(s)

func text(pair):
	return pair[int(g.input.cfg.he)]

func title(key):
	return text(D.TITLES[D.IDS.find(key)])

func open_board():
	g.show_menu("festival")
	g.hud.selected=maxi(0,D.IDS.find(selected_event))

func details(key):
	selected_event=key
	g.show_menu("detail")

func action(key):
	if key.begins_with("event_"):
		details(key.trim_prefix("event_"))
		return true
	if key.begins_with("coat_"):
		var color=int(key.right(1))
		if color==s.paint_id or not g.pay(18): return true
		s.paint_id=color
		sync()
		g.save()
		g.audio.play("coin")
		g.show_menu("tune")
		g.toast(t("New paint applied","צבע הרכב עודכן"))
		return true
	match key:
		"festival": open_board()
		"begin": begin(selected_event)
		"resume_event": g.show_menu("event")
		"leave_event":
			cleanup()
			open_board()
		"cancel_task":
			clear_task()
			g.save()
			g.show_menu("play")
			g.toast(t("Route cancelled","המסלול בוטל"))
		"club","tune","paintshop","flat","book": g.show_menu(key)
		"claim":
			if s.festival_claimed or D.bits(s.stamps)<9: return true
			s.festival_claimed=true
			s.wing=true
			g.life.earn(400)
			s.xp+=120
			sync()
			g.audio.play("coin")
			g.save()
			g.toast(t("Champion • Gold trim and $400","אליפות הפסטיבל • עיטורי זהב ו־$400"))
		"sell_catch":
			if s.fish_value<=0: return true
			g.life.earn(s.fish_value)
			g.toast(t("Fresh catch sold   +$%d","השלל נמכר   +$%d")%s.fish_value)
			s.fish_value=0
			g.audio.play("coin")
			g.save()
		"motor","grip","wing","reel","hi_fi","gym":
			var cost={"motor":125+s.engine_level*95,"grip":95,"wing":70,"reel":85,"hi_fi":120,"gym":155}[key]
			if key=="motor":
				if s.engine_level>=2 or not g.pay(cost): return true
				s.engine_level+=1
			else:
				if s[key] or not g.pay(cost): return true
				s[key]=true
			sync()
			g.save()
			g.audio.play("coin")
			g.toast(t("Upgrade installed","השדרוג הותקן"))
			g.hud.selected=0
		"workout","listen":
			if key=="workout":
				if s.energy<10:
					g.toast(t("Get some rest first","קודם צריך לנוח"))
					return true
				g.life.advance(.5)
				s.energy-=7.
				s.xp+=8
			else:
				g.life.advance(.5)
				music_time=24.
				s.energy=minf(100.,s.energy+13.)
			s.joy=minf(100.,s.joy+18.)
			g.audio.play("coin")
			g.show_menu("play")
			g.toast(t("A little time for yourself","חצי שעה לעצמך"))
			g.save()
		_: return false
	return true

func begin(key):
	selected_event=key
	if s.isle and key in D.ROAD:
		g.toast(t("Take the ferry back first","יש לחזור קודם לעיר במעבורת"))
		return
	if s.task!="" or s.race:
		g.toast(t("Finish or cancel the active route first","צריך לסיים או לבטל קודם את המסלול הפעיל"))
		return
	if key in D.ROAD:
		if key=="hunt" and s.tokens==255: return
		s.task=key
		s.route_id=(s.task_count*5+s.day)%24
		s.task_count+=1
		s.leg=0
		s.target=""
		s.elapsed=0.
		g.show_menu("play")
		g.save()
		return
	prepare(key)

func cleanup():
	props.reset_round()
	g.car.visible=true
	g.folks.visible=true
	g.player.visible=not g.car.driving
	g.camera.snap=true
	g.camera.fov=72. if g.car.driving else 68.
	g.camera.follow(.016,g.player,g.car,s.inside)
	g.city.lighting(s.hour,0.)
	g.weather.tick(s,g.here(),g.city)

func result(won,value,cash,detail):
	if g.mode!="event" and s.task=="": return
	var road=s.task!=""
	var key=s.task if road else id
	if road: clear_task()
	else: cleanup()
	selected_event=key
	var ix=D.IDS.find(key)
	var first=won and not (s.stamps & (1<<ix))
	var previous=s.records[ix]
	var record=won and (previous==0 or (value<previous if D.timed(key) or key=="power" else value>previous))
	if record: s.records[ix]=maxi(1,value)
	var xp=0
	if won:
		var special=D.specials(s.day)
		if special & (1<<ix) and not (s.daily & (1<<ix)):
			s.daily|=1<<ix
			if s.daily==special:
				cash+=120
				detail+=t("  •  Daily trio +$120","  •  שלישייה יומית $120+")
		s.stamps|=1<<ix
		s.wins+=1
		s.rep+=int(first)
		xp=25 if first else 10
		cash+=20 if first else 0
		s.xp+=xp
		s.joy=minf(100,s.joy+8)
	if cash>0: g.life.earn(cash)
	if not road: g.life.advance(.35 if key!="brew" else .75)
	last={"id":key,"won":won,"fresh":first,"amount":cash,"xp":xp,"detail":detail,"record":record,"value":value}
	sync()
	g.audio.play("coin" if won else "door")
	g.show_menu("score")
	g.save()

func clear_task():
	s.task=""
	s.target=""
	s.leg=0
	s.elapsed=0.
	props.target.visible=false
	props.card.visible=false

func destination():
	match s.task:
		"run": return D.RUN[s.leg]
		"cab": return D.STOPS[(s.route_id+(3+s.route_id%3)*s.leg)%D.STOPS.size()]
		"relay": return g.PLACES[door()]
		"hunt": return D.TOKENS[D.next_token(s)]
	return Vector3.ZERO

func door():
	return D.DOORS[(s.route_id+s.leg*(1 if s.route_id%4<2 else 5))%6]

func jump_ring():
	return s.task=="run" and s.leg in [2,5]

func collect(i):
	if s.tokens & (1<<i): return
	s.tokens|=1<<i
	g.life.earn(12)
	s.xp+=5
	props.medals[i].visible=false
	var count=D.bits(s.tokens)
	s.records[D.IDS.find("hunt")]=count
	g.audio.play("coin")
	if count==8:
		if s.task=="hunt": clear_task()
		s.stamps|=1<<D.IDS.find("hunt")
		s.wins+=1
		s.rep+=1
		s.xp+=25
		g.life.earn(150)
		props.sync(s)
		g.toast(t("All eight suns!    +$162    +30 XP","כל שמונה השמשות!    +$162    +30 XP"))
	else:
		g.toast(t("Golden sun  %d / 8     +$12","שמש זהב  %d / 8     +$12")%count)
	g.save()

func handoff():
	if s.task!="relay" or g.car.driving or g.here().distance_to(destination())>4.2: return false
	if s.leg==2:
		result(true,maxi(1,int(s.elapsed*100)),75+(35 if s.elapsed<90 else 0),t("Three parcels delivered","שלוש החבילות נמסרו"))
	else:
		s.leg+=1
		g.audio.play("coin")
		g.toast(t("Parcel delivered   %d / 3","החבילה נמסרה   %d / 3")%s.leg)
		g.save()
	return true

func roam(dt):
	music_time=maxf(0.,music_time-dt) if s.inside else 0.
	props.tick(dt,g.city.is_night)
	props.card.visible=false
	props.target.visible=false
	if s.inside: return
	if not g.car.driving:
		for i in D.TOKENS.size():
			if g.here().distance_to(D.TOKENS[i])<1.68: collect(i)
	if s.task=="": return
	var p=destination()
	var distance=g.here().slide(Vector3.UP).distance_to(p)
	match s.task:
		"relay":
			s.elapsed+=dt
			props.target.visible=true
			props.target.position=p
			props.rider.visible=false
		"cab":
			props.target.visible=true
			props.target.position=p
			props.rider.visible=s.leg==0
			props.rider.position.x=1.96 if p.x>=0 else -1.96
			if s.leg==1: s.elapsed+=dt
			if g.car.driving and absf(g.car.speed)<1.25 and distance<3.85:
				if s.leg==0:
					s.leg=1
					s.start_health=s.condition
					g.audio.play("door")
					g.toast(t("Passenger aboard • Stop at the next marker","הנוסע עלה • עצירה בסימון הבא"))
					g.save()
				else:
					var tip=(18 if s.elapsed<=40 else 0)+(14 if s.condition>=s.start_health else 0)
					result(true,maxi(1,int(s.elapsed*100)),42+tip,t("Trip complete • Tip $%d","הנסיעה הסתיימה • טיפ $%d")%tip)
		"run":
			if s.leg>0: s.elapsed+=dt
			if s.elapsed>(75. if s.rules[3] else 46.):
				result(false,0,0,t("Time up • Try the corners again","הזמן נגמר • אפשר לנסות שוב"))
				return
			props.card.visible=true
			props.card.position=p+Vector3.UP*(2.04 if jump_ring() else 1.)
			props.card.rotation.y=g.camera.yaw
			if not g.car.driving and distance<1.68 and (not jump_ring() or g.here().y>.34):
				if s.leg+1==D.RUN.size():
					result(true,int(s.elapsed*100),56+maxi(0,int(36-s.elapsed)),t("Park circuit complete","הקפה מלאה של הפארק"))
				else:
					s.leg+=1
					g.audio.play("coin",.74+s.leg*.09)

func pinned():
	if s.task=="cab" and not g.car.driving: return g.car.position
	return destination()

func caption():
	match s.task:
		"cab":
			if not g.car.driving: return t("Taxi • Get in your car","מונית • להיכנס לרכב")
			if s.leg==0: return t("Stop in the pickup circle","לעצור בעיגול האיסוף")
			return t("Drop off • Stop the car   %.0f s","הורדה • לעצור בעיגול   %.0f שנ׳")%s.elapsed
		"relay":
			return "%d/3   •   "%(s.leg+1)+g.menus.place(door())+"    %.0f s"%s.elapsed
		"run":
			var text_line=t("Jump!","לקפוץ!") if jump_ring() else t("Run","ריצה")
			if g.car.driving: text_line=t("Exit your car","לצאת מהרכב")
			return text_line+"   %d/9     %.1f s"%[s.leg+1,(75. if s.rules[3] else 46.)-s.elapsed]
		"hunt":
			return text(D.CLUES[D.next_token(s)])+"   •   %d m"%int(destination().distance_to(g.here()))
	return ""
