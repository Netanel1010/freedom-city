extends RefCounted
const Life=preload("res://core/life.gd")
var folder="user://"
var recovered=false

func file(slot):
	return folder+"quay_%s.json"%slot

func parse(path):
	if not FileAccess.file_exists(path): return null
	var f=FileAccess.open(path,FileAccess.READ)
	if not f or f.get_length()>1048576: return null
	return decode(f.get_as_text())

func decode(raw):
	var decoder=JSON.new()
	if decoder.parse(raw)!=OK: return null
	var envelope=decoder.data
	if not envelope is Dictionary or (envelope.get("v")!=1 and envelope.get("v")!=2 and envelope.get("v")!=3): return null
	var payload=envelope.get("payload")
	if not payload is String or payload.sha256_text()!=envelope.get("sha"): return null
	if decoder.parse(payload)!=OK: return null
	var save=decoder.data
	if not save is Dictionary or not save.get("paths") is Dictionary: return null
	if not save.get("active") in ["A","B"] or not save.paths.has(save.active): return null
	for key in save.paths:
		if envelope.v==1 and save.paths[key] is Dictionary:
			Life.FestivalData.init_state(save.paths[key])
		if envelope.v<3 and save.paths[key] is Dictionary: Life.Adventure.init(save.paths[key])
		if not key in ["A","B"] or not Life.valid_state(save.paths[key]): return null
	return save

func read(slot):
	var target=file(slot)
	recovered=false
	for suffix in ["",".tmp",".bak"]:
		var save=parse(target+suffix)
		if save!=null:
			recovered=suffix!=""
			return save
	return null

func write(slot,save):
	var path=file(slot)
	var payload=JSON.stringify(save,"",true,true)
	var out=FileAccess.open(path+".tmp",FileAccess.WRITE)
	if not out: return false
	out.store_string(JSON.stringify({"v":3,"payload":payload,"sha":payload.sha256_text()}))
	out.flush()
	out.close()
	if parse(path+".tmp")==null: return false
	var dir=DirAccess.open(folder)
	if not dir: return false
	if parse(path)!=null:
		if dir.copy(path,path+".bak")!=OK: return false
		if not parse(path+".bak"): return false
	return dir.rename(path+".tmp",path)==OK
