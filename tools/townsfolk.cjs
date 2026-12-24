const fs=require('node:fs')
const {chromium}=require('playwright')
const people=[
 ['茶娘芸姐','aunt',84.56,.72,'新煎的野茶，喝一碗再过桥吧。','门楼那边挂灯笼，便是赶集的日子。',0],
 ['挑夫石大','farmer',87.12,4.16,'水涨得急，过桥别挨着边儿走。','我从青溪村赶来，还没歇过脚。',1,4.9],
 ['船娘春水','aunt',99.97,5.13,'下游就是渡口。','我家的船系在东边木桩上。',2],
 ['桥头翁','elder',88.36,1.15,'这石桥比我年岁还大。','岸上那棵树是我小时候栽的。',3],
 ['巡丁韩武','boy',101.77,.44,'过了牌坊沿街往东，塔就在广场北面。','今天测灵，家家都把孩子带来了。',4],
 ['小满','girl',103.65,4.79,'你也来看仙师吗？','你听，塔上的铃声！',5,4.6],
 ['货郎高福','boy',105.94,1.47,'青溪的谷子刚到！','来买香囊还是发簪？',6,5.2],
 ['杏娘','aunt',109.26,1.25,'山里摘的果子，脆得很。','给我娘捎几个回去。',7],
 ['阿雀','girl',111.46,4.98,'师兄说灵根像树根，我想亲眼看看。','塔上那颗珠子会发光！',8,5.8],
 ['陆掌柜','elder',112.39,.75,'客房都住满了，只剩一间临街的。','楼上坐着几位远道来的客官。',9],
 ['方药师','boy',114.86,1.16,'这把草药，还得再晒半天。','青溪山里有好药材。',10],
 ['绣娘玉檀','aunt',117.63,4.65,'这匹云锦是从府城来的。','我在等南来的货船。',11,3.6],
 ['陈夫子','elder',118.89,1.13,'求仙先学识字，来日才读得懂典籍。','我带了两个学生来应试。',12],
 ['小砚','boy',121.1,1.35,'赶集的钱还剩两文，够买块糖。','夫子叫我别走远。',13,3.2],
 ['桂姨','granny',123.2,6.22,'往北望，那飞檐下面就是问仙塔。','我那孙女还在排队呢。',14],
 ['孟行舟','boy',125.7,2.12,'一年才开一次山门，别误了时辰。','我昨天从山那边赶过来。',15,4.4],
 ['卫执事','boy',131.92,-3.44,'问仙塔前，先登记，再候钟。','测灵大殿尚未开门，先在广场稍候。',16],
 ['苏师姐','aunt',134.34,-3.31,'灵石有五光，待钟鸣才会显现。','别怕，届时把手轻放在石上便好。',17],
 ['林小竹','girl',130.45,-1.84,'我娘说静下心就不会怕。','我想跟山上的姐姐学剑。',18],
 ['赵屠户','farmer',129.71,1.03,'孩子进去，我在这守着。','要是真选上了，真舍不得。',19],
 ['余生','boy',130.75,.2,'我从没见过这么高的塔。','数过了，一共七层。',20],
 ['严婆婆','granny',136.28,1.1,'我活了这么多年，见过三回仙人。','听说有灵根的人，万里挑一。',21],
 ['陶桃','girl',135.14,-1.12,'昨晚我梦见自己会飞了！','等我测完，也去买串糖。',22],
 ['楚棠','aunt',137.31,5.25,'这水面倒映着整座塔呢。','我家就在东街尽头。',23,3.65],
 ['铜匠周铁','boy',142.55,1.38,'炉火正旺，来打剑么？','塔檐的铜铃，也是我师父做的。',24],
 ['舟子阿榆','farmer',141.72,11.34,'等潮水落下再开船。','这条河一路向南。',25],
 ['卖伞人','aunt',146.4,1.35,'油纸伞，挡雨也遮阳。','姑娘们最爱青竹纹。',26],
 ['渔家小弟','boy',149.48,4.45,'我爹今天捞到一条金鳞鱼。','等会儿给你瞧瞧。',27,4.8],
 ['许老板','elder',151.88,1.29,'码头刚卸了一批好货。','木船在街南头。',28],
 ['青衫客','boy',153.66,6.42,'前路还远，不急于一时。','小兄弟，且在此地歇脚。',29,-8.1],
 ['信使江川','boy',123.87,7.87,'借过，给塔里的急信！','清河镇今日真热闹。',30,-14],
 ['陆兰','aunt',105.72,7.1,'河岸的风吹得人心里舒坦。','若得了闲，去码头瞧瞧。',31,6.4],
 ['法远先生','elder',133.23,6.4,'你看石上的五行，环环相生。','入道之前，先问本心。',32,2.9],
 ['小柿子','girl',128.41,5.17,'哥哥，这里也能看见塔尖吗？','好多人呀。',33,-4.3],
 ['宋医官','boy',139.64,1.48,'排了半日队，累了过来坐。','镇上的病人，我都认得。',34],
 ['顾二娘','aunt',119.43,7.91,'听说有人踏剑过江。','这几天来赶集的人真不少。',35,3.6],
 ["店小二","boy",119,1.4,"客官靠里坐，窗边那桌还空着。","今早刚开了一坛桂花酿。",36,2.2],
 ["苗嫂","aunt",125,2.8,"新蒸的笋丁包，咬开当心烫。","蒸汽一上来，就快出笼啦。",37,0],
 ["阿豆","girl",117,3.7,"我在等爹吃完茶。","那边还有栗子糕呢。",38,7],
 ["顾行商","farmer",128,4.7,"东门车多，咱们走南桥。","茶叶得赶在雨前送到。",39,10],
 ["小药童","boy",139,2.1,"筛子里的是紫苏叶。","晒到叶子一捻就碎，便能收了。",40,1.8],
 ["江采莲","aunt",133,6.9,"别踩着地上的绣线。","这颜色用的是山里采的栀子。",41,4],
 ["谭师傅","elder",146,6.8,"这条街的匾额，多半是我写的。","写招牌，字得经得起远看。",42,6],
 ["墨生","boy",155,2,"我去书院送纸。","北边的坡，背着纸可不好爬。",43,7],
 ["何镖头","farmer",199,3.2,"镖车让到路边了。","进镇就得把马牵稳。",44,7],
 ["阿钰","aunt",212,1.6,"我替师父来取一把药锄。","老周认得我的记号。",45,4],
 ["林铁匠","farmer",223,-1.8,"这把剪子刚开过刃。","拿稳了，别碰刀口。",46,0],
 ["丁木匠","elder",243,2,"那艘乌篷船才换了新舵。","老木料耐水。",47,5],
 ["东门卫","boy",258,1.86,"过了门，沿官道走。","天黑前要落闩。",48,0],
 ["柳书生","boy",174,-35,"听见读书声了吗？","翻过坡就到书院。",49,6],
 ["祝先生","elder",153,-43,"纸上的山，终究得亲自去看看。","今日读的是游记。",50,0],
 ["小荞","girl",129,-34,"我在找一只白猫。","它喜欢趴在墙头。",51,7],
 ["道姑云容","aunt",205,-46,"院里的桂花开得早。","这几日香气最盛。",52,6],
 ["值门弟子","boy",180,-63,"山里雾厚，师兄还没回来。","先在这里歇歇。",53,0],
 ["杜老汉","elder",117,-14,"墙根的兰草是我栽的。","你瞧，又发新芽了。",54,9],
 ["纸鸢儿","girl",223,-15,"风从东边来！","线再放长一点。",55,8],
 ["余茶娘","aunt",191,26,"茶汤要趁热喝。","檐下有空座。",56,0],
 ["周戏倌","boy",172,22,"今晚唱一出踏云归。","听见锣响就开场。",57,6],
 ["染坊何娘","aunt",123,35,"绸子得在背阴处晾。","水色清，染出来才透亮。",58,6],
 ["赵船工","farmer",201,37,"小船吃水浅，过桥方便。","货多得用大船。",59,11],
 ["卖鱼翁","elder",141,57,"鲫鱼还在篓里蹦呢。","这鱼拿来煨汤最好。",60,0],
 ["江小渔","girl",151,55,"我帮爷爷看鱼篓。","猫儿来过两回啦。",61,7],
 ["秦脚夫","farmer",218,57,"担子沉，劳驾让一让。","这趟运的都是新茶。",62,8],
 ["鲁掌柜","elder",246,58,"货单上还缺两箱布。","问过船家再付账。",63,0],
 ["渔娘阿碧","aunt",184,66,"那条青篷船早上才回。","船上有新采的莲蓬。",64,5],
 ["卖花婆","granny",171,56,"折枝丹桂带回去吧。","放在窗下能香好几天。",65,6],
 ["吴七","boy",114,22,"南边有戏听。","再晚就没位置啦。",66,8],
 ["石青","boy",233,20,"今日轮我去买颜料。","画山水少不了石青。",67,8],
 ["薛嫂","aunt",152,21,"我去接小女儿下学。","她喜欢绕路看戏。",68,7],
 ["温砚","boy",201,-15,"师姐要的书已经找到了。","得赶在日落前送去。",69,9],
 ["柳三叔","elder",214,-35,"山道的石头滑得很。","多亏有人铺了新路。",70,8],
 ["鹿儿","girl",154,-54,"先生说山顶能望到江。","等雾散了再去吧。",71,6]
]
function head(){
 const id=pose.identity
 const child=[5,8,13,18,20,22,27,33,38,51,55,61,71].includes(id)
 const female=woman||girl||grandma
 const width=[10,12,11,9,11,10,12][id%7]
 const chin=[33,35,32,34,34][id%5]
 const tone=[['#fbc18c','#ffe1ac','#b9694c'],['#dd9258','#f7b278','#975339'],['#ffc391','#ffe2b6','#cb7755'],['#ebae7c','#ffd498','#ab5d42']][id%4]
 const [face,lit,edge]=tone
 const mane=old?['#625961','#887976','#b8abab'][id%3]:['#312332','#301f24','#3d2c29','#221c2b','#512f2b'][id%5]
 const gloss=old?'#e5dcc0':['#74424b','#84543c','#634651'][id%3]
 const cap=[4,9,10,12,16,24,30,34,36,46,48,50,53,57,63].includes(id)
 const accent=trim
 context.save()
 context.translate(side?1:0,child?1:0)
 if(female&&id%3===2)for(const sign of [-1,1])line(mane,[32+sign*10,17,32+sign*12,35,32+sign*10+hand,44],4)
 if(!cap&&![27,32,15].includes(id)){
 if(girl||id%7===0){bun(20,13,5);bun(44,13,5)}
 else if(female||id%3!==1)bun(side?25:31,8,6)
 }
 disk(mane,32,21,width+3,13,true)
 line(gloss,[20,18,24,13,32,10,38,12],2)
 if(!rear){
 context.save()
 if(side)context.translate(3,0)
 const left=32-width,right=32+width
 fill(edge,[left,20,26,15,39,17,right,21,right-1,29,37,chin,29,chin,left+1,29],true)
 fill(face,[left+2,20,27,16,38,16,right-1,21,right-2,28,36,chin-1,29,chin-1,left+3,28])
 fill(lit,[left+3,21,32,17,39,20,39,27,34,chin-3,27,chin-4])
 disk(edge,left+1,25,2,3,true);rect(face,left,24,2,2)
 if(female)disk(gold,left+1,29,1,1)
 const gap=4+(id%3===1?1:0)
 for(const sign of [-1,1]){
 const eye=side?(sign<0?29:37):31+sign*gap
 const slope=(id%3)-1
 const span=side&&sign>0?2:3
 line(mane,[eye-1,21-sign*slope,eye+span,21+sign*slope],id%6===1?2:1)
 if(blink||id%6===3||old&&id%2===0)line(ink,[eye-1,25,eye,24,eye+2,24,eye+3,25])
 else{
 rect(ink,eye-1,23,span+1,1)
 rect(ink,eye,24,span,(child||id%4===0)?4:2)
 rect('#fff7d1',eye,24)
 if(female)rect(ink,eye+(sign>0?span:-2),22,2)
 }
 if(female||child)rect('#eb896a',eye,28,3)
 if(id===12||id===34||id===9){
 line('#513226',[eye-2,23,eye+4,23,eye+4,27,eye-2,27,eye-2,23])
 rect('#513226',31,24,4)
 }
 }
 const nose=side?36:32
 rect(edge,nose,26,id%2+1,2)
 rect('#9a4234',nose-1,chin-4,voice?4:3,voice?2:1)
 if(id%4===2)rect(dark,nose+2,chin-5)
 if(!female&&!child&&[1,3,4,6,9,10,12,16,19,24,28,32,34,39,42,44,46,50,54,60,63,70].includes(id)){
 line(mane,[nose-5,30,nose-1,28,nose+1,28,nose+5,30],2)
 if(old||id%2===0){
 fill(mane,[24,29,30,32,37,32,41,29,38,36,33,old?43:37,29,37],true)
 line(gloss,[27,32,31,34,33,old?40:36])
 }
 }
 if(id===4||id===24)line(edge,[27,19,25,24,24,29])
 if(id%3===0)fill(mane,[19,20,23,15,33,12,42,16,44,21,33,17,30,21,29,17,24,24,22,28])
 else if(id%3===1)fill(mane,[19,20,24,12,39,12,44,18,43,21,38,17,24,17,22,25])
 else fill(mane,[20,18,30,11,40,13,43,21,38,18,36,22,32,17,26,20,26,17,21,25])
 context.restore()
 }else line(gloss,[21,22,26,28,32,29,41,24],2)
 if(id===32){
 disk('#b59a81',31,14,12,6,true)
 disk('#dfbd94',30,14,10,5)
 rect('#f2d4ae',24,12,6,2)
 for(let index=0;index<7;index++)disk('#844527',24+index*3,37+Math.round(Math.sin(index*.52)*4),1,1,true)
 }else if(id===12){
 fill('#30303b',[20,17,21,12,22,5,26,2,38,2,41,6,43,17],true)
 rect('#635867',23,6,3,8);rect('#ae8350',20,15,24,2);rect('#f5de9c',30,14,4,4)
 }else if(id===27||id===15){
 fill(id===27?'#176871':'#7b3b27',[17,17,19,10,27,5,43,9,46,18,42,16,24,19],true)
 line(trim,[18,17,28,15,44,17],2)
 if(id===15)line(ink,[23,21,27,22,29,21],2)
 else line('#176871',[18,15,13,22,14,28],3)
 }else if(cap){
 const crown=id%3
 fill(ink,[17,17,20,12,23,5+crown*2,39,5+crown*2,43,11,47,17])
 rect(robe,22,10,20,6);rect(trim,18,15,28,2);rect(gold,side?38:31,13,4,5)
 if(id===16||id===4)rect(ink,11,14,42,2)
 }else if(female){
 var pin=id%2===0?22:42
 line(gold,[pin-6,9,pin+6,14],2)
 disk(accent,pin,12,4,3,true);rect(cream,pin-1,11,2,2)
 line(gold,[pin-3,14,pin-3,21])
 }else if(farmer){
 fill('#975529',[8,19,31,5,56,19,55,21,10,21],true)
 fill('#eeb555',[10,19,30,6,52,18])
 for(let index=-3;index<=3;index++)line('#9a6535',[31+index,8,31+index*6,18])
 }else if(id%3===1){
 rect(robe,19,15,26,4);rect(trim,19,16,25);rect(gold,34,16,3,3)
 }
 context.restore()
}
async function make(){
 const browser=await chromium.launch({channel:'chrome'})
 try{
 const page=await browser.newPage()
 const source=fs.readFileSync('../Qingxi3D/folk-art.js','utf8')
 const body=source.slice(0,source.indexOf(' function head()'))+head.toString()+source.slice(source.lastIndexOf(' const cream='))
 await page.addScriptTag({content:body.replace('costumes[kind]||costumes.boy','pose.palette')})
 await page.exposeFunction('png',(id,src)=>fs.writeFileSync(id+'.png',Buffer.from(src.split(',')[1],'base64')))
 await page.evaluate(async ({people,extraOnly})=>{
 function canvas(width,height){
 const sheet=document.createElement('canvas');sheet.width=width;sheet.height=height
 return sheet.getContext('2d')
 }
 const group=canvas(1056,1584)
 group.imageSmoothingEnabled=false
 group.fillStyle='#ebd3a6';group.fillRect(0,0,1056,1584)
 for(const [name,kind,left,depth,line1,line2,identity] of people){
 const brush=canvas(512,1152)
 const hue=[174,29,350,195,222,347,83,18,260,33,133,324,207,194,262,181,208,163,20,355,218,165,343,227,19,193,281,142,15,177,350,61,207,31,168,321][identity] ?? (identity*137+19)%360
 const palette=[16,32,48,68,22,67].map((bright,index)=>'hsl('+ (index>3?((hue+147)%360):hue)+','+(index===0?30:identity%4===0?48:53)+'%,'+bright+'%)')
 for(const [index,dir] of ['front','right','back','left'].entries())for(let mode=0;mode<4;mode++)for(let col=0;col<8;col++){
 const sprite=canvas(64,72)
 drawResident(sprite,kind,{identity,palette,dir,time:col*.32,phase:col/8,walking:mode===1,talking:mode===3})
 brush.drawImage(sprite.canvas,col*64,(index*4+mode)*72)
 }
 const across=(identity%9)*117,down=Math.floor(identity/9)*198
 group.drawImage(brush.canvas,0,0,64,72,across-4,down+11,128,144)
 group.font='bold 20px KaiTi';group.textAlign='center';group.fillStyle='#372521';group.fillText(name,across+59,down+178)
 if(identity>=36||!extraOnly)await png('art/qh_'+identity,brush.canvas.toDataURL())
 }
 await png('screenshots/residents',group.canvas.toDataURL())
 },{people,extraOnly:process.argv.includes("--new")})
 }finally{await browser.close()}
 const actors=people.map(([name,body,left,depth,first,second,id,reach])=>({
 name,kind:'qh_'+id,height:([5,8,13,18,20,22,27,33,38,51,55,61,71].includes(id)?1.18:body==='aunt'?1.59:1.7)+(id%4)*.028,
 dir:'front',speed:reach?(.55+id%5*.19):0,route:reach?[[left,depth,1],[left+reach,depth,1.8]]:[[left,depth,0]],words:[first,second],outside:true,town:true
 }))
 if(fs.existsSync('townsfolk.json')){
   const residents=JSON.parse(fs.readFileSync('townsfolk.json','utf8'))
   for(const actor of actors){
     const current=residents.find(person=>person.kind===actor.kind)
     if(current)Object.assign(actor,{route:current.route,speed:current.speed,words:current.words,dir:current.dir})
   }
 }
 fs.writeFileSync('townsfolk.json',JSON.stringify(actors,null,1))
}
make()
