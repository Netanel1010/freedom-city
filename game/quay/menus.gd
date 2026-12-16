extends RefCounted
const D=preload("res://quay/data.gd")
const RULES=[["Hunger","רעב"],["Energy use","צריכת אנרגיה"],["Resources","משאבים"],["Festival timing","קצב אתגרים"],["Weather","מזג אוויר"],["Economy","כלכלה"],["Day length","אורך היום"],["Impact damage","נזק מתאונות"]]
const VALUES=[
	[["On","פעיל"],["Off","כבוי"]],[["On","פעיל"],["Off","כבוי"]],
	[["Normal","רגיל"],["Abundant","שופע"]],[["Normal","רגיל"],["Relaxed","נינוח"]],
	[["Natural","טבעי"],["Clear","בהיר"],["Rain","גשם"]],
	[["Standard","רגילה"],["Rent free","ללא שכר דירה"]],
	[["20 min","20 דקות"],["40 min","40 דקות"],["10 min","10 דקות"]],
	[["On","פעיל"],["Off","כבוי"]]]

static func build(m):
	var g=m.g
	var a=g.adv
	var s=g.s
	var he=int(g.input.cfg.he)
	var bag=[]
	for i in 5: bag.append(D.MATERIALS[i][he]+" "+str(s.supply[i]))
	var inv="   •   ".join(bag)
	match g.mode:
		"rules":
			m.title=g.t("Free Life","חיים חופשיים")
			m.subtitle=g.t("Choose a preset or edit one rule. Changes save in this life.","בוחרים מצב או משנים כלל בנפרד. השינויים נשמרים במסלול החיים הנוכחי.")
			m.add("relax",g.t("Free Life • Apply all","חיים חופשיים • החלת כל ההקלות"))
			m.add("standard",g.t("Standard • Reset rules","חזרה לכללים הרגילים"))
			for i in 8: m.add("rule_"+str(i),a.pair(RULES[i]),a.pair(VALUES[i][s.rules[i]]))
			m.add("play",g.t("Return to city","חזרה לעיר"),"Esc")
			return true
		"workshop":
			m.title=g.t("Sunyard • Field kit","חצר השמש • סדנה")
			m.subtitle=inv
			if s.lesson==8 and g.here().distance_to(D.YARD)<=4. and not g.car.driving:
				m.add("piece_0",g.t("Build Pip’s nest","בניית קן לפיפ"),g.t("1 board + 1 stone","לוח ואבן"))
			m.add("craft",g.t("Make 2 boards","יצירת שני לוחות"),g.t("2 wood","2 עצים"))
			m.add("plans",g.t("Build in Sunyard","בנייה בחצר השמש"),str(s.built.size()))
			m.add("journal",g.t("Field journal","יומן מסע"))
			if not s.isle:
				m.add("nav_yard",g.t("Find Sunyard","ניווט לחצר השמש"))
				m.add("nav_dock",g.t("Find the old pier","ניווט למזח הישן"))
			m.add("guide",g.t("Adventure hints","רמזי המסע"),g.t("On","פעיל") if s.guided else g.t("Off","כבוי"))
			if s.found and not s.treads: m.add("engine_prism",g.t("Prism wheels • Less fuel","גלגלי בדולח • חיסכון בדלק"),g.t("2 stone, 1 board, 1 prism","2 אבנים, לוח ובדולח"))
			m.add("take_picture",g.t("Take a postcard","צילום גלויה"))
			m.add("dusk",g.t("Arts at the pier","יצירה על המזח"))
		"plans":
			m.title=g.t("Plans • Sunyard","תוכניות • חצר השמש")
			m.subtitle=inv
			for i in D.PIECES.size():
				if i>=5 and not s.found: continue
				var row=D.PIECES[i]
				var cost=[]
				for k in 5:
					if row[2][k]>0: cost.append(str(row[2][k])+" "+D.MATERIALS[k][he])
				m.add("piece_"+str(i),row[he]," + ".join(cost))
			if s.built: m.add("piece_7",g.t("Remove and refund","פירוק והחזרת חומרים"))
		"journal":
			m.title=g.t("Field journal","יומן מסע")
			m.subtitle=g.t("Make a nest for Pip. Fruit grows when you gather or water. Repair the pier to explore beyond the lighthouse.","בנו קן לפיפ. פירות צומחים באיסוף ובהשקיה. תיקון המזח פותח נתיב אל מעבר למגדלור.")
			for i in 4:
				m.fields.append([a.pair(D.NAMES[i]) if s.bonds[i] else "?",g.t("Friends","חברים") if s.bonds[i] else [g.t("Mare Street","רחוב מארה"),g.t("Sunyard","חצר השמש"),g.t("Old pier","המזח הישן"),g.t("Past the tide","מעבר לים")][i]])
			m.fields.append([g.t("Ferry","מעבורת"),g.t("Open","פעילה") if s.restored else g.t("Needs repair","טעונה תיקון")])
			if s.found:m.fields.append([g.t("Prism plans","תוכניות בדולח"),g.t("Unlocked","נפתחו")])
		"dock":
			m.title=g.t("Echo Line • Pier 7","קו ההד • רציף 7")
			m.subtitle=inv
			if s.restored: m.add("cross",g.t("Sail home","הפלגה לעיר") if s.isle else g.t("Visit Echo Isle","הפלגה לאי ההד"))
			else:
				m.add("fix",g.t("Restore the pier","שיקום המזח"),g.t("2 boards + 2 stone","2 לוחות + 2 אבנים"))
				m.add("workshop",g.t("Craft boards","יצירת לוחות"))
		_:return false
	m.add("back",g.t("Back","חזרה"),"Esc")
	return true
