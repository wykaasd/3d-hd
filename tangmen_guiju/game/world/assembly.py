"""Write the installation ledger and data consumed by architecture.gd.
Coordinates of put() are X,Z,floor elevation in metres, consistent with the atlas.
"""
from pathlib import Path
import json, math, random

root=Path(__file__).resolve().parent
out={}
ledger=["# 六图建模包实装表","","源文件、选件与校验见 [SOURCES.md](SOURCES.md)。每行均对应 sets.json 中一个模型实例。原位替换保留地表、台阶和阻挡，背景件落在可走区之外。坐标列为 X、Z、底标高 Y（米），旋转为绕 Y 轴度数。",""]
rr=random.Random(861)
def put(model,x,z,y=0.,scale=1.,yaw=0,what="",motion="",align="base"):
    if isinstance(scale,(float,int)): scale=[scale]*3
    row=[model,round(x,3),round(z,3),round(y,3),[round(a,3) for a in scale],yaw,what,motion,align]
    parts.append(row)
def pair(name,x,z,y,s=1,yaw=0,what=''):
    for suffix in ['','Roof']:put("AncestralRoof" if suffix and name=="AncestralHall" else name+suffix,x,z,y,s,yaw,what,align='local')
def hide(*seq):
    for item in seq: hidden.extend(range(item[0],item[1]+1) if isinstance(item,tuple) else [item])
def grove(coords,base=0,s=1):
    for p in coords:
        x,z,y=p if len(p)==3 else (*p,base)
        put('OldPine',x,z,y,s*rr.uniform(.75,1.24),rr.randint(0,359),'坡松',align='stem')
def post(n,w):
    for i,item in enumerate(w['lights']):
        x,z,y=[item[k] for k in ['x','z','y']]
        foot=w['solids'][len(w['solids'])-len(w['lights'])+i]['y']
        if n==4 or (n==1 and i in (1,2,6)):
            put('Lamp',x,z,foot,(.61,(y-foot)/4.07,.61),0,'灯位 '+str(i+1),align='stem')
        elif n==6 or n==5:
            put('PalaceLamp1',x,z,foot,(.36,(y-foot)/4.56,.21 if n==6 and i in (6,7) else .36),0,'灯位 '+str(i+1),align='stem')
        else:
            put('StoneLamp',x,z,foot,(1.08,(y-foot)/1.2,1.08),0,'灯位 '+str(i+1),align='stem')
    for i,item in enumerate(w['solids']):
        if item['kind']!='tree':continue
        hide(i)
        x,z=(item['x']+item['X'])*.5,(item['z']+item['Z'])*.5
        # The new bridges reach beyond the previous scenic boundaries.
        if n==2 and x>96 and 32<=z<=37:x=103
        if n==4 and x>=94 and z<42:x=101.6
        if n==4 and x>89 and 24.5<z<25.5:z=24.1
        put('OldPine',x,z,item['y'],rr.uniform(.66,1.17)*(.6 if n==4 else 1),rr.randint(0,359),'原树替换',align='stem')
def begin(n):
    global parts, hidden, w, num
    num=n
    w=json.loads((root/'maps'/('%02d'%n)/'walk-data.json').read_text(encoding='utf-8'))
    parts,hidden=[],[]
    post(n,w)
def end():
    out[str(num)]={"hide":sorted(set(hidden)),"parts":parts}
    ledger.extend([f"## MAP_{num:02d} · {len(parts)} 组","","|部件|用途|位置|缩放 X Y Z|朝向|动效|","|---|---|---|---|---:|---|"])
    for model,x,z,y,sc,yaw,what,motion,align in parts:ledger.append(f"|{model}|{what}|{x}, {z}, {y}|{', '.join(map(str,sc))}|{yaw}|{motion}|")
    ledger.append("")
begin(1)
hide((101,106),(738,757),(1638,1666),(1720,1746),(1859,1916),(1941,1946),(1949,1956))
put('Tablet',4.85,58.96,0,.8,-14,'A 朱书界石')
put('RegisterFrame',16.54,34.86,2.4,.78,0,'B 报名榜')
put('RegisterBoard',16.54,34.91,3.21,.8,0,'B 报名榜字板')
for i,a in enumerate(w['solids']):
    if a.get('name','')=='山货木箱':put('Cargo',(a['X']+a['x'])/2,(a['Z']+a['z'])/2,a['y'],(.75,.61,.58),0,'B 货箱')
put('MaplePavilion',51,5.14,4.68,(1.68,1.21,1.04),0,'H 听竹亭')
# A high hall beyond the examination pavilion, with the two hillside wings.
pair('AncestralHall',51,-3.2,7.25,(1.51,1.06,1.78),0,'听竹亭后正堂')
for x,model in [(34.45,'WestBelfry'),(67.55,'EastBelfry')]:
    put(model,x,3.2,5.64,1.48,0,'钟鼓楼')
put('WestRange',39.45,4.19,4.8,(.98,1.16,.95),0,'鸣钟廊后厢')
put('WestFletcher',63.02,4.26,4.8,(.93,.99,.94),0,'东武库')
for x,model in [(48.92,'WestStandard'),(53.08,'EastStandard')]:
    put(model,x,23.33,4.8,.74,0,'演武院武旗')
put('EastTimeBell',37.5,10.5,4.83,.34,0,'西廊晨钟')
# The outer court is framed by a wide lecture house and watch towers.
pair('AncestralHall',16.5,15.1,4.8,(1.16,.83,1.41),0,'百机坪讲武楼')
for x,model in [(2.62,'WestBelfry'),(30.28,'EastBelfry')]:
    put(model,x,19.21,3.56,1.08,0,'百机坪角楼')
put('WestRange',1.29,33.8,2.4,(1.18,1.08,.96),90,'值房')
put('StaffRack',31.97,28.59,2.4,.95,-90,'D 兵器架')

grove([(-3,59,-.3),(19,61,-.3),(19,55,-.2),(-2,46,-.3),(-5,49,-.2),(.5,38,-2),(1,31,-1),(1,24,0),(6.7,12.4,1.2),(31.5,16,1),(28.1,15.5,3.),(24.,11.,1.8),(72.,4.,5.),(70.3,16.6,.7),(67.8,-2.,4.5),(42,43.4,-1),(54,41,-1),(68,43,0),(94,31,.1),(94,26,1),(93,10,2),(95,2,3),(69,4,3),(45,3,3),(58,5,3),(26,54,-1),(37,56,-1),(51,57,-1),(66,54,-1)],s=1.21)
end()

begin(2)
hide((23,41),(49,53),59,(72,81),103)  # 原木方由问诊桌替换
put('EastAxle',16.5,21,-.34,1.18,0,'E 沟渠木架')
put('EastRotor',16.5,21,2.14,1.05,0,'E 水车','wheel','pivot')
put('Counter',46.5,22.5,2.4,(.321,.64,.72),0,'J 药台')
put('BucketL',42.9,39.23,.55,.88,0,'O 晒架木桶')
put('WestWindlass',82.6,19.54,4.8,.54,0,'M 吊梯绞盘')
put('Cargo',85.14,37.9,2.4,(.63,.7,.48),0,'L 柴棚备件')
for a in w['solids'][7:15]:put('Garden',(a['X']+a['x'])/2,(a['Z']+a['z'])/2,.23,(.55,.65,.32),90,'E 药垄')
put('Wall',4,33.5,-.23,.85,90,'谷口挡土墙')
for x,z,y,s in [(-6,19,.23,1.33),(-4,24,.14,1.23),(-5,29,.36,1.05),(-6.8,32,.32,.9),(-14,29,.26,.84),(-7,43,.23,1.1),(-4.,47,.31,1.29)]:
    put('OldPine',x,z,y,s,round(z*73)%360,'坡松',align='stem')
# 与 cascade.gd 的岩肩共用落点。沿瀑布两侧疏植，不占水道。
for x,z,y,scale,yaw in [(12.4,4.2,14.63,.59,-15),(18.9,5.1,19.34,.72,84),(21.7,6.1,18.2,.41,93),
                        (26.39,7.22,17.46,.36,15),(33.69,6.9,15.58,.4,-113),(35.69,-.9,16.62,.84,32),
                        (38.65,-2.66,12.64,.4,46),(38.57,-4.77,12.91,.73,-20),(40.1,-4.15,9.77,.53,-147)]:
    put('OldPine',x,z,y,scale,yaw,'瀑口崖松',align='stem')
grove([(30,57,-.3),(60,52,-.3),(61,56,-.3),(33,56,-.3),(3,45,-1),(-1,30,-1),(36,31,-.82),(36,19.8,1.9),(6,7,.5),(15,6,1.5),(24,9,1.5),(35,5,1.2),(50,-1,2),(52,6,1),(55.7,5,-1.2),(60,21,-1),(66,56,-1),(80,53,-1),(89,49,-1),(102,44,.45),(109,5,1.6),(101.1,18,2.7),(68,1,3.1),(56,4,1.9)],s=1.27)
end()


begin(3)
hide((292,323))  # 炉房屋身、柱列与门窗由整座毒窑替换
pair('WestForge',69,3.49,4.72,(1.28,1.04,1.15),0,'K 毒窑炉门')
put('WestFletcher',82.9,3.89,4.66,(.88,.92,.99),0,'L 裂缝偏房')
put('WestRange',55.15,4.54,4.76,(.89,.81,.94),0,'M 运渣小屋')
put('WestWindlass',58.45,13.5,4.8,.547,0,'M 运渣斗绞盘')
put('EastAxle',42.47,35.91,.18,.87,0,'E 水轮架')
put('EastRotor',42.47,36.33,2.29,.93,0,'E 水轮','wheel','pivot')
put('MaplePavilion',8.37,34.68,.53,.89,0,'D 芦席石棚')
put('Cargo',19.43,52.36,2.4,.71,0,'C 运炭箱')
put('WestStandard',10.06,60.44,1.36,.95,0,'A 防瘴幡')
put('EastStandard',13.94,60.44,1.36,.95,0,'A 防瘴幡')
put('StonePagoda',15.14,42.51,1.72,.7,0,'B 石镇')
for x,z in [(45,45),(57,51)]:put('Incense1',x,z,1,.41,0,'G 废药铁鼎')
put('StonePagoda',74.16,30.15,1.26,.88,0,'I 试风塔')
grove([(4,61,1.25),(18,60,.12),(24,54,1.2),(23,46,1.1),(27,57,1.2),(31,44,1.3),(36,60,-.3),(50,61,-.3),(64,62,-.9),(74,54,.8),(81,44,2.7),(83,48,2.7),(77,27,2.6),(81,24,2.5),(84,29,2.5),(57,31,2.3),(48,35,2.1),(46,22,2.3),(21,22,.4),(13,22,1.9),(9,30,1.5),(-3,30,1.2),(14,9,6),(22,8,5.9),(36,8,5.7),(51,4,5.4)],s=1.17)
end()

begin(4)
hide((4,12),(32,43),(69,80),(111,116))
put('House1',22,12.1,2.27,(1.45,1,1.06),0,'C 公药行')
put('House2',34,11.3,2.18,(1.02,.91,.9),-90,'秤房边楼')
put('House0',7.78,26.8,2.29,(1.4,1.05,.71),90,'A 市口粮铺')
put('House3',44.1,19,2.25,(1.38,1.07,1.05),-90,'F 武堂西配房')
pair('AncestralHall',69,.1,4.73,(1.34,1.03,1.21),0,'J 演武正楼')
for x,m in [(50,'WestBelfry'),(88,'EastBelfry')]:put(m,x,-.36,4.78,1.55,0,'武堂望楼')
for i in range(32,44,3):
    a=w['solids'][i]; put('Parasol',(a['X']+a['x'])*.5,(a['Z']+a['z'])*.5,2.4,.69,0,'D 修伞摊')
for i in range(69,81,2):
    a=w['solids'][i]; put('EastStandard' if i<75 else 'WestStandard',(a['X']+a['x'])*.5,(a['Z']+a['z'])*.5,4.8,.65,0,'J 武堂旗')
for i in [111,114]:
    a=w['solids'][i]; put('Barge',(a['X']+a['x'])*.5,(a['Z']+a['z'])*.5,-.52,1.68,0,'L 货船','boat')
put('Handcart',3.84,33.32,2.32,.93,18,'A 回谷车')
put('WestGate',2.44,31.46,2.4,(.64,.81,.62),0,'A 车道关口')
put('Festival',16.5,22.5,2.4,(.744,.84,.78),0,'B 牌坊灯串')
put('Stand0',16.5,25.6,2.4,(.62,.78,.68),0,'B 药行摊')
put('Remedies',25.5,19.74,2.4,(.74,.88,.78),0,'C 药柜')
put('Awning0',25.5,19.35,2.4,(.68,.78,.73),0,'C 翻晒棚')
put('Stand1',34.48,31.54,2.4,(.61,.74,.7),0,'D 修伞小架')
put('StaffRack',52.5,25.85,2.4,.79,0,'G 裂甲架')
put('EastTimeBell',70.5,25.5,2.4,.404,0,'H 演武报时钟')
put('WestWindlass',70.5,40.5,2.4,.55,0,'I 货斗绞车')
for x in (54,84):put('StaffRack',x,16.12,2.12,1.4,0,'演武兵器架')
put('Teahouse',22.5,43.45,0,.93,0,'E 茶桌')
put('Stand2',37.48,49.4,0,(.63,.76,.8),0,'M 南街小摊')
put('Wine',52.1,49.89,0,.72,0,'N 酒瓮')
put('Steamer',48.71,46.25,-.14,1.06,0,'南街蒸笼')
for i,x in enumerate([32,39.8,47.6,55.4,63.2]):
    put(['House0','House3','House2'][i%3],x,42.73,-.52,(.85,.76,.64),0,'南街水榭')
    put('Awning2' if i%2 else 'Awning0',x,45.21,0,.94,0,'南街彩棚')
    put('Banner',x-1.89,45.3,-.21,.82,0,'南街酒旗',align='stem')
for x in range(29,68,3):put('Parapet',x,46.14,-.2,(1.33,1,1),0,'南街石栏')
for x,z,yaw in [(8,48,20),(17,59,-31),(43,57,-7),(85,44,-20),(91,62,8)]:
    put('Barge',x,z,-.45,1.19,yaw,'江船','boat')
grove([(0,30,-.2),(7.5,45,-1.9),(14,12,1),(36,14,2),(31,1,1),(41,34,-.8),(62,14.97,-2.85),(78,15,-2.52),(90,13,0),(101,22,-.35),(90,43,-.25),(83,45,-.45),(10,44,-.55)],s=1.15)
end()


begin(5)
# Peripheral gallery modules face inward, while the original numbered
# drawers, gears, passage locks and interactable mirror remain in place.
for z in (57,48,28):
    for m,x in [('West',42.16),('East',47.84)]:
        put(m,x,43.12 if m=='West' and z==48 else z,2.38,(1.,.87,.95 if m=='West' and z==48 else 1.08),0,'月门夹廊' if z!=28 else '暗阶前夹廊')
put('SilkNorth',37.82,32.87,2.28,(.88,.79,1.),0,'药屏背墙')
put('Counter',36.4,34.34,2.38,(.69,.9,.61),0,'折屏外药案')
for z in (30.6,39.57):put('ForgeWest',56.23,z,2.36,(1,.8,1.03),180,'东廊漏窗')
put('North',22.5,21.24,4.76,(1.45,.86,1.21),0,'D 秤房百眼柜')
for z,depth in [(27.3,1.05),(34.9,.52),(43.9,.79)]:put('West',12.35,z,4.72,(1,.87,depth),0,'风室西药墙')
put('East',32.49,28.14,4.77,(1,.8,1.24),0,'账室东柜')
put('East',32.68,42.4,4.77,(1,.8,1.02),0,'砂室东柜')
put('North',27.86,3.85,0,(1.32,.74,.81),0,'I 经架暗壁')
put('SilkNorth',38.82,3.92,0,(.7,.8,.9),0,'K 连弩暗壁')
put('ForgeNorth',64.37,6.07,0,(1.01,.91,1.13),0,'J 送烟机房')
put('ForgeWest',73.88,13.2,0,(1,.88,1.58),180,'J 回风墙')
put('EastRotor',62.88,6.95,1.87,.69,0,'J 转轮','wheel','pivot')
put('Cargo',67.42,10.43,.1,.72,0,'J 封烟货箱')
put('WestWindlass',33,10.5,1.68,.71,0,'L 案梁收索')
for x in (39.2,50.8):put('FeastNorth',x,.52,0,(.72,.94,1),0,'N 血门夹壁')
for x in [39.89,50.11]:put('Incense1',x,3,-.1,.67,0,'N 封路铁鼎')
for x in [38.7,51.3]:put('StonePagoda',x,60.1,1.43,1.01,0,'A 守门灯塔')
end()

begin(6)
hide((107,130))
for x in (33,57):
    put('Incense1',x,45,3.18,.49,0,'黑铁柱铜炉')
for x in (37.68,52.32):
    put('Incense1',x,58.14,-.6,.82,0,'A 缚魂鼎')
for x in (12,78):
    put('ForgeNorth',x,22.01,4.63,(1.24,1.01,.95),0,'东西升台铜壁')
put('EastRotor',78,25.41,9.36,1.07,0,'I 回风轮','wheel','pivot')
put('WestWindlass',72,43.68,2.14,.8,0,'D 分流绞架')
for x in (24.12,65.88):
    put('EastTimeBell',x,34.82,-.49,.79,0,'铜钟镇魂')
for x in (23.5,30.9,51.4,64):
    put('ForgeNorth',x,18.36,2.39,(1.04,1.35,1),0,'J 地室祭墙')
for x in [36.39,53.61]:put('StonePagoda',x,20.27,2.37,.85,0,'J 榻侧封魂柱')
for x,model in [(41.3,'BannerMapleWest'),(48.7,'BannerMapleEast')]:
    put(model,x,20.,2.4,.8,0,'J 夺舍阵幡',align='stem')
for x in (30,60):
    put('StonePagoda',x,9.33,5.16,.94,0,'LM 记忆残塔')
for x in (33,57):
    put('Tablet',x,-1.3,4.58,1.93,0,'往生界碑','float')
for x in (22,68):
    put('MaplePavilion',x,-4.25,4.29,1.41,0,'识海亭倒影','float')
put('MountainGate',45,-4.16,4.3,1.37,0,'N 寄魂裂隙投影','float')
for x in [10.2,79.8]:put('ProcessionLamp1',x,47,-.69,1.,0,'C/D 侧牢明灯')
end()
(root/'sets.json').write_text(json.dumps(out,ensure_ascii=False,separators=(',',':')),encoding='utf-8')
(root/'kit'/'ASSEMBLY.md').write_text('\n'.join(ledger),encoding='utf-8')
print('instances',*[len(s['parts']) for s in out.values()])
