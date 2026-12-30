extends RefCounted
## Positions use the same terrace heights and collision envelope as the hero.
## Names here are occupations, never story actors or sources of quest rewards.
const Terrain=preload("res://world/terrain.gd")
var actor:Node3D
var who:String
var job:String
var line:String
var pos:Vector3
var heading:=Vector2.DOWN
var mirror:=false
var dye:=0
var phase:=0.
var elapsed:=0.
var stride:=0.
var moving:=false
var way:Array[Vector3]=[]
var to:=1
var step:=1
var pause:=0.

# job, speaker, x, z, base elevation, facing (-1 left, 1 right), line, optional uniform.
const POSTS := {
    1:[
        ["guard","山门守卫",3.16,54.30,0.0,1,"新来的？从门里往右拐，上石阶，在报名桌前把路引摊开。"],
        ["guard","山门守卫",11.84,54.30,0.0,-1,"大路通百机坪。过了验签闸，朝北上宽阶，就是演武院。"],
        ["idle","记名吏",13.01,34.93,2.4,1,"笔蘸浅些。籍贯这一栏留着，待会儿我来抄。"],
        ["idle","候试生",10.98,38.75,2.4,1,"我从鸡叫排到太阳过树梢。你也是来领签的？"],
        ["guard","门房守卫",12.,21.,4.8,1,"讲武楼开讲时，连阶下的扫地声都听得见。"],
        ["guard","门房守卫",21.,21.,4.8,-1,"西廊的钟响三声，院里就要换一拨人。"],
        ["idle","考官",31.46,34.17,2.4,1,"验签一人一过。要看演武，走西边那条石阶也成。"],
        ["guard","守卫",84.1,3.,4.8,-1,"进了窄门就是百毒谷，谷里的药草可别乱碰。"],
        ["idle","驿卒",78.9,20.86,4.8,1,"外堡的船靠在系舟石边，去那边的脚夫都在我这里领牌。"],
        ["idle","教头",51.,16.6,4.8,1,"收住肩，气沉下去。剑锋还没到，脚底得先站稳。"],
        ["idle","兵器匠",63.28,18.,4.8,-1,"刀枪归架先擦净。半点水锈，明早就得重磨。"],
        ["idle","鸣钟执事",38.95,11.92,4.8,-1,"每日一遍长钟，三遍短钟。新弟子总数着数着就乱了。"]
    ],
    2:[
        ["guard","谷门守卫",43.24,58.35,0.0,1,"回山门走接引栅门。西去铁门有车，能捎你一程。"],
        ["guard","谷门守卫",46.8,58.35,0.0,-1,"循水往北到晒架，再往上是问诊桌。"],
        ["herbs","采药师",40.09,39.14,0.0,1,"翻药也要看天色。叶背还潮，就别急着往筐里收。"],
        ["herbs","药师",51.92,44.31,0.0,1,"闻得出这味辛香么？叶尖卷起来，才算晒透。"],
        ["herbs","药师",27.9,20.72,0.0,-1,"太阳偏西就收药，露一夜水，三日的工夫都白费。"],
        ["idle","药行伙计",43.,26.,2.4,1,"求诊的往桌前去，送信的在月门边等。"],
        ["guard","后山哨卫",46.1,5.37,2.4,-1,"门后就是后山。栈桥桥面窄，避着水轮走。"],
        ["idle","药师",16.8,17.8,0.0,1,"阴畦见不得足日头，这道竹荫可不能砍。"],
        ["guard","值守弟子",75.2,12.9,4.8,1,"月门里是药庐。穿过药屏，认准下行的暗阶。"]
    ],
    3:[
        ["guard","后山守卫",8.22,54.12,2.4,1,"沿栈板北上，过第一道闸向西折，有运炭的小门。"],
        ["idle","烧窑匠",71.,11.32,4.8,-1,"炉口风紧，见青烟就先退到风口外。"]
    ],
    4:[
        ["idle","车夫",5.42,36.07,2.4,-1,"回谷车在这头，往东走便是药行。"],
        ["idle","药行郎中",16.19,24.24,2.4,-1,"秋风起，来买润喉散的比往常多了三成。"],
        ["idle","药行伙计",22.25,21.52,2.4,1,"封筐的麻绳别乱解，柜台那头有人验货。"],
        ["idle","伞摊货郎",31.38,32.39,2.4,1,"竹骨绷得紧，才能扛得住渡口的风。"],
        ["idle","教头",65.3,8.77,4.8,1,"在石坪练脚步，到了晃荡的船上也能站稳。"],
        ["idle","药贩",18.84,45.55,0.0,1,"走南街，熬药的炉子能从街头数到街尾。"],
        ["idle","船夫",84.69,57.05,0.0,1,"卸炭走这边。回百机坪的船要到西头系舟石去坐。"],
        ["idle","货郎",37.34,48.17,0.0,-1,"买一只新匣子罢。外堡的漆，沾了水也不花。"],
        ["idle","药贩",49.2,51.58,0.0,1,"清早从山里送来的，叶上还带露呢。"],
        ["guard","渡口卫士",74.15,51.,0.0,-1,"这只船送到山上驿柜。进谷得去西头找车夫。"],
        ["guard","武堂卫士",71.2,10.8,4.8,-1,"告示换下前，先看看有没有你的名字。"]
    ],
    5:[
        ["idle","药庐执事",44.1,56.2,2.4,1,"拿书轻些。药屏后头有道暗梯，案卷都存在下边。"]
    ]
}

# Both ends and every intermediate point are reached on foot, then the
# route is walked back in reverse. The treads and patrol share one graph.
const WALKS := {
    1:[["巡山卫士","B","Q","讲武楼下是报名桌。想去演武院，往东上西廊。"],
        ["巡山卫士","E","I","石桥南面是回坡，院门就在北面的宽阶上。"],
        ["青衣信使","H","K","驿柜通外堡。若赶着去百毒谷，从驿柜继续往北。"]],
    2:[["青衣信使","A","O","信送到了。晒架边的药师正等着收药。"],
        ["药行伙计","F","N","刚从晒场过来，这批草药要送到田边小炉去。"],
        ["巡谷卫士","J","C","守完后山，换我去谷门当值。"]],
    3:[["巡山卫士","B","N","卸炭小门能搭货船去外堡。桥上慢些。"]],
    4:[["巡街卫士","F","G","过了武堂岔口，听见刀剑声就到了。"],
        ["货郎","M","N","赶集走南街，寻船往东南。"]],
    5:[["记账吏","A","B","药庐里多机关，别把自己绕进墙角。"]]
}

static func _post(land:Terrain,row:Array) -> RefCounted:
    var duty:=new()
    duty.job=row[0]
    duty.who=row[1]
    var point:=Vector3(row[2],row[4]+land.rise(row[2],row[3]),row[3])
    duty.pos=land.place(point)
    duty.heading=Vector2(row[5],.63)
    duty.mirror=row[5]<0
    duty.line=row[6]
    if row.size()>7:duty.dye=row[7]
    if not duty.pos.is_finite():push_error("Unreachable post %d %s %s"%[land.number,row[1],point])
    return duty

static func roster(land:Terrain) -> Array:
    var list:=[]
    var posts:Array=POSTS.get(land.number,[])
    for post in posts:list.append(_post(land,post))
    var drills:Array={
        1:[[42.18,13.12,1,0],[45.37,13.12,-1,1],[43.47,17.6,1,0],[46.55,17.6,-1,1],
            [42.69,22.07,1,2],[45.78,22.07,-1,0],[59.17,15.0,-1,2],[56.04,15.0,1,0],[58.62,20.26,-1,1],[55.49,20.26,1,2]],
        4:[[63.,27.,1,1],[66.,27.,-1,0],[72.,27.,1,2],[75.,27.,-1,0]]}.get(land.number,[])
    for r in drills:
        var line:String=["起手先稳住后脚。这一式得慢练。","我练的是收剑。刺出去容易，停在对方袖前才难。","师兄，往旁边让半步，别叫剑穗扫着。"][r[3]]
        list.append(_post(land,["drill","武堂弟子",r[0],r[1],4.8 if land.number==1 else 2.4,r[2],line,r[3]]))
    for move in WALKS.get(land.number,[]):
        var duty:=new()
        duty.who=move[0]
        duty.job="walk"
        duty.pos=land.target(move[1])
        duty.line=move[3]
        duty.way.append(duty.pos)
        duty.way.append_array(land.route(duty.pos,move[2]))
        list.append(duty)
    for i in list.size():
        list[i].phase=fposmod(.44*i+.39,2.03)
        if list[i].job=="walk": list[i].advance(land,.63+i*.16)
    return list

func advance(land:Terrain,dt:float) -> void:
    elapsed+=dt
    moving=false
    if job!="walk" or way.size()<2:return
    if pause>0.:
        pause=maxf(0.,pause-dt)
        return
    var speed:=1.66 if "卫" in who else 2.19
    var length:=dt*speed
    while length>.0001:
        var goal:=way[to]
        var delta:=Vector2(goal.x-pos.x,goal.z-pos.z)
        var span:=delta.length()
        var amount:=minf(length,span)
        if span>.0001:
            heading=delta.normalized()
            pos=land.walk(pos,heading*amount)
            stride+=amount
            moving=true
        length-=amount
        if span-amount>.0001:break
        pos=goal
        if to==way.size()-1 or to==0:
            step=-step
            pause=1.85+phase
            to+=step
            break
        to+=step
