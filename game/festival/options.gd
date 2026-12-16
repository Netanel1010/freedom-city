extends RefCounted
const D=preload("res://festival/catalog.gd")

static func build(m):
	var g=m.g
	var f=g.fest
	var s=g.s
	var key=f.selected_event
	var ix=D.IDS.find(key)
	var wallet=g.t("Wallet   $%d","בארנק   $%d")%s.cash
	var board=g.t("Harbour Festival","פסטיבל הנמל")
	match g.mode:
		"festival":
			m.title=board
			for k in D.IDS: m.add("event_"+k,f.title(k))
			m.add("club",g.t("Pass & prizes","פרסים ואוספים"))
			m.add("tune",g.t("Car upgrades","שדרוגי רכב"))
			m.add("flat",g.t("Home upgrades","שדרוגי הבית"))
			m.add("play",g.t("Return to city","חזרה לעיר"))
			return true
		"detail":
			m.title=f.title(key)
			m.subtitle=f.text(D.ABOUT[ix])
			m.fields=[[g.t("Location","מקום"),f.text(D.LOCS[ix])],[g.t("Best","שיא"),D.stat(key,s.records[ix])]]
			if s.race or s.task!="":
				m.add("play",g.t("Resume current route","חזרה למסלול הפעיל"))
				m.add("cancel_trial" if s.race else "cancel_task",g.t("Cancel current route","ביטול המסלול הפעיל"))
			elif key!="hunt" or s.tokens!=255:
				m.add("begin",g.t("Start route","התחלת מסלול") if key in D.ROAD else g.t("Play now","משחק עכשיו"))
			if key in ["boat","hoop","fish"] and not s.race and s.task=="": m.add("nav_"+key,g.t("Set waypoint","סימון במפה"))
			if key=="fish": m.add("book",g.t("Fish collection","אוסף הדגים"))
		"event_pause":
			m.title=f.title(key)
			m.subtitle=g.t("Leaving ends this round without a prize.","עזיבה מסיימת את הסיבוב ללא פרס.")
			m.add("resume_event",g.t("Resume","המשך"),"ESC")
			m.add("leave_event",g.t("End round","סיום הסיבוב"))
			return true
		"score":
			var r=f.last
			m.title=g.t("New stamp!","חותמת חדשה!") if r.fresh else g.t("Personal best!","שיא אישי!") if r.record else g.t("Round over","הסיבוב הסתיים")
			m.subtitle=r.detail
			m.fields=[[f.title(key),D.stat(key,r.value)],[g.t("Reward","תגמול"),"+$%d     +%d XP"%[r.amount,r.xp]],[g.t("Pass","חותמות"),"%d / 9"%D.bits(s.stamps)]]
			m.add("begin",g.t("Play again","סיבוב נוסף"))
			m.add("festival",board)
			m.add("play",g.t("Return to city","חזרה לעיר"),"ESC")
			return true
		"club":
			m.title=g.t("Festival pass","כרטיס הפסטיבל")
			m.subtitle=g.t("Win once in each activity for a trophy at home. Complete all nine for gold trim and $400.","כל ניצחון ראשון מוסיף גביע בדירה. תשעה גביעים מזכים בעיטורי זהב לרכב וב־$400.")
			m.fields=[[g.t("Stamps","חותמות"),"%d / 9"%D.bits(s.stamps)],[g.t("Events won","ניצחונות"),s.wins],[g.t("Golden suns","שמשות זהב"),"%d / 8"%D.bits(s.tokens)],[g.t("Fish species","מיני דגים"),"%d / 6"%D.bits(s.fishbook)]]
			if s.festival_claimed: m.fields.append([g.t("Rank","דרגה"),g.t("Champion","אלוף הפסטיבל")])
			elif s.stamps==511: m.add("claim",g.t("Claim the grand prize","קבלת הפרס הגדול"),"+$400")
			m.add("book",g.t("Fish collection","אוסף הדגים"))
			if s.task!="": m.add("cancel_task",g.t("Cancel current route","ביטול המסלול הפעיל"))
		"book":
			m.title=g.t("Fishing log","יומן הדיג")
			m.subtitle=g.t("Try the rain and night for rare catches. Sell your fish at Tide Market.","בגשם ובלילה אפשר למצוא דגים נדירים. מכירה בשוק הים.")
			for i in 6:
				m.fields.append([f.text(D.FISH[i]),g.t("Caught","נתפס") if s.fishbook & (1<<i) else "—"])
			m.fields.append([g.t("Catch value","שווי השלל"),"$%d"%s.fish_value])
			if not s.reel: m.add("reel",g.t("Wide reel • Easier fishing","גלגלת רחבה • דיג קל יותר"),"$85")
			m.add("nav_market",g.t("Find Tide Market","ניווט לשוק הים"))
		"tune":
			m.title=g.t("Sola 22 • Workshop","סולה 22 • סדנה")
			m.subtitle=wallet
			m.fields=[[g.t("Top speed","מהירות מרבית"),"%d km/h"%roundi((24.+s.engine_level*4.)*3.6)],[g.t("Motor","מנוע"),"%d / 2"%s.engine_level]]
			m.add("paintshop",g.t("Paint shop","צביעת הרכב"),f.text(D.COLORS[s.paint_id]))
			if s.engine_level<2: m.add("motor",g.t("More power and speed","שיפור התאוצה והמהירות"),"$%d"%(125+s.engine_level*95))
			if not s.grip: m.add("grip",g.t("Sport tyres and brakes","צמיגי ספורט ובלמים"),"$95")
			else: m.fields.append([g.t("Sport tyres","צמיגי ספורט"),g.t("Installed","מותקן")])
			if not s.wing: m.add("wing",g.t("Rear spoiler","ספוילר אחורי"),"$70")
			else: m.fields.append([g.t("Rear spoiler","ספוילר אחורי"),g.t("Installed","מותקן")])
			m.add("nav_car",g.t("Find car","איתור הרכב"))
		"paintshop":
			m.title=g.t("Paint shop","צביעת הרכב")
			m.subtitle=wallet+g.t("    •    Hover to preview, click to buy","    •    מעבר לתצוגה מקדימה, לחיצה לרכישה")
			for i in D.COLORS.size():
				if s.paint_id!=i: m.add("coat_"+str(i),f.text(D.COLORS[i]),"$18")
		"flat":
			m.title=g.t("Apartment 22","דירה 22")
			m.subtitle=wallet
			if not s.gym: m.add("gym",g.t("Home gym • Faster sprint","ציוד כושר • ספרינט מהיר יותר"),"$155")
			else: m.fields.append([g.t("Home gym","ציוד כושר"),g.t("Ready","מוכן")])
			if not s.hi_fi: m.add("hi_fi",g.t("Sound system • Relax at home","מערכת שמע • מנוחה בבית"),"$120")
			else: m.fields.append([g.t("Sound system","מערכת שמע"),g.t("Ready","מוכנה")])
			m.add("nav_home",g.t("Find my apartment","ניווט לדירה"))
		_: return false
	m.add("back",g.t("Back","חזרה"),"ESC")
	return true
