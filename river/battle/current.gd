extends RefCounted
## Independent turn resolver. The preview and the actual turn share all formulas.
const ENEMIES = {
	"reed": ["芦影貉", 76, 4, [
		["探爪", 10, 0], ["伏击", 20, 1], ["抖尾", 13, 1], ["扒沙", 10, 0]]],
	"kite": ["巡灯鸢", 125, 5, [
		["振羽", 14, 1], ["引灯", 8, 1, "drain"], ["俯冲", 33, 0], ["飞翎", 16, 0]]],
	"stag": ["雾角鹿", 189, 6, [
		["踏雾", 15, 0], ["衔芝", 9, 1, "mend"], ["挑角", 28, 1], ["逐风", 36, 0]]],
	"bell": ["镇钟兽", 242, 7, [
		["撞钟", 31, 1], ["合甲", 13, 0, "shell"], ["余震", 17, 0], ["山崩", 43, 1], ["回撞", 20, 1]]],
	"tide": ["倒流之鲲", 395, 6, [
		["浮沫", 17, 0], ["卷浪", 22, 1], ["吞江", 44, 0], ["鲸落", 26, 1, "drain"]]],
	"shade": ["镜中客", 299, 8, [
		["截脉", 20, 1, "drain"], ["问剑", 33, 1], ["照影", 13, 0, "mend"], ["反照", 47, 0], ["封镜", 19, 1, "shell"]]]
}
const SURGE = [["倒悬", 47, 1], ["暗流", 23, 0, "drain"], ["怒涛", 28, 0], ["通天潮", 56, 1]]
const MOVES = ["折柳剑","叩玉诀","抱元","归潮斩","服药"]
const KEYS = ["剑","玉"]
const MAX_QI = 5
var id: String
var species: String
var level: int
var ally: String
var hp: int
var hp_max: int
var atk: int
var armor: int
var qi: int
var potions: int
var used: int
var turns: int
var creature_hp: int
var creature_max: int
var guard: int
var guard_max: int
var phase: int
var cursor: int
var done: bool
var fled: bool

func setup(enemy: String, stats: Dictionary) -> void:
	id = enemy if enemy in ENEMIES else "reed"
	species = ENEMIES[id][0]
	level = clampi(stats.get("level",1), 1, 6)
	ally = stats.get("ally","")
	armor = clampi(stats.get("armor",0), 0, 4)
	hp_max = 75 + 10*(level-1) + 5*armor
	hp = hp_max
	atk = 12 + 2*(level - 1) + 2*clampi(stats.get("power",0), 0, 4)
	qi = 1
	potions = clampi(stats.get("potions", 0), 0, 9)
	used = 0
	turns = 0
	creature_max = ENEMIES[id][1]
	creature_hp = creature_max
	guard_max = ENEMIES[id][2]
	guard = guard_max
	cursor = 0
	phase = 1
	done = false
	fled = false

func intent(offset: int = 0) -> Array:
	var pattern: Array = ENEMIES[id][3] if phase == 1 else SURGE
	return pattern[(cursor+offset)%pattern.size()]

func effect() -> String:
	return intent()[3] if intent().size() > 3 else ""

func incoming() -> int:
	return maxi(1, intent()[1] - armor*2)

func help_ready() -> bool:
	return (turns + 1)%3 == 0 and ally in ["zhu","stone"]

func why_locked(move: int) -> String:
	if done or move < 0 or move >= MOVES.size(): return "战斗已结束"
	if move == 3 and qi < 3: return "至少需要三点真气"
	if move == 4:
		if used >= potions: return "药已用尽"
		if hp == hp_max: return "气血已满"
	return ""

func describe(move: int) -> Dictionary:
	var weak: bool = move == intent()[2]
	var hit := 0
	var erosion := 0
	var charge := 0
	var heal := 0
	match move:
		0,1:
			hit = atk + (3 if weak else 0) + (2 if move == 0 else -1)
			erosion = 2 if weak else 1
			charge = 2 if move == 1 and weak else 1
		2:
			charge = 2
			heal = 5 + level
		3:
			hit = atk * 2 + roundi(atk*(qi-3)*0.42)
			charge = -qi
			erosion = 1
		4:
			heal = roundi(hp_max*.52)
			charge = 1
	if guard == 0: hit = roundi(hit*1.8)
	if help_ready():
		if ally == "stone":
			hit += 9 + level
			erosion += 1
		else:
			heal += 12 + level
	return {"hit": mini(creature_hp, hit), "erosion":mini(guard,erosion),
		"gain":mini(MAX_QI-qi,charge), "heal":mini(hp_max-hp,heal)}

func resolve(move: int) -> Dictionary:
	if why_locked(move) != "": return {}
	var report := describe(move)
	var open := guard == 0
	report.merge({"move":move, "reply":intent()[0], "incoming":0, "effect":"",
		"aid":ally if help_ready() else "", "broken":false, "shift":false, "heavy":incoming()>=27})
	turns += 1
	used += int(move == 4)
	qi += report.gain
	hp += report.heal
	creature_hp -= report.hit
	guard -= report.erosion
	if creature_hp == 0:
		done = true
		return report
	if id == "tide" and phase == 1 and creature_hp*2 <= creature_max:
		phase = 2
		guard_max = 7
		guard = guard_max
		cursor = 0
		report.shift = true
		return report
	if guard == 0 and not open:
		# A broken stance cancels this turn's telegraphed move.
		report.broken = true
		qi = mini(MAX_QI, qi+1)
	else:
		if open: guard = guard_max
		var harm := incoming()
		if move == 2:
			harm = ceili(harm*.2)
			report.effect = "格挡"
		else:
			match effect():
				"drain":
					if qi > 0:
						qi -= 1
						report.effect = "散气 1"
				"shell":
					guard = mini(guard_max,guard+1)
					report.effect = "补甲"
				"mend":
					creature_hp = mini(creature_max,creature_hp+12)
					report.effect = "愈合 12"
		report.incoming = mini(harm,hp)
		hp -= report.incoming
		done = hp <= 0
	cursor += 1
	return report

func result() -> Dictionary:
	return {"won":done and creature_hp == 0, "fled":fled, "used":used, "turns":turns}

func retreat() -> void:
	if not done:
		fled = true
		done = true

func suggest() -> int:
	var weak: int = intent()[2]
	var hit := describe(weak)
	var ready := qi >= 3
	var charged := describe(3)
	if hit.hit >= creature_hp: return weak
	if ready and charged.hit >= creature_hp: return 3
	if guard > 0 and guard <= hit.erosion: return weak
	if ready and guard == 0 and hp > incoming(): return 3
	if hp <= hp_max*.54 and used < potions and incoming() < hp_max*.4: return 4
	if (incoming() >= 30 or (effect()=="drain" and incoming()>=17)) and qi <= 3: return 2
	if ready and qi == MAX_QI and guard >= 5: return 3
	if used < potions and hp <= incoming(): return 4
	return weak
