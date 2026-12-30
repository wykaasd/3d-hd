extends RefCounted
## 第四、五幕统一入口。只有 apply 提交状态，view 可随时停留、重绘和读档复用。
const T = preload("res://finale/kit.gd")
const Pool = preload("res://finale/pool.gd")
const Duel = preload("res://finale/duel.gd")
const Mind = preload("res://finale/mind.gd")
const Dawn = preload("res://finale/dawn.gd")

func view(s: Dictionary) -> Dictionary:
	var l: Dictionary = s.local
	if l.is_empty() or s.VAR_SUSPICION>=100:
		return T.page("提前夺舍","A","请从上一处存档重新考虑。","唐明伟","等不到十五，也够用了。",[T.action("lost","铁闸已落")],"魂")
	var v := {}
	match l.mode:
		"rain":
			v=T.page("月圆血室 · 亥正","A","雷雨打在药庐的窗纸上。","唐明伟",
				"老三，下来吧。青羊渡那边把回单捎回来了，下来替你娘补签个『领』字。",[T.action("enter","应声下阶")],"雨",["唐明伟"])
			v.remote = false
			v.spawn = "A"
		"bronze":
			v=T.page("图穷匕见","B","北行三格，走到铜环。","三师弟",
				"银子若是送到了我娘手里，该是她老人家按手印才对，哪轮得到我在谷里替签？",[T.action("ring","踏入铜环")],"雨",["唐明伟"])
			v.remote = false
		"talk":
			v=T.talk(s)
			var beat: Array=l.talk.lines[l.talk.i]
			if beat.size()>5: Pool.last_dart(v,beat[5])
		"pool": v=Pool.view(s)
		"stairs":
			v=T.page("抬起西阶","F","经西侧压板上坛。","三师弟",
				"止过血了，气血 %d。西边铜簧下的响线，东边铜喉上的烟囊……就看前些日子做的手脚管不管用了。"%l.hp,
				[T.action("climb","踏上西簧")],"血",["唐明伟"])
			v.remote = false
		"spring_choice","duel": v=Duel.view(s)
		"mind": v=Mind.view(s)
		_: v=Dawn.view(s)
	if l.five: v.act="第五幕"
	if l.cp!="": v.checkpoint = l.cp
	return v

func apply(s: Dictionary, id: String) -> void:
	if not str(s.get("ending","")).is_empty() or not str(s.get("failed","")).is_empty(): return
	if s.VAR_SUSPICION>=100:
		s.failed = "提前夺舍"
		return
	if id=="_start":
		if s.local.is_empty():
			s.local = {"mode":"rain","five":false,"cp":"月圆血室 · 赴约","hp":100,"spring":false,"darts":false,"swapped":false}
		return
	if s.local.is_empty(): return
	var l: Dictionary = s.local
	# 合法性始终由当下格况重算，不接受伪造落点、禁用动作或跳段命令。
	var cost := -1
	for a in view(s).actions:
		if a.id==id and not a.get("disabled",false):
			cost=int(a.get("move_cost",0))
			break
	if cost<0: return
	l.cp=""
	s.note=""
	match l.mode:
		"rain": l.mode="bronze"
		"bronze": _reveal(s)
		"talk": T.advance(s)
		"pool": Pool.apply(s,id,cost)
		"stairs": Duel.begin(s)
		"spring_choice","duel": Duel.apply(s,id,cost)
		"mind": Mind.apply(s,id,cost)
		_: Dawn.apply(s,id)
	if str(s.get("failed",""))!="": return
	match l.mode:
		"pool_gate": Pool.begin(s)
		"stairs": l.cp="月圆血室 · 上坛"
		"soul_intro": Mind.intro(s)
		"mind_gate": Mind.begin(s)
		"loot_gate": Dawn.begin(s)

func _reveal(s: Dictionary) -> void:
	var tale: Array = [
		["","唐明伟右脚踩住榻下铜销。轰！铁闸砸落。两声短闩，一声长闩。门链纹丝不动，雨声隔在外面。","！","血"],
		["","烛火次第亮起，照出六只青口罐。封纸上，六遍你的名字。他翻过掌下的纸，满页都是临摹。","","夜"],
		["唐明伟","这一个月来，为师夜夜都在灯下临你的字。你自个儿瞧瞧，像也不像？"],
		["三师弟","师父笔力深，写得比徒儿齐整多了。"],
		["唐明伟","哦？那你说说，还差在哪儿？","？"],
		["三师弟","徒儿每回写到那个『领』字，手都会抖……师父没挨过饿，学不像的。","……"],
		["","右手一挑，左腕丝扣开了。他抽出四指，将粘在掌根的黑蚕丝手套整片扯下。银针从枯黑的手里滑落，转了三圈。","","毒"],
		["唐明伟","上个月这只手还提得稳药秤，打前儿起，连根银针都捻不住了。"],
		["三师弟","后山毒窑堆了那么多秘药，就没一味救得了师父？"],
		["唐明伟","怎么没有？百机坪上花十两银子买回来的那一味药，温养到今夜，火候刚刚好。"],
		["唐明伟","石碑只能测凡夫俗子的武学筋骨，老夫搭脉验的却是灵根。下等伪灵根仙门瞧不上，给我这条残命落脚，绰绰有余。"],
		["","乌黑毒纹爬过左肘，掌心幽绿裂口投出第二道人影。同一张嘴，却是另一把嗓子。","！","魂"],
		["残魂","当初说好了借你肉身撑到今夜。眼前这副身子，到底归谁？","？","魂"],
		["唐明伟","少唬我！你一个魂魄都快散尽的修仙人，离了老夫这双手替你布阵引魂，还能翻出什么浪？","怒"],
		["三师弟","合着你们两个脏东西，连怎么分赃都没谈拢。"],
		["唐明伟","《长春功》撞开你的经脉，引铃汤让这身筋骨认熟了我的号令。今夜月圆，老夫住进你这副壳子里。往后每年，青羊渡那十两银子，我替你寄。"],
		["三师弟","白纸黑字签的是三年学徒契。您那十两银子买的是三年长工，买不起我这条命！","怒"],
		["唐明伟","老大，替为师按住他。轻着点，别折断了他那只写字的手。","","血"],
		["","锁链从石缝抽出。谭祥贵踏着升板，脚上正是顾嘉诚在井边比过的铁箍。你拿铁牌敲出两轻一重。那只手才抬起来，就被拽了回去。","……","血"]]
	if not T.both(s):
		tale.append(["顾嘉诚","喂！西边的笼子！先别拔那根，压住旁边的销！","！","雨"])
		tale.append(["","西笼水锁还剩三轮。要救顾，就沿南侧横廊向西赶。先制伏大师兄，水锁会提前封死。","！","血"])
	tale.append(["三师弟","大师兄，灶上的饭我还给你温着……忍一忍，我先把你身上这鬼东西卸下来！","","血","解牵命扣"])
	T.lines(s,"图穷匕见","B",["唐明伟","谭祥贵"],tale,"pool_gate","夜")
