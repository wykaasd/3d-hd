extends RefCounted

const FILES=["user://qingxi_v1.json","user://qingxi_slot2.json","user://qingxi_slot3.json"]
const PREFS="user://dawn.cfg"

static func slot(tree):
	return clampi(int(tree.get_meta("dawn_slot",0)),0,2)

static func read_slot(index):
	if not FileAccess.file_exists(FILES[index]):return null
	var reader=JSON.new()
	if reader.parse(FileAccess.get_file_as_string(FILES[index]))!=OK:return {}
	var data=reader.data
	if not data is Dictionary or not data.get("gear") is Dictionary:return {}
	if not data.get("slots") is Array or data.slots.size()!=24:return {}
	if not data.get("seen") is Array or not data.get("claimed") is Array or not data.has("stage"):return {}
	for kind in ["衣装","兵器","背饰"]:
		if not data.gear.has(kind):return {}
	return data

static func preferences():
	var cfg=ConfigFile.new()
	cfg.load(PREFS)
	return cfg

static func apply(cfg):
	var full=cfg.get_value("menu","fullscreen",false)
	if DisplayServer.get_name()!="headless" and full!=(DisplayServer.window_get_mode()==DisplayServer.WINDOW_MODE_FULLSCREEN):
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN if full else DisplayServer.WINDOW_MODE_WINDOWED)
	var volume=cfg.get_value("menu","volume",80)
	AudioServer.set_bus_volume_db(0,linear_to_db(maxf(.001,volume*.01)))
	AudioServer.set_bus_mute(0,volume==0)
	Engine.max_fps=cfg.get_value("menu","fps",60)

static func write(path,data):
	var temp=path+".writing"
	var out=FileAccess.open(temp,FileAccess.WRITE)
	if not out:return false
	out.store_string(JSON.stringify(data))
	out.flush()
	var ok=out.get_error()==OK
	out.close()
	if not ok:return false
	return DirAccess.rename_absolute(ProjectSettings.globalize_path(temp),ProjectSettings.globalize_path(path))==OK
