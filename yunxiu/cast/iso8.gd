extends RefCounted
## Approved 8×8 sheets. Running without the artist's staging folder uses the
## exact same API. Only PNG pixels and QC metadata may cross into this game.
const ROWS := ["S","SE","E","NE","N","NW","W","SW"]
const LOCAL := "res://yunxiu/cast/"
const ARTIST := "仙侠百人_八向行走/godot_export"
const IDLE := 2
const CELL := 64
const SOLE := 58
static var roles: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(LOCAL+"roles.json"))
static var embedded: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(LOCAL+"index.json"))
static var chosen: Dictionary = {}
static var textures: Dictionary = {}
static var missing: Dictionary = {}
static var external := ""
static var artists:Dictionary={}
static var sheet_by_role:Dictionary={}
static var cast:Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://people/roster.json"))
static var scanned := false

static func folder() -> String:
	if scanned:return external
	scanned = true
	for code:String in embedded:
		if embedded[code].has("gameCode"):sheet_by_role[embedded[code].gameCode]=code
	if OS.get_environment("QX_EMBEDDED_CAST")=="1":return ""
	var root := OS.get_executable_path().get_base_dir() if OS.has_feature("template") else ProjectSettings.globalize_path("res://").trim_suffix("/")
	# Project and the portable build are siblings of the artist's folder.
	for dir in [root,root.get_base_dir(),root.get_base_dir().get_base_dir()]:
		var source:String=dir.path_join(ARTIST)
		var listing:String=source.get_base_dir().path_join("iso8_ready.json")
		if not DirAccess.dir_exists_absolute(source) or not FileAccess.file_exists(listing):continue
		var data=JSON.parse_string(FileAccess.get_file_as_string(listing))
		if not (data is Dictionary) or not (data.get("assets") is Array):continue
		external=source
		for row in data.assets:
			if not (row is Dictionary) or not row.get("id") is String:continue
			var id:String=row.id
			if id.length()!=5 or id.left(2) not in ["XX","QX"] or not id.right(3).is_valid_int():continue
			if row.get("image")!=id+"_walk_iso8.png" or row.get("metadata")!=id+"_walk_iso8.meta.json":continue
			if not row.get("sha256","") is String or row.get("sha256","").length()!=64:continue
			artists[id]=row
			if row.has("gameCode") and row.gameCode is String:sheet_by_role[row.gameCode]=id
		break
	return external

static func approved(meta: Variant, code: String) -> bool:
	if not (meta is Dictionary) or meta.get("id","")!=code or meta.get("output","")!=code+"_walk_iso8.png":return false
	if meta.get("cols",0)!=8 or meta.get("rows",[])!=ROWS or meta.get("idleColumn",-1)!=IDLE:return false
	if meta.get("cellSize",[])!=[64.,64.] or meta.get("sheetSize",[])!=[512.,512.] or meta.get("footAnchor",[])!=[32.,58.]:return false
	var qc=meta.get("qc",{})
	if not (qc is Dictionary) or qc.get("pass")!=true or qc.get("footY")!=SOLE:return false
	if qc.get("totalEmptyFrames",1)!=0 or qc.get("totalClipFrames",1)!=0 or qc.get("pinkPixels",0)!=0:return false
	if code=="XX017" and meta.has("variant"):
		return meta.get("autoMirroredDirs")==[] and meta.get("canonicalDirsUsed")==ROWS \
			and qc.get("verifiedDistinctFramesByDirection")==[8.,8.,8.,8.,8.,8.,8.,8.] \
			and qc.get("mirroredCellsVerified")==0
	if qc.get("floatingFootRows")!=[] or not (qc.get("perRow") is Array) or qc.perRow.size()!=8:return false
	for i in 8:
		var row=qc.perRow[i]
		if not (row is Dictionary) or row.get("dir")!=ROWS[i] or row.get("frames")!=8:return false
		if row.get("minH",0)<42 or row.get("maxH",999)>60 or row.get("y1PerFrame",[])!=[58.,58.,58.,58.,58.,58.,58.,58.]:return false
	return true

static func fetch(code: String) -> Texture2D:
	if textures.has(code):return textures[code]
	if missing.has(code):return null
	var tex:Texture2D
	folder()
	# The source manifest lists the mirrored original of XX017. A matching
	# base must not replace its approved hand-drawn sleeve revision.
	var local:Dictionary=embedded.get(code,{})
	if artists.has(code) and artists[code].sha256 not in [local.get("sha256"),local.get("baseSha256")]:
		var row:Dictionary=artists[code]
		var info:=external.path_join(row.metadata)
		var image_file:=external.path_join(row.image)
		if FileAccess.file_exists(info) and FileAccess.file_exists(image_file):
			var meta=JSON.parse_string(FileAccess.get_file_as_string(info))
			if approved(meta,code) and meta.get("gameCode","")==row.get("gameCode","") and FileAccess.get_sha256(image_file)==row.sha256:
				var png:=FileAccess.get_file_as_bytes(image_file)
				if png.size()>=64 and png.size()<2097152 and png.slice(-8,-4).get_string_from_ascii()=="IEND":
					var sheet:=Image.new()
					if sheet.load_png_from_buffer(png)==OK and sheet.get_size()==Vector2i(512,512) and sheet.detect_alpha()!=Image.ALPHA_NONE:
						tex=ImageTexture.create_from_image(sheet)
	if tex==null and embedded.has(code):
		tex=load(LOCAL+embedded[code].image)
	if tex==null or tex.get_size()!=Vector2(512,512):
		missing[code]=true
		return null
	textures[code]=tex
	return tex

static func choose(person: String) -> String:
	if chosen.has(person):return chosen[person]
	folder()
	var part:Dictionary=cast.get(person,{})
	var special:String=sheet_by_role.get(part.get("code",""),"")
	if special:
		var row:Dictionary=artists.get(special,embedded.get(special,{}))
		if absf(float(row.get("height",-2.))-float(part.get("height",0.)))<.001 and fetch(special)!=null:
			chosen[person]=special
			return special
	for id in roles.get(person,[]):
		var code:="XX%03d"%int(id)
		if fetch(code)!=null:
			chosen[person]=code
			return code
	push_warning("Missing approved role for "+person)
	return "XX001"

static func portrait(person: String) -> AtlasTexture:
	var tile:=AtlasTexture.new()
	tile.atlas=fetch(choose(person))
	tile.region=Rect2(IDLE*CELL+13,0,38,38)
	tile.filter_clip=true
	return tile
