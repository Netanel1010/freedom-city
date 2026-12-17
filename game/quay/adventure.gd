extends RefCounted
const D=preload("res://quay/data.gd")
var art=preload("res://quay/art.gd").new()
var g
var s:Dictionary:
	get:return g.s
var pick=-1
var crit=-1
var patch=-1
var project=-1
var angle=0
var cell=[]
var allowed=false
var undo=[]
var preview_mats=[]
var origin="play"
var meter=0.
var photo=false
var watch=0.
var busy=false

func setup(game):
	g=game
	g.add_child(art)
	art.build()

func t(a,b):return g.t(a,b)
func pair(data):return data[int(g.input.cfg.he)]
func reset():
	undo.clear()
	cancel()
	art.sync(s)
	art.tick(0.,s,g.here())

func feedback(p,msg,pitch=1.):
	g.audio.play("coin",pitch)
	art.burst(p)
	art.sync(s)
	g.save()
	g.toast(msg)

func nearby(p):
	pick=-1
	crit=-1
	patch=-1
	if project>=0 or s.inside: return ""
	if p.distance_to(D.LAND if s.isle else D.DOCK)<3.15:return "ferry"
	for i in s.built.size():
		if s.built[i][0]==1 and D.site(s.built[i]).distance_to(p)<1.98:
			patch=i
			return "harvest" if s.built[i][4]>=3 else "grow"
	for i in art.critters.size():
		if p.distance_to(art.critters[i].position)<2.85:
			crit=i
			return "befriend"
	for i in art.pickups.size():
		var item=art.pickups[i]
		if item.visible and p.distance_to(item.position)<2.84:
			pick=i
			return "gather"
	return ""

func progress():
	for row in s.built:
		if row[0]==1: row[4]=mini(3,row[4]+1)

func interact():
	if project>=0:
		place()
		return true
	if g.focus_id=="ferry":
		g.show_menu("dock")
		return true
	if pick>=0 and g.focus_id=="gather":
		var k=D.NODES[pick][2]
		var amount=[4,3,3,1,2][k]*(1+s.rules[2])
		s.supply[k]+=amount
		s.gathered+=1
		s.picked.append(pick)
		progress()
		g.s.xp+=3
		var msg=pair(D.MATERIALS[k])+"   +"+str(amount)
		if k==4 and not s.found:
			s.found=true
			msg=t("Prism • New blueprints at the workbench","בדולח • תוכניות חדשות בסדנה")
		feedback(art.pickups[pick].position,msg,.75+.12*k)
		return true
	if crit>=0 and g.focus_id=="befriend":
		var name=pair(D.NAMES[crit])
		var p=art.critters[crit].position
		if s.bonds[crit]==0:
			if s.supply[2]<1:
				g.toast(t("Bring fruit to ","כדי להתיידד צריך להביא פרי ל")+name)
				return true
			s.supply[2]-=1
			s.bonds[crit]=1
			s.supply[1]+=1
			s.xp+=15
			progress()
			feedback(p,name+t(" left you a stone!"," השאיר לך אבן!"),1.28)
		else:
			art.burst(p)
			g.toast(name+t(" • A happy little trill"," • ציוץ של שמחה"))
		g.audio.play("trill",.91+.126*crit)
		return true
	if patch>=0 and g.focus_id in ["harvest","grow"]:
		var row=s.built[patch]
		if row[4]>=3:
			row[4]=0
			s.supply[2]+=3
			feedback(D.site(row),t("Berry harvest  +3","קטיף פירות  +3"))
		else:
			progress()
			feedback(D.site(row),t("Watered the garden","הגינה הושקתה"),.84)
		return true
	return false

func workbench():
	if project>=0: cancel()
	else: g.show_menu("workshop")

func cancel():
	project=-1
	art.marker.visible=false
	if is_instance_valid(art.ghost):
		art.ghost.hide()
		art.ghost.queue_free()
		art.ghost=null
	preview_mats.clear()
	preview_colour=Color.TRANSPARENT

func begin(n):
	if g.car.driving or s.inside or s.isle or g.here().distance_to(D.YARD)>18.:
		g.toast(t("Walk to Sunyard first • Track it below","צריך להגיע לחצר השמש ברגל • אפשר לסמן אותה בסדנה"))
		return
	cancel()
	project=n
	angle=0
	if n<7:
		art.ghost=art.model(n,Vector3.ZERO,0,true)
		for node in art.ghost.find_children("*","MeshInstance3D",true,false):
			var mat=node.material_override.duplicate()
			mat.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
			preview_mats.append(mat)
			node.material_override=mat
	g.show_menu("play")
	preview()

var preview_colour=Color.TRANSPARENT

func preview():
	var p=g.here()+Vector3.FORWARD.rotated(Vector3.UP,g.camera.yaw)*3.35
	var x=clampi(roundi((p.x-14.)/2.25),0,7)
	var z=clampi(roundi((p.z-33.)/2.25),0,6)
	cell=[project,x,z,angle,0]
	var dest=D.site(cell)
	var occupied=find_at(x,z)>=0
	var distance=g.here().distance_to(dest)
	allowed=distance<5.3 and p.distance_to(dest)<2.81 and (occupied if project==7 else not occupied and distance>1.82 and g.car.position.distance_to(dest)>3.62)
	var col=Color("7cecd4") if allowed else Color("ef564e")
	if is_instance_valid(art.ghost):
		if art.ghost.position!=dest:art.ghost.position=dest
		var rotation=angle*PI*.5
		if not is_equal_approx(art.ghost.rotation.y,rotation):art.ghost.rotation.y=rotation
	art.marker.visible=true
	if art.marker.position!=dest:art.marker.position=dest
	if preview_colour!=col:
		preview_colour=col
		for mat in preview_mats:
			mat.vertex_color_use_as_albedo=false
			mat.albedo_color=Color(col,.62)
		for node in art.marker.get_children():node.material_override=art.paint(col,"glow",false)

func find_at(x,z):
	for i in s.built.size():
		if s.built[i][1]==x and s.built[i][2]==z: return i
	return -1

func place():
	preview()
	if not allowed:
		g.toast(t("Face a nearby plot • Check for obstacles","יש לפנות למשבצת קרובה ולבדוק שהמקום פנוי"))
		return
	var p=D.site(cell)
	if project==7:
		var obj=s.built.pop_at(find_at(cell[1],cell[2]))
		D.stock(s,D.PIECES[obj[0]][2],1)
		undo.clear()
		cancel()
		feedback(p,t("Materials returned","החומרים הוחזרו"))
	elif payment(D.PIECES[project][2]):
		s.built.append(cell.duplicate())
		undo.append(cell.duplicate())
		g.audio.play("wood")
		cancel()
		feedback(p,t("Built in Sunyard • Z to undo","נבנה בחצר השמש • Z לביטול"),.79)

func payment(cost):
	if D.stock(s,cost,-1): return true
	g.toast(t("Missing materials","חסרים חומרי גלם"))
	return false

func unbuild():
	if undo.is_empty():
		g.toast(t("Use Remove in the workshop","אפשר לפרק מבנה דרך הסדנה"))
		return
	var part=undo.pop_back()
	var i=find_at(part[1],part[2])
	if i>=0:
		s.built.remove_at(i)
		D.stock(s,D.PIECES[part[0]][2],1)
		feedback(D.site(part),t("Build undone • Full refund","הבנייה בוטלה • החומרים הוחזרו"))

func action(key):
	if key.begins_with("piece_"):
		begin(int(key.right(1)))
		return true
	if key.begins_with("rule_"):
		var i=int(key.right(1))
		s.rules[i]=(s.rules[i]+1)%([2,2,2,2,3,2,3,2][i])
		g.save()
		return true
	match key:
		"workshop","plans","journal": g.show_menu(key)
		"free":
			if not g.playing:
				if g.slots.has(0):
					if not g.load_game(0): return true
				elif FileAccess.file_exists(g.disk.file(0)):
					g.show_menu("confirm")
					return true
				else: g.new_game()
			g.show_menu("rules")
		"relax","standard":
			s.rules=D.FREE.duplicate() if key=="relax" else D.START.rules.duplicate()
			g.save()
			g.show_menu("play")
		"guide":
			s.guided=not s.guided
			if s.guided: s.target=""
			g.show_menu("play")
			g.save()
		"craft":
			if payment([2,0,0,0,0]):
				s.supply[3]+=2
				s.crafts+=1
				progress()
				if s.lesson==7:g.show_menu("play")
				feedback(g.here(),t("Two boards ready","שני לוחות מוכנים"),.84)
		"engine_prism":
			if not s.treads and payment([0,2,0,1,1]):
				s.treads=true
				feedback(g.here(),t("Regenerative wheels fitted","הותקנו גלגלים מחזירי אנרגיה"))
		"fix":
			if not s.restored and g.here().distance_to(D.DOCK)<3.2 and payment([0,2,0,2,0]):
				s.restored=true
				s.xp+=55
				g.show_menu("play")
				feedback(D.DOCK,t("The ferry is back • E to sail","המעבורת חזרה לפעול • לחצו E להפלגה"))
		"cross":
			if s.restored:
				s.isle=not s.isle
				g.player.position=Vector3(165,.06,-117.4) if s.isle else D.DOCK+Vector3.UP*.06
				g.player.velocity=Vector3.ZERO
				g.player.reset_physics_interpolation()
				g.camera.reset(0. if s.isle else PI/2)
				g.show_menu("play")
				feedback(g.here(),t("Echo Isle • The old signal","אי ההד • האות הישן") if s.isle else t("Back at South Quay","חזרה לרציף דרום"))
		"take_picture":
			g.show_menu("play")
			postcard()
		_:return false
	return true

func postcard():
	if busy or DisplayServer.get_name()=="headless": return
	busy=true
	photo=true
	g.notice_time=0.
	await RenderingServer.frame_post_draw
	await RenderingServer.frame_post_draw
	var img=g.get_viewport().get_texture().get_image()
	photo=false
	if g.web.api:
		busy=false
		JavaScriptBridge.download_buffer(img.save_png_to_buffer(),"Freedom-City.png","image/png")
		return
	var folder=g.dusk.directory
	var file=folder+"quay_"+Time.get_datetime_string_from_system().replace(":","-")+"_"+str(Time.get_ticks_msec())+".png"
	if DirAccess.make_dir_recursive_absolute(folder)==OK and img.save_png(file)==OK: g.toast(t("Photo in your postcard album","התמונה נשמרה באלבום הגלויות"))
	else: g.toast(t("Could not save the image","לא ניתן לשמור את התמונה"))
	busy=false

func tick(dt):
	art.tick(dt,s,g.here())
	if s.target=="yard" and g.here().distance_to(D.YARD)<6.: s.target=""
	if s.target=="dock" and g.here().distance_to(D.DOCK)<3.15: s.target=""
	if project>=0: preview()
	s.tide+=dt
	if s.tide>=35.:
		s.tide=0.
		if not s.picked.is_empty():
			s.picked.pop_front()
			if s.rules[2] and s.picked: s.picked.pop_front()
		if s.built.any(func(a): return a[0]==6):
			for a in s.built:
				if a[0]==1: a[4]=3
		art.sync(s)

func guide():
	if s.isle: return D.LAND if s.found else Vector3(166,0,-133)
	if s.gathered==0: return Vector3(-8.85,0,15.6)
	if s.bonds[0]==0 and s.supply[2]>0: return art.critters[0].position
	if s.bonds[0]==0 or (not s.restored and (s.supply[1]<2 or (s.supply[3]<2 and s.supply[0]<2))):
		var type=2 if s.bonds[0]==0 else 1 if s.supply[1]<2 else 0
		if not s.picked.has(1) and s.supply[1]<2: type=1
		var best=null
		for i in D.NODES.size()-5:
			var p=art.pickups[i].position
			if D.NODES[i][2]==type and not i in s.picked and (best==null or g.here().distance_to(p)<g.here().distance_to(best)): best=p
		if best!=null: return best
	if s.built.is_empty(): return D.YARD
	if not s.found:return D.DOCK
	return D.YARD

func caption():
	if s.isle: return t("Ferry back to town","מעבורת חזרה לעיר") if s.found else t("Search the old arch for prisms","חיפוש בדולח ליד הקשת העתיקה")
	if s.gathered==0:return t("Collect driftwood with E","איסוף עצים לחוף עם E")
	if s.bonds[0]==0 and s.supply[2]:return t("Offer Pip a berry • E","לתת פרי לפיפ • E")
	if guide()==D.YARD:return t("Sunyard • Craft and build with B","חצר השמש • יצירה ובנייה עם B")
	if guide()==D.DOCK:return t("Sail from the restored pier","הפלגה מהמזח המשוקם") if s.restored else t("Repair the pier • 2 boards, 2 stone","שיקום המזח • שני לוחות ושתי אבנים")
	return t("Gather supplies • E","איסוף חומרים • E")
