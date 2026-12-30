extends RefCounted

var root = "user://"
func write(slot, data):
	var p = root + str(slot) + ".json"
	var f = FileAccess.open(p+".tmp", FileAccess.WRITE)
	if not f: return false
	f.store_string(JSON.stringify(data,"",false))
	f.flush()
	var ok = f.get_error() == OK
	f.close()
	if not ok or parse(p+".tmp").is_empty(): return false
	if not parse(p).is_empty():
		if DirAccess.copy_absolute(p,p+".bak") != OK: return false
	return DirAccess.rename_absolute(p+".tmp",p) == OK

func parse(p):
	if not FileAccess.file_exists(p): return {}
	var parser=JSON.new()
	if parser.parse(FileAccess.get_file_as_string(p))!=OK: return {}
	var d=parser.data
	if typeof(d)!=TYPE_DICTIONARY or d.get("version")!=1: return {}
	for key in ["profile","skills","needs","bag","contacts","marks","flags","debts","homework"]:
		if typeof(d.get(key))!=TYPE_DICTIONARY: return {}
	for key in ["day","time","cash","bank","reputation","missed","late","place","shares"]:
		if not typeof(d.get(key)) in [TYPE_FLOAT,TYPE_INT]: return {}
		d[key]=int(d[key])
	if not d.skills.has("Память"): d.skills["Память"]=5
	if not d.has("log") or not d.has("feed") or not d.profile.has("name"): return {}
	return d

func read_slot(slot):
	var p = root+str(slot)+".json"
	var d = parse(p)
	if d.is_empty():
		d = parse(p+".bak")
		if not d.is_empty(): d.log.push_front("Восстановлено из резервной копии.")
	return d
