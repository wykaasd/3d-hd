"""Qingxi cast notes. Stable names join the game scripts to the costume workshop."""
from pathlib import Path
import json
import re

ROOT = Path(__file__).resolve().parents[1]
# Character name, cut (0 ceremonial, 1 travel, 2 cross-collar, 3 cloud cape),
# hairstyle or headdress, silk colour, lining, knot, and optional beard/eyewear.
DESIGNS = """
阿禾 2 tail 386E83 22506B C64030
娘 3 magnolia A44251 296A68 F5CA82
御剑人 0 flowing 283B56 60989A C03233
周婆婆 2 low 785A81 533D65 D58D76
桃儿 3 twins EC887D AE4156 80C8AF
石头 1 sprout 4489A3 3D6388 ECAC42
柳伯 0 bun 455F85 38516F C19663 long
田叔 1 straw BC8741 86502B 456F61 moustache
桂婶 3 pin C57750 743F40 E1CA83
赵叔 2 wrap 896349 544034 A8C3AE beard
沈婶 2 braid BB6240 924232 F6C586
魏叔 1 straw 778456 4A745E DB9248
林伯 2 cap 506B7D 274355 BA663B beard
阿梨 3 braid E5979A 995979 F5E1B9
陌生少年 2 flowing 6E789F 364C67 C6E9DE
茶娘芸姐 3 pin 499886 225D61 D35B49
挑夫石大 1 straw C88743 916039 7CBC9A moustache
船娘春水 2 braid BF5569 763951 F9BA72
桥头翁 2 straw 5B8696 35596C A86E48 long
巡丁韩武 1 guard 304366 213654 C34437 beard
小满 3 twins E17A93 C43F52 91D1B1
货郎高福 1 bun 809549 57682D D97C3A beard
杏娘 2 magnolia E5894E A84B3C FCD995
阿雀 3 braid 9974BD 644588 EBAE6F
陆掌柜 0 cap A46F37 6E3626 C14E3D long specs
方药师 2 doctor 428362 245746 C7A36B beard
绣娘玉檀 3 flowing C372A3 824779 E7C185
陈夫子 0 master 374E69 233149 B8965A long specs
小砚 2 sprout 52A3B2 296381 C3433B
桂姨 3 low 8E749F 694B71 E6B0B2
孟行舟 1 wrap 4D8D8B 246A6A B45245
卫执事 0 guard 3E6081 213954 C44242 beard
苏师姐 3 flowing 87C8AE 28736B BC463B
林小竹 2 twins DE956C B46246 6FBBA2
赵屠户 1 straw A8373F 702D37 C99549 moustache
余生 1 tail 5374A5 30466B E6BE64
严婆婆 2 low 629C89 325B5A EAC37A
陶桃 3 twins E05275 B53758 FCC581
楚棠 0 pin 7483BD 465582 D6898A
铜匠周铁 1 cap A75B36 6F452C E29B54 beard
舟子阿榆 1 straw 3C919D 245A6B E7AE5F
卖伞人 3 magnolia 9965A6 733D79 E79C9C
渔家小弟 1 wrap 54A880 286650 EDA756
许老板 0 bun A55338 703A38 D2AF67 long
青衫客 2 tail 488D87 205655 ACD5BD
信使江川 1 cap BD414C 7B313E E8BA76
陆兰 2 braid C7C473 787B42 C66A64
法远先生 0 monk 617B91 90633D D6AC67 long
小柿子 3 sprout EC9940 C95A30 8CC677
宋医官 0 doctor 84BEB4 2D716B CA9C58 beard specs
顾二娘 3 low BD648F 774063 EDB785
何玉麒 2 cap 457F7C 334662 D68248
苗嫂 2 wrap CF8554 805040 92C2AE
阿豆 3 twins 7484BF 605689 F5C560
顾行商 1 straw 93733D 725133 BD4335 moustache
小药童 2 sprout 89B991 396F61 D88351
江采莲 3 braid E39B94 A75B68 5BA694
谭师傅 2 bun 63659A 494971 CB8441 long
墨生 2 tail 5D7382 314457 95AE9A
何镖头 1 guard 804136 442D39 E4AE4B beard
阿钰 3 tail BB6755 893946 9FCCAC
林铁匠 1 cap 43566D 25344A D47F37 beard
丁木匠 1 wrap A26B43 57392F 7EA083
东门卫 1 guard 485C7C 223452 C34235
柳书生 2 scholar 99B9C2 436C83 789E73
祝先生 0 master 656C56 464D43 C7854F long
小荞 2 braid EAB677 995950 CC4350
道姑云容 0 bun B4C8CD 567D8A 5D9585
值门弟子 1 guard 496C86 243B54 CABA6E
杜老汉 2 straw 728653 3E5337 D0964E beard
纸鸢儿 3 twins 6FBDB9 3C7691 E7555F
余茶娘 2 pin 8BAB60 566C3F E2B561
周戏倌 0 opera C45658 722C4D 70C7BC
染坊何娘 3 low 666EAC 434781 B5C98A
赵船工 1 straw 588881 314E5E BC8046
卖鱼翁 1 straw 51758B 2F4759 B89661 long
江小渔 3 braid 72BDAF 397269 DD7559
秦脚夫 1 wrap 966955 764031 91B2B3
鲁掌柜 0 cap 71434A 4D2F3F CA9848 long
渔娘阿碧 2 braid 4D9B90 295A5D E3B478
卖花婆 3 magnolia 956477 743F57 E9C16D
吴七 1 bun 728A5F 41533E C88252
石青 2 wrap 4D7799 384460 DBAD6B
薛嫂 2 low C18C6E 985155 89A88A
温砚 2 scholar 90A490 4A6E62 C59452
柳三叔 1 bun 80706B 584744 DE925B long
鹿儿 3 twins E8B878 B55C48 589F83
执枪弟子 1 guard 213556 314A68 BB3934
锻造弟子 1 bun 356E6B 31524C CD7133 beard
机弩弟子 3 flowing 489C98 226865 B13831
执枪弟子·二 1 bun 273D61 345370 C04738
执枪弟子·三 1 tail 213956 33556D 9D393D
执枪弟子·四 1 guard 293655 42536B BE533A moustache
执枪弟子·五 1 wrap 234264 345777 C74734
执枪弟子·六 1 braid 233755 2C5369 AD3936
执枪弟子·七 1 cap 242F4A 3C5066 A34239 beard
执枪弟子·八 1 flowing 1F3657 354A70 B64233
锻造弟子·二 1 wrap 386E61 264F4D D78A3A
机弩弟子·二 3 braid 479D94 27686B BB483E
机弩弟子·三 1 tail 388982 245E64 BB4931
机弩弟子·四 3 low 49908E 2A5C60 A53836
机弩弟子·五 1 bun 397F7C 27595C B4553D beard
机弩弟子·六 3 pin 4AA69D 256964 C74838
机弩弟子·七 1 wrap 469993 28635F B94632
机弩弟子·八 3 tail 44938F 226660 A63A37
"""
SEATED = {'娘','孟行舟','吴七','青衫客','顾行商','柳书生'}
# Each row follows the placement order of one training group in disciples.gd.
# Keep the first recruit's original resource name for existing references.
DISCIPLES = {
    '执枪弟子': ('tm_guard', '守卫', [
        ('boy',1.77), ('boy',1.79), ('aunt',1.71), ('boy',1.81),
        ('boy',1.74), ('aunt',1.69), ('boy',1.78), ('boy',1.75)]),
    '锻造弟子': ('tm_smith', '铁匠', [('farmer',1.75), ('aunt',1.69)]),
    '机弩弟子': ('tm_bow', '弩手', [
        ('aunt',1.68), ('aunt',1.65), ('boy',1.73), ('aunt',1.70),
        ('boy',1.76), ('aunt',1.67), ('boy',1.71), ('aunt',1.64)]),
}

def roster():
    def read(path):
        return (ROOT/path).read_text(encoding='utf-8-sig')
    jobs = {}
    for job, members in json.loads(read('living/people/daily.gd').split('const JOBS=')[1].split('}')[0].rstrip().rstrip(',')+'}').items():
        jobs.update(dict.fromkeys(members,job))
    bodies = dict(re.findall(r'''\[['"]([^'"]+)['"],['"](elder|aunt|granny|boy|girl|farmer)['"],''', read('tools/townsfolk.cjs')))
    town = json.loads(read('townsfolk.json'))
    village = [a for a in json.loads(read('journey.json'))['actors'] if a['name']]
    cast = {'阿禾': ('hero','少年',1.64,'主角'), '娘': ('mother','aunt',1.60,'母亲'),
            '御剑人': ('rider','boy',1.82,'云中客')}
    for a in village+town:
        name = a['name']
        cast[name] = (a['kind'] if a.get('town') else 'village_%02d'%village.index(a),
                      bodies[name] if a.get('town') else a['kind'],a['height'],jobs[name])
    for group,(prefix,job,members) in DISCIPLES.items():
        for i,(body,h) in enumerate(members):
            name = group if i == 0 else group+'·'+'一二三四五六七八'[i]
            code = prefix if i == 0 else f'{prefix}_{i+1}'
            cast[name] = (code,body,h,job)
    rows = {}
    for idx,line in enumerate(DESIGNS.strip().splitlines()):
        name,cut,hair,main,lining,knot,*extras=line.split()
        code,body,h,job=cast[name]
        rows[name]=dict(code=code,job=job,height=round(h,3),body=body,cut=int(cut),hair=hair,
                        main=main,lining=lining,knot=knot,extras=extras,idx=idx)
    assert rows.keys()==cast.keys() and len(rows)==len(village)+len(town)+21
    assert len({row['code'] for row in rows.values()}) == len(rows)
    return rows
