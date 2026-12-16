extends RefCounted
const Journey=preload("res://quay/menus.gd")
const FestivalOptions=preload("res://festival/options.gd")
var g
var title
var subtitle
var options
var fields
const NAMES={
	"ferry":["Echo ferry","מעבורת ההד"],"gather":["Collect","איסוף"],"befriend":["Offer fruit / greet","פרי או ברכת שלום"],"grow":["Water patch","השקיה"],"harvest":["Harvest fruit","קטיף פירות"],
	"yard":["Sunyard","חצר השמש"],"dock":["Echo pier","מזח ההד"],
	"listen":["Play music","האזנה למוזיקה"],"workout":["Train","אימון כושר"],
	"handoff":["Deliver parcel","מסירת חבילה"],"festival":["Harbour Festival","פסטיבל הנמל"],
	"fish":["Pier fishing","דיג בטיילת"],"boat":["Wake circuit","מרוץ סירות"],"hoop":["Sunset hoops","כדורסל חופים"],
	"home":["Mare • Apartment 22","מארה • דירה 22"], "cafe":["Sol Coffee","קפה סול"],
	"pier":["Harbour light","המגדלור"], "park":["Tides Park","פארק הגאות"],
	"garage":["Spark Auto","מוסך ספארק"], "market":["Tide Market","שוק הים"],
	"desk":["Studio desk","עמדת העבודה"],"exit":["Return to the street","יציאה לרחוב"],
	"bed":["Rest for 8 hours","מנוחה של 8 שעות"],"car":["My car","הרכב שלי"],
	"talk":["Talk","שיחה"],"business":["Quay Coffee","עגלת הקפה"]
}
const ACTIONS=[
	["Forward","קדימה"],["Reverse","אחורה"],["Left","שמאלה"],["Right","ימינה"],
	["Sprint","ספרינט"],["Jump / brake","קפיצה / בלם יד"],["Interact","פעולה"],["Vehicle","רכב"],
	["Camera","מצלמה"],["Map","מפה"],["Bag","תיק"],["Crouch","כיפוף"],
	["Walk","הליכה"],["Headlights","פנסים"],["Parallel Lives","חיים מקבילים"],
	["FPS counter","מונה FPS"],["Festival","פסטיבל"],["Field kit","סדנה"],["Frame statistics","נתוני ביצועים"]]

func t(a,b):
	return g.t(a,b)

func place(id):
	if not id in NAMES: return ""
	return NAMES[id][1 if g.input.cfg.he else 0]

func add(id,label,value=""):
	options.append([id,label,str(value)])

func cycle(key,values):
	var cfg=g.input.cfg
	cfg[key]=values[(values.find(cfg[key])+1)%values.size()]

func change(key):
	var c=g.input.cfg
	match key:
		"he","fullscreen","sync","show_fps","motion","detail","assist": c[key]=not c[key]
		"text":cycle(key,[100,115,130])
		"look": cycle(key,[.5,.75,1.,1.25,1.5,2.,2.5])
		"quality":
			g.scaling.select(-2 if c.quality==3 else c.quality+1)
		"auto_mode": cycle(key,[0,1,2])
		"target": cycle(key,[30,60,120,144,165,0])
		"scale": cycle(key,[.375,.5,.67,.75,.85,1.])
		"limit": cycle(key,[30,60,75,90,120,144,165,170,180,240,360,0])
		"shadow": cycle(key,[0,1,2,3])
		"defaults":
			g.input.keys=g.input.DEFAULTS.duplicate()
			g.input.apply_keys()
		_: cycle(key,[.0,.1,.2,.3,.4,.5,.6,.7,.8,.9,1.])
	if key in ["scale","shadow","quality"]:c.auto_mode=0
	g.scaling.reset()
	g.input.save_options()
	if key!="show_fps": g.graphics()

func build():
	var s=g.s
	var c=g.input.cfg
	var id=g.mode
	title=place(id)
	subtitle=""
	options=[]
	fields=[]
	var cash="$%d"%s.cash
	if Journey.build(self):return
	if FestivalOptions.build(self): return
	match id:
		"title":
			if g.slots.has(0): add("load_0",t("Continue","המשך משחק"))
			add("new",t("New game","משחק חדש"))
			add("free",t("Free Life","חיים חופשיים"),t("Rules","כללי משחק"))
			if not g.slots.is_empty(): add("load",t("Load game","טעינת משחק"))
			add("settings",t("Settings","הגדרות"))
			if not g.web.WEB and g.slots.is_empty(): add("import_file",t("Import save","ייבוא שמירה"),"JSON")
			add("quit",t("Return to website","חזרה לאתר") if g.web.WEB else t("Exit to desktop","יציאה לשולחן העבודה"))
		"confirm":
			title=t("A new life","התחלה חדשה")
			subtitle=t("Starting over replaces the autosave. Manual saves stay available.","משחק חדש יחליף את השמירה האוטומטית. השמירות הידניות יישארו זמינות.")
			add("start",t("Start a new game","התחלת משחק חדש"))
		"pause":
			title=t("Paused","הפסקה")
			subtitle=t("South Quay   /   Day %d","רציף דרום   /   יום %d")%s.day+"     "+g.life.current_time()
			add("play",t("Resume","חזרה למשחק"),"ESC")
			add("free",t("Free Life","חיים חופשיים"))
			add("workshop",t("Field kit","סדנה"),g.input.key("craft"))
			add("festival",t("Harbour Festival","פסטיבל הנמל"),g.input.key("festival"))
			add("save",t("Save game","שמירת משחק"))
			add("load",t("Load game","טעינת משחק"))
			add("settings",t("Settings","הגדרות"))
			add("lives",t("Parallel Lives","חיים מקבילים"),g.input.key("lives"))
			add("title",t("Save and return to title","שמירה וחזרה לתפריט הראשי"))
			add("lesson",t("Skip first steps","דילוג על ההדרכה") if s.lesson<10 else t("Replay first steps","הדרכה מחדש"),"F1")
			add("quit",t("Save and exit","שמירה ויציאה"))
		"load","save":
			title=t("Save game","שמירה") if id=="save" else t("Load game","טעינת משחק")
			subtitle=t("Saved locally on this computer","שמירה מקומית במחשב הזה")
			for n in 4:
				if id=="save" and n==0: continue
				if id=="load" and not g.slots.has(n): continue
				var label=t("Autosave","שמירה אוטומטית") if n==0 else t("Slot %d","מקום %d")%n
				var value=t("Empty","פנוי")
				if g.slots.has(n):
					var d=g.slots[n]
					value=t("Day %d   %s   $%d","יום %d   %s   $%d")%[d.day,g.life.current_time(d),d.cash]
				add(id+"_"+str(n),label,value)
			if not g.web.WEB:
				if id=="load": add("import_file",t("Import save","ייבוא שמירה"),"JSON")
				else: add("export_file",t("Export save","ייצוא שמירה"),"JSON")
			if options.is_empty(): subtitle=t("No readable saves","אין שמירות תקינות")
		"settings":
			title=t("Settings","הגדרות")
			subtitle=t("Select a value to change it","בחירה בערך מחליפה אותו")
			add("set_he","שפה   /   Language","עברית" if c.he else "English")
			add("set_look",t("Mouse sensitivity","רגישות עכבר"),"%.2f ×"%c.look)
			add("bindings",t("Key bindings","מיפוי מקשים"))
			add("video",t("Graphics","גרפיקה"))
			add("sound",t("Audio","שמע"))
			add("set_text",t("Text size","גודל טקסט"),str(c.text)+"%")
			add("set_assist",t("Level camera while walking","יישור מצלמה בהליכה"),t("On","פעיל") if c.assist else t("Off","כבוי"))
		"video":
			title=t("Graphics","גרפיקה")
			var grades=[t("Potato","חסכוני במיוחד"),t("Very low","נמוכה מאוד"),t("Low","נמוכה"),t("Medium","בינונית"),t("High","גבוהה"),t("Ultra","מרבית")]
			var yes=t("On","פעיל")
			var no=t("Off","כבוי")
			if not g.web.WEB: add("set_fullscreen",t("Fullscreen","מסך מלא"),yes if c.fullscreen else no)
			add("set_quality",t("Quality","איכות"),grades[c.quality+2])
			add("set_auto_mode",t("Auto quality","איכות אוטומטית"),[t("Manual","ידנית"),t("Calibrate","כיול"),t("Adaptive","מתמשכת")][c.auto_mode])
			add("set_target",t("Target FPS","יעד פריימים"),str(c.target) if c.target else t("Unlimited","ללא הגבלה"))
			add("set_motion",t("Motion effects","אפקטי תנועה"),yes if c.motion else no)
			add("set_scale",t("Resolution scale","קנה מידה"),"%d%%"%roundi(c.scale*100))
			add("set_limit",t("Frame limit","הגבלת פריימים"),c.limit if c.limit else no)
			add("set_show_fps",t("Show FPS","הצגת FPS")+"   ["+g.input.key("fps")+"]",yes if c.show_fps else no)
			if not g.web.WEB: add("set_sync",t("Vertical sync","סנכרון אנכי"),yes if c.sync else no)
			add("set_shadow",t("Shadows","צללים"),[no,"Low","Medium","High"][c.shadow])
		"sound":
			title=t("Sound","שמע")
			for item in [["master","Master","עוצמה כללית"],["weather","Weather","מזג אוויר"],["vehicles","Vehicles","כלי רכב"],["music","Music","מוזיקה"],["effects","Effects","אפקטים"],["ambient","Ambience","סביבה"]]:
				add("set_"+item[0],t(item[1],item[2]),"%d%%"%roundi(c[item[0]]*100))
		"bindings":
			title=t("Key bindings","מיפוי מקשים")
			subtitle=t("Press a new key • Esc cancels","לחיצה על מקש חדש לשינוי, Esc לביטול") if g.waiting else t("Select an action to assign a key","יש לבחור פעולה כדי לשנות מקש")
			var i=0
			for key in g.input.keys:
				add("bind_"+key,t(ACTIONS[i][0],ACTIONS[i][1]),"..." if key==g.waiting else g.input.key(key))
				i+=1
			add("set_defaults",t("Restore defaults","שחזור ברירת מחדל"))
		"map":
			title=t("South Quay","רציף דרום")
			subtitle=t("Choose a destination","בחירת יעד לניווט")
			for dest in ["home","cafe","pier","park","market","garage","car"]:
				add("nav_"+dest,place(dest))
			if s.target!="": add("nav_",t("Clear waypoint","ביטול היעד"))
		"bag":
			title=t("Day pack","התיק שלי")
			subtitle=t("Focaccia × %d","פוקצ׳ה × %d")%s.snacks
			if s.job==1: subtitle+=t("    /    Lighthouse parcel","    /    משלוח למגדלור")
			for i in 4:
				subtitle+="   •   "+g.adv.pair(g.adv.D.MATERIALS[i])+" "+str(s.supply[i])
			fields=[[t("Wallet","ארנק"),cash],[t("Reputation","מוניטין"),str(s.rep)],[t("Experience","ניסיון"),str(s.xp)+" XP"],[t("Joy","אושר"),"%d%%"%s.joy]]
			add("workshop",t("Field kit","סדנה"),g.input.key("craft"))
			add("festival",t("Harbour Festival","פסטיבל הנמל"),g.input.key("festival"))
			if s.task!="": add("cancel_task",t("Cancel route","ביטול המסלול"))
			if s.snacks>0: add("eat",t("Eat focaccia","אכילת פוקצ׳ה"),"+33")
			add("assets",t("Assets & milestones","נכסים והישגים"))
			add("map",t("City map","מפת העיר"),g.input.key("map"))
			if s.race>0: add("cancel_trial",t("Cancel Quay Run","ביטול מרוץ הרציף"))
			add("business",t("Coffee cart","עגלת קפה"))
			add("lives",t("Parallel Lives","חיים מקבילים"),g.input.key("lives"))
		"lives":
			title=t("Parallel Lives","חיים מקבילים")
			if not g.life.paths.has("B"):
				subtitle=t("Create a second life from this moment. You can switch between both paths at any time.","יצירת חיים נוספים מרגע זה. אפשר לעבור בין שני המסלולים בכל עת.")
				add("split",t("Branch into life B","יצירת מסלול ב׳"),"A   /   B")
			else:
				subtitle=t("Playing %s • Based on this game only","מסלול נוכחי %s • תוצאות במשחק בלבד")%g.life.path
				var left=g.life.totals(s if g.life.path=="A" else g.life.paths.A)
				var right=g.life.totals(s if g.life.path=="B" else g.life.paths.B)
				var captions=[t("Wallet","כסף"),t("Assets","נכסים"),t("Experience","ניסיון"),t("Day • Time","יום • שעה"),t("Reputation","מוניטין"),t("Quality of life","איכות חיים")]
				fields.append(["","A","B"])
				for n in captions.size():
					fields.append([captions[n],str(left[n]),str(right[n])])
				add("swap",t("Switch to the other life","מעבר למסלול השני"),"B" if g.life.path=="A" else "A")
		"business":
			title=t("Quay coffee","עגלת קפה")
			if s.cart:
				subtitle=t("Sales settle at midnight • Wallet ","מכירות בכל חצות • בארנק ")+cash
				fields=[[t("Stock","מלאי"),s.stock],[t("Demand today","ביקוש היום"),g.life.demand()],[t("Last night","בלילה האחרון"),"$%d"%s.last_income]]
				add("order",t("Order 10 servings","הזמנת 10 מנות"),"$40")
				add("price",t("Set selling price","שינוי מחיר מכירה"),"$%d"%[8,11,15][s.rate])
				add("staff",t("End shift contract","סיום העסקה") if s.staff else t("Hire a barista","העסקת בריסטה"),"$12 / "+t("day","יום"))
				if not s.upgrade: add("upgrade",t("Faster grinder • +3 demand","מטחנה מהירה • ביקוש +3"),"$135")
			else:
				subtitle=t("Open a coffee cart on the boardwalk. Includes 12 servings. Reputation reduces the cost.","פתיחת עגלה בטיילת עם מלאי של 12 מנות. מוניטין גבוה מוזיל את המחיר.")
				add("open_cart",t("Open a coffee cart","הקמת עסק"),"$%d"%g.life.cart_cost())
		"assets":
			title=t("Assets","נכסים")
			subtitle=t("Apartment 22 • Owned","דירה 22 • בבעלותך") if s.owned else t("Apartment 22 • Rent $12 each night","דירה 22 • שכירות של $12 ללילה")
			fields=[["Sola 22","%.2f km"%s.km],[t("Condition","תקינות"),"%d%%"%s.condition],[t("Fuel","דלק"),"%d%%"%s.fuel],[t("Earned","הכנסות"),"$%d"%s.earned],[t("Spent","הוצאות"),"$%d"%s.spent],[t("First Light","אור ראשון"),"1 / 1" if s.job>=2 else "0 / 1"]]
			fields.append([t("Soundcheck","בדיקת סאונד"),"1 / 1" if s.job==4 else "0 / 1"])
			fields.append([t("Best run","שיא נהיגה"),("%.2f s"%s.best) if s.best else "—"])
			add("nav_car",t("Find my car","איתור הרכב"))
		"cafe","market":
			subtitle=t("Noa  /  Take this order to Eli at the lighthouse.","נועה  /  יש לי הזמנה לאלי במגדלור.") if id=="cafe" and s.job==0 else t("Today's counter   •   Wallet ","התפריט היומי   •   בארנק ")+cash
			if id=="cafe" and s.job==0: add("accept",t("First Light • Take delivery","אור ראשון • קבלת משלוח"),"$64 – 96")
			if id=="market" and s.job==2:
				subtitle=t("Tal  /  The park needs a soundcheck. Take this music controller to the sculpture.","טל  /  צריך לכוון את הסאונד בפארק. הבקר הזה מתחבר לפסל.")
				add("music_job",t("Soundcheck • Collect controller","בדיקת סאונד • איסוף הבקר"),"+$82")
			add("buy",t("Buy focaccia","קניית פוקצ׳ה"),"$%d"%g.life.price())
			if id=="cafe": add("event_brew",t("Barista shift","משמרת בריסטה"))
			if id=="market" and s.fish_value>0: add("sell_catch",t("Sell your catch","מכירת השלל"),"+$%d"%s.fish_value)
			if s.job==1: add("nav_pier",t("Locate Eli","ניווט לאלי"))
		"pier":
			title=t("Eli • Keeper","אלי • שומר המגדלור")
			if s.job==1:
				subtitle=t("The morning crew will love this. Take the full fee, or let me introduce you to local traders.","הצוות ישמח להזמנה. אפשר לקבל תשלום מלא או היכרות עם סוחרים מקומיים.")
				add("cash",t("Full fee • +1 reputation","תשלום מלא • מוניטין +1"),"+$96")
				add("contact",t("Meet traders • +4 reputation","היכרות עם סוחרים • מוניטין +4"),"+$64")
			else:
				subtitle=t("The café on Mare Street has work.","בקפה סול ברחוב מארה מחפשים עובדים.") if s.job==0 else t("Thanks for the delivery. Enjoy the coast!","תודה על המשלוח. כדאי לטייל על החוף!")
				add("nav_cafe",t("Locate Sol Coffee","ניווט לקפה סול"))
		"park":
			subtitle=t("Step away from the rush.","רגע של שקט בגן הפסלים.")
			if s.job==3:
				title=t("Soundcheck","בדיקת סאונד")
				subtitle=t("Play the motif from left to right. The first note is low.","יש לנגן את הרצף משמאל לימין. הצליל הראשון נמוך.")
				fields=[["1    ›    3    ›    2    ›    1","%d / 4"%s.sequence]]
				add("tone_0",t("Low","נמוך"),"1")
				add("tone_1",t("Middle","בינוני"),"2")
				add("tone_2",t("High","גבוה"),"3")
			if s.job!=3: add("event_run",t("Park dash","מרוץ הפארק"))
			add("break",t("Relax in the park","מנוחה בפארק"),t("45 min","45 דק׳"))
		"garage":
			subtitle=t("Quay Run • Drive through seven gates in 55 seconds. The clock starts at the first gate.","מרוץ הרציף • שבעה שערים בתוך 55 שניות. הזמן מתחיל בשער הראשון.")
			add("tune",t("Workshop","שדרוגי רכב"))
			add("event_power",t("Electrical job","עבודת חשמל"))
			if s.race==0 and s.task=="": add("trial",t("Enter Quay Run","השתתפות במרוץ הרציף"),"$90" if s.best==0 else "$25")
			add("service",t("Call mobile service","הזמנת שירות לרכב"),"$22")
		"talk":
			title=g.folks.HEBREW[g.friend] if c.he else g.folks.NAMES[g.friend]
			var dest=["cafe","park","pier","market","garage"][g.friend%5]
			subtitle=[t("Noa always has good coffee.","אצל נועה תמיד יש קפה טוב."),t("The sculpture garden is my favourite stop.","גן הפסלים הוא המקום האהוב עליי."),t("The lighthouse comes alive after dark.","המגדלור מתעורר לחיים אחרי החשכה."),t("Market prices change daily.","המחירים בשוק משתנים בכל יום."),t("Spark can service your car anywhere.","מוסך ספארק מטפל ברכב בכל מקום.")][g.friend%5]
			if g.known: subtitle=t("Good to see you again! ","טוב לראות אותך שוב! ")+subtitle
			add("nav_"+dest,t("Show me","ניווט לשם"),place(dest))
		"desk":
			subtitle=t("Freelance design • two hours per project","עיצוב עצמאי • שעתיים לכל פרויקט")
			add("free",t("Free Life","חיים חופשיים"))
			add("work",t("Design a poster","עיצוב כרזה"),"+$%d"%(38+mini(20,s.desk*3)))
			add("flat",t("Home upgrades","שדרוגי הבית"))
			if s.gym: add("workout",t("Train","אימון"),"+8 XP")
			if s.hi_fi: add("listen",t("Listen to music","האזנה למוזיקה"),"+13")
			add("lamp",t("Change lighting","שינוי תאורה"),[t("Warm","חמה"),t("Ocean","ים"),t("Rose","ורודה")][s.lamp])
			if not s.owned: add("own",t("Buy this apartment","רכישת הדירה"),"$520")
		"bed":
			subtitle=t("Time to recharge.","זמן למנוחה.") if s.owned else t("Rent is charged at midnight.","שכר הדירה יורד בחצות.")
			add("sleep",t("Go to sleep","לישון"),t("+8 h","+8 שעות"))
	if not id in ["title","pause"]:
		add("back",t("Back","חזרה"),"ESC")
