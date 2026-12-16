extends RefCounted

const IDS=["boat","hoop","fish","cab","relay","run","brew","power","hunt"]
const TITLES=[
	["Wake circuit","מרוץ סירות"],["Sunset hoops","כדורסל בשקיעה"],["Pier fishing","דיג בטיילת"],
	["City taxi","מונית עירונית"],["Express parcels","שליחויות אקספרס"],["Park dash","מרוץ הפארק"],
	["Café rush","משמרת בקפה"],["Restore the grid","תיקון רשת החשמל"],["Golden trail","בעקבות הזהב"]]
const ABOUT=[
	["Pilot the speedboat through eight rings in 80 seconds. A clean turn is faster than a late one.","מעבר בסירת מרוץ דרך שמונה טבעות בתוך 80 שניות. כדאי להאט לפני פניות חדות."],
	["Five shots from different spots. Lock the direction, then the power. Score twice for a stamp.","חמש זריקות מעמדות שונות. עוצרים את הכיוון ואז את העוצמה. שתי קליעות מזכות בחותמת."],
	["Cast on the moving target. Hold and release to keep the float in the green zone. Sell the catch at Tide Market.","מכוונים למטרה הנעה ואז לוחצים ומשחררים כדי להשאיר את המצוף בירוק. את השלל מוכרים בשוק הים."],
	["Drive to the yellow stop and come to a halt. Drop the rider at the next stop. Clean, quick rides earn tips.","עוצרים עם הרכב בתחנה הצהובה ואז בתחנת היעד. נסיעה מהירה בלי נזק מזכה בטיפ."],
	["Deliver three parcels to different doors. Step out to hand them over. Finish in 90 seconds for a bonus.","שלוש חבילות לשלוש כתובות. יוצאים מהרכב ומוסרים ברגל. סיום תוך 90 שניות מזכה בבונוס."],
	["Sprint through the park in 46 seconds. Jump for raised rings. The clock starts at the first ring.","ריצה בין הטבעות בפארק תוך 46 שניות. קופצים לטבעות הגבוהות. הזמן מתחיל בטבעת הראשונה."],
	["Serve five customers. Match each drink in order before the clock runs out. Serve three to earn a stamp.","מכינים משקאות לחמישה לקוחות לפי סדר המרכיבים ולפני תום הזמן. שלוש הזמנות נכונות מזכות בחותמת."],
	["Rotate the tiles to connect every lamp to the central battery. Fewer turns mean higher pay.","מסובבים את החלקים עד שכל הנורות מחוברות לסוללה. פחות סיבובים מזכים בתשלום גבוה יותר."],
	["Collect eight golden suns on foot. Follow the clues and the distance meter. They are always in the city.","אוספים שמונה שמשות זהב ברגל בעזרת רמזים ומד מרחק. אפשר לאסוף אותן גם בלי להפעיל את החיפוש."]]
const LOCS=[
	["Marina","מרינה"],["East court","מגרש החוף"],["Pier 9","רציף 9"],["Downtown","מרכז העיר"],["Dispatch","מרכז שליחויות"],
	["Tides Park","פארק הגאות"],["Sol Coffee","קפה סול"],["Spark Auto","מוסך ספארק"],["South Quay","רציף דרום"]]
const CLUES=[
	["By the arcade opposite home","מול הבית, ליד עמדת המשחק"],["The garden's east path","בשביל המזרחי של הפארק"],
	["North of the lighthouse","מצפון למגדלור"],["Behind the basketball hoop","מאחורי סל הכדורסל"],
	["South end of Mare Street","בקצה הדרומי של רחוב מארה"],["Beside the west shops","ליד החנויות במערב"],
	["Northwest crossing","בצומת הצפון־מערבי"],["By the terrace umbrellas","ליד השמשיות בטיילת"]]
const FISH=[["Mullet","בורי"],["Sea bass","לברק"],["Bream","דניס"],["Tuna","טונה"],["Silver ray","טריגון כסוף"],["Moonfish","דג ירח"]]
const VALUES=[14,19,24,32,41,55]
const PAINT=["f3a139","0eafa6","ee4641","4864c9","eee9db","3c3149","c18aff"]
const COLORS=[["Honey","דבש"],["Lagoon","לגונה"],["Coral","אלמוג"],["Cobalt","קובלט"],["Pearl","פנינה"],["Midnight","חצות"],["Iris","אירוס"]]
const TOKENS=[Vector3(9.2,0,25),Vector3(45.5,0,-30),Vector3(88,0,-70),Vector3(87,0,53),Vector3(-8.9,0,69),Vector3(-79,0,32),Vector3(-79,0,-68),Vector3(84,0,32)]
const RUN=[Vector3(26,0,-10),Vector3(28,0,-17),Vector3(28,0,-23),Vector3(21,0,-27),Vector3(10,0,-29),Vector3(9.7,0,-42),Vector3(9.7,0,-54),Vector3(24,0,-54),Vector3(44,0,-54)]
const STOPS=[Vector3(-4.,0,24),Vector3(4,0,-19),Vector3(65.9,0,20),Vector3(74,0,-51),Vector3(-66,0,-23),Vector3(-26,0,55.9),Vector3(29,0,-55.9),Vector3(73.9,0,50)]
const DOORS=["home","market","pier","garage","cafe","park"]
const SITES={"hoop":Vector3(87,0,64),"fish":Vector3(94,0,-15),"boat":Vector3(93.8,0,9),"festival":Vector3(10,0,20)}
const NEW_STATE={
	"stamps":0,"tokens":0,"festival_claimed":false,"records":[0,0,0,0,0,0,0,0,0],"wins":0,
	"task":"","leg":0,"elapsed":0.,"route_id":0,"start_health":100.,"fishbook":0,"fish_value":0,"caught":0,
	"engine_level":0,"grip":false,"wing":false,"paint_id":0,"reel":false,"hi_fi":false,"gym":false,
	"task_count":0,"daily":0}
const ROAD=["cab","relay","run","hunt"]

# One sport, one city route and one counter or puzzle each in-game day.
static func specials(day):
	var n=day-1
	return (1<<(n%3))|(1<<(3+(n+n/3)%3))|(1<<(6+n%2))

static func bits(value):
	var n=0
	while value>0:
		n+=value&1
		value>>=1
	return n

static func next_token(s):
	for i in TOKENS.size():
		if not s.tokens & (1<<i): return i
	return -1

static func init_state(d):
	d.merge(NEW_STATE.duplicate(true))
	return d

static func valid(d):
	if not d is Dictionary: return false
	for key in NEW_STATE:
		if not d.has(key): return false
		if typeof(NEW_STATE[key]) in [TYPE_INT,TYPE_FLOAT]:
			var v=d[key]
			if typeof(v) not in [TYPE_INT,TYPE_FLOAT] or not is_finite(v) or v<0 or v>1e8: return false
			if typeof(NEW_STATE[key])==TYPE_INT:
				if v!=floor(v): return false
				d[key]=int(v)
		elif typeof(d[key])!=typeof(NEW_STATE[key]): return false
	if d.records.size()!=IDS.size(): return false
	for i in d.records.size():
		var n=d.records[i]
		if typeof(n) not in [TYPE_INT,TYPE_FLOAT] or n<0 or n>1e8 or n!=floor(n): return false
		d.records[i]=int(n)
	if d.daily>=256 or d.stamps>=512 or d.tokens>=256 or d.fishbook>=64 or d.engine_level>2 or d.paint_id>=PAINT.size(): return false
	if d.task!="" and not d.task in ROAD: return false
	if d.task=="hunt" and d.tokens==255: return false
	return d.leg<{"":1,"hunt":1,"cab":2,"relay":3,"run":RUN.size()}[d.task]

static func timed(id):
	return id in ["boat","run","cab","relay"]

static func stat(id,n):
	if not n: return "—"
	if timed(id): return "%.1f s"%(n*.01)
	if id=="fish": return "%.2f kg"%(n*.01)
	if id=="hunt": return "%d/8"%n
	if id in ["brew","hoop"]: return "%d/5"%n
	return str(n)
