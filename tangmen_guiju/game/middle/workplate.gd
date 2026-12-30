extends RefCounted
## 每盘左侧是器物原位，右侧是可点击的刻线和已排顺序。两处都只发送同一份 action.id。
## 表项依次是部件所在格、验杆、站位、固定零件。B～D 对应炉盘三列。
const PLATES = {
	"melt1":[["A1","B1","C1"],"B4","B3",{"B2":"果盘","C2":"秤","D2":"阳","D4":"风"}],
	"melt2":[["A1","B1","C1","D1"],"C2","C3",{"B2":"左","D2":"右","B4":"冷","D4":"风"}],
	"melt3":[["D2","D4"],"C2","D3",{"C3":"蜕衣","B2":"冷","B4":"闸"}],
	"melt4":[["D2","B2"],"C4","C3",{"C2":"秤","B3":"木腿"}],
	"swap1":[["A2","D2"],"C4","B3",{"B2":"素囊","C2":"留样","C3":"绒"}],
	"swap2":[["D2","C2"],"C4","C3",{"B2":"假囊","D4":"封脂"}],
	"swap3":[["B2","C1","C3","D2"],"B4","D3",{"A2":"瓮","C2":"阀","E2":"血室","D1":"簧"}],
	"yang1":[["B4","C4","D4"],"A3","C3",{"B2":"槽","C2":"槽","D2":"槽"}],
	"yang2":[["D4","B4","C3"],"C2","",{"B2":"冷","D2":"阳","C4":"镜托"}],
	"yang3":[["C2"],"B4","C3",{"C1":"架","C4":"影","B2":"冷","D2":"阳"}],
	"yang4":[["D2","B3","A3"],"B4","",{"C3":"影","B2":"冷","C2":"镜"}],
	"trap1":[["B2","C2","D2"],"C4","C3",{"C1":"北"}],
	"trap2":[["C3","B2","D2","C1"],"B4","D4",{"C2":"铃","B1":"╱","D1":"╲","B3":"╲","D3":"╱"}],
	"trap3":[["B2","D2"],"C4","C3",{"C2":"回轮","B3":"封脂"}],
	"trap4":[["B1","D1","B2","A2"],"C4","C3",{"C2":"轮","D2":"齿","C1":"轨"}],
	"trap5":[["C1","B2","B4","D2"],"D4","C3",{"C2":"总轨","C4":"转台"}],
	"needle1":[["B2","D2"],"C4","C3",{"C2":"匣"}],
	"needle2":[["D2","A3","B2","C2"],"C4","C3",{"B4":"冷","D4":"风"}],
	"needle3":[["B2","D2","C1","C3"],"C4","B3",{"C2":"针槽"}],
	"needle4":[["D2","C2"],"B4","D3",{"B2":"总轨","D1":"拓线","C4":"转台"}]
}

static func draw(unit, id:String, labels:Array, width:int, legend:String, can_check:bool) -> void:
	var part:Array=PLATES[id]
	var points:Array=part[0]
	var details:Dictionary=part[3].duplicate()
	var dial:bool=unit.DIALS.has(id)
	var reading:Dictionary=unit.m
	var active:=str(reading.get("active_part",""))
	var stroke:String=reading.input
	var strip:=".".repeat(width)
	var space:=" ".repeat(width)
	unit.board(["..... "+space,"..... "+strip,"..... "+strip,"..... "+space],legend+"　左为工位，右为"+("刻度。" if dial else "手序。"))
	match id:
		"melt1": details.B2="合%d"%reading.dials.count(1)
		"melt2":
			details.B2="左%d"%reading.dials.count(0)
			details.D2="右%d"%reading.dials.count(1)
		"melt4": details.C2="居中" if reading.dials[0]==1 else "空秤"
		"yang1":
			for i in stroke.length():details[["B2","C2","D2"][i]]=labels[unit.LETTERS.find(stroke[i])]
		"yang3":
			var image:String=["C1","D2","C4","B2"][reading.dials[0]]
			details[image]="光"
		"yang4":
			if "c" in stroke:details.C3="纸"
		"trap5":
			if stroke.begins_with("bdc"):details.C4="卡住"
	for p in details:
		var tint=unit.MINT if p=="C4" and id=="trap5" and stroke.begins_with("bdc") else unit.SLATE
		unit.mark(p,details[p],tint)
	if part[2]!="":unit.mark(part[2],"我",unit.GOLD)
	for i in points.size():
		var letter:String=unit.LETTERS[i]
		var key:="set_"+letter
		var tag:String=labels[i]
		var tint=unit.WHITE if letter!=active else unit.GOLD
		if dial:
			tag=unit.DIALS[id][1][i][reading.dials[i]]
			if reading.dials[i]==unit.DIALS[id][2][i]:tint=unit.MINT
		elif letter in stroke:
			tint=unit.MINT if stroke.right(1)!=letter else unit.GOLD
		unit.mark(points[i],tag,tint,key if dial or not can_check else "")
	unit.mark(part[1],"验" if can_check else "锁",unit.GOLD if can_check else unit.SLATE,"verify" if can_check else "")
