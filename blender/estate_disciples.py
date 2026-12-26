"""Small Tangmen figures facing +Z. UV.x tags rigid groups for ambient motion."""
from math import cos, sin, tau
import bpy
import luoxia as kit
from tang_school import p, up, face, beam, turned, box, complete, gold, brass, red, jade

NAVY='192c48'
INK='182130'
HAIR='272031'
LEATHER='604037'
HEM='e5c584'
STEEL='a4c3cc'
TEAL='176965'
CREAM='f5dcc1'


def _shape(origin, rows, n=10):
    """Oval profiles describing separate lantern sleeves, robes and heads."""
    prev=None
    for y,rx,rz,c in rows:
        ring=[origin+p(rx*sin(tau*i/n),y,rz*cos(tau*i/n)) for i in range(n)]
        if prev:
            kit.join(prev,ring,c)
        else:
            face(ring[::-1],c)
        prev=ring
    face(prev,c)


def _oval(at,x,y,z,c,n=8):
    _shape(at,[(-y*.95,x*.39,z*.39,c),(-y*.43,x*.92,z*.92,c),
               (.29*y,x,z,c),(.91*y,x*.49,z*.49,c)],n)


def _head(role,skin):
    smith=role=='Smith'
    head=p(0,1.296,.032)
    _shape(head,[(-.205,.073,.088,skin),(-.165,.154,.152,skin),
                 (-.094,.217,.19,skin),(.049,.234,.207,skin),
                 (.159,.184,.17,skin),(.195,.107,.081,skin)],16)
    _oval(head+p(0,.056,-.076),.265,.233,.229,HAIR,14)
    for s in (-1,1):
        _oval(head+p(.219*s,-.051,.008),.043,.061,.036,skin,6)
        # Ivory, iris, upper lash and pinprick glint.
        eye=head+p(.087*s,-.045,.182)
        _oval(eye,.05,.043,.015,'fff1d9')
        _oval(eye+p(-.004*s,0,.012),.031,.042,.012,HAIR)
        _oval(eye+p(-.012,.013,.025),.009,.01,.005,'fff3dc',5)
        beam(eye+p(-.039*s,.054,.019),eye+p(.049*s,.076,-.009),.012,HAIR,5,.006)
        beam(head+p(.192*s,.115,.068),head+p(.211*s,-.123,.061),.056,HAIR,7,.012)
        if role=='Student':
            beam(head+p(.225*s,-.085,.011),head+p(.225*s,-.158,.012),.009,gold,5)
            _oval(head+p(.225*s,-.168,.012),.018,.028,.018,jade,6)
    beam(head+p(-.036,-.117,.174),head+p(.036,-.117,.174),.008,'a74e3f',6)
    if smith:
        _shape(head+p(0,-.125,.067),[(-.121,.041,.047,HAIR),(-.046,.108,.078,HAIR),
                                     (-.01,.127,.089,HAIR)])
    # Swept fringe and a narrow band around the tied crown.
    for i in range(-3,4):
        x=i*.055
        beam(head+p(x,.164,.047),head+p(x-.037,.057+.045*cos(i),.217-.008*i*i),
             .067,HAIR,7,.012)
    _shape(head+p(0,0,-.023),[(.092,.25,.247,brass),(.109,.257,.251,brass),
               (.161,.236,.243,red if smith else TEAL),(.171,.229,.236,gold)],14)
    knot=head+p(0,.275,-.099)
    turned(knot, [(-.048,.105,gold),(.007,.102,brass),(.03,.12,gold)],9)
    _oval(knot+up*.063,.127,.106,.127,HAIR,10)
    if role=='Student':
        for s in (-1,1):
            beam(knot,knot+p(.139*s,-.225,-.238),.076,HAIR,7,.052)
            beam(knot+p(.139*s,-.225,-.238),knot+p(.204*s,-.636,-.228),.063,HAIR,7,.011)
        beam(knot-p(.185,0,0),knot+p(.185,0,0),.018,gold,6)
    if role=='Guard':
        for i in (-1,0,1):
            beam(knot+p(i*.054,-.019,.108),knot+p(i*.118,.176-.03*abs(i),.121),
                 .048,brass,4,.006)


def _boots(role):
    for s in (-1,1):
        dx,dz={'Smith':(.225,.078),'Student':(.216,.169),'Guard':(.157,.038)}[role]
        ankle=p(s*dx,.107,s*dz)
        knee=p(s*dx*.83,.362,s*dz*.71+.057)
        beam(p(.106*s,.65,0),knee,.108,NAVY,8,.102)
        beam(ankle,knee,.079,INK,8,.097)
        for t,c in ((.86,brass),(.71,LEATHER),(.23,LEATHER)):
            beam(ankle.lerp(knee,t),ankle.lerp(knee,t+.08),.089+.018*t,c,8)
        _shape(p(dx*s,0,dz*s+.038),[(0,.088,.144,INK),(.029,.092,.149,LEATHER),
               (.086,.088,.143,INK),(.128,.081,.081,INK)],8)


def _coat(role,c):
    _shape(p(0,0,0),[(.405,.272,.181,NAVY),(.433,.272,.182,brass),
           (.49,.265,.178,c),(.712,.194,.14,c),(.847,.209,.15,c),
           (1.023,.248,.173,c),(1.094,.179,.131,c),(1.136,.115,.098,INK)],12)
    for s in (-1,1):
        beam(p(.125*s,1.11,.089),p(-.116*s,.794,.126+.032*s),.032,HEM,5)
        beam(p(.144*s,1.098,.083),p(-.099*s,.783,.151+.03*s),.026,NAVY,5)
        face([p(.009*s,.688,.148),p(.118*s,.684,.126),p(.19*s,.289,.151),
              p(.055*s,.373,.224)],TEAL if role!='Smith' else LEATHER)
        beam(p(.117*s,.69,.13),p(.19*s,.289,.152),.012,brass,5)
    _shape(p(0,0,0),[(.678,.214,.16,INK),(.7,.22,.164,brass),
                     (.762,.217,.17,LEATHER),(.781,.219,.17,gold)],12)
    box(0,.729,.177,.149,.094,.044,brass)
    _oval(p(0,.733,.209),.042,.037,.019,jade)
    if role=='Smith':
        box(0,.916,.171,.29,.248,.042,LEATHER)
        for s in [-1,1]:
            beam(p(s*.124,1.038,.184),p(s*.148,1.102,.023),.022,brass,5)
    else:
        for s in (-1,1):
            beam(p(0,.735,-.16),p(.236*s,.278,-.266),.052,TEAL,4,.026)
        _oval(p(-.21,.708,.06),.072,.09,.069,LEATHER)


def _sleeve(s,elbow,c,guard=False):
    shoulder=p(s*.211,.992,0)
    beam(shoulder,elbow,.105,c,8,.116)
    _oval(shoulder,.121,.11,.121,c)
    if guard:
        _shape(shoulder, [(-.067,.145,.133,gold),(-.044,.149,.133,brass),
                          (.064,.13,.116,'455375'),(.123,.075,.079,brass)],8)
    _oval(elbow,.109,.098,.101,c)


def _wrist(elbow,hand,c,skin):
    def at(t): return elbow.lerp(hand,t)
    for a,b,r,tone in [(0,.42,.101,c),(.40,.48,.104,gold),(.48,.89,.075,LEATHER),
                       (.54,.6,.081,brass),(.83,.917,.074,brass)]:
        beam(at(a),at(b),r,tone,8,r*.93)
    _oval(hand,.073,.073,.07,skin)
    _oval(hand+p(-.052,.032,.021),.043,.032,.036,skin,6)


def _spear():
    x,z=.42,.243
    beam(p(x,.02,z),p(x,1.913,z),.026,LEATHER,8)
    for h in (.033,.879,1.124,1.77):
        beam(p(x,h,z),p(x,h+.059,z),.038,brass,7)
    turned(p(x,1.817,z),[(-.17,.094,red),(-.035,.039,red),(0.,.062,gold),
                          (.11,.101,STEEL),(.445,.005,STEEL)],6)
    beam(p(x,1.845,z+.051),p(x,2.146,z+.03),.021,TEAL,4,.007)


def _bow():
    box(0,.886,.455,.094,.091,.775,LEATHER)
    for s in (-1,1):
        a,b,d=p(0,.932,.681),p(.274*s,.932,.668),p(.422*s,.941,.537)
        beam(a,b,.041,brass,5,.036)
        beam(b,d,.036,TEAL,5,.022)
        beam(d,p(0,.942,.232),.009,HEM,4)
    beam(p(0,.974,.202),p(0,.974,.876),.014,HEM,5)
    beam(p(0,.974,.868),p(0,.974,.997),.045,STEEL,4,.003)
    box(0,.987,.252,.014,.079,.103,red)


def _figure(role):
    cloth={'Guard':NAVY, 'Smith':'316462', 'Student':'21817d'}[role]
    skin={'Guard':'efb88a', 'Smith':'d49368', 'Student':'ffd3ac'}[role]
    groups=[]
    def mark(tag):
        groups.extend([tag]*(len(kit.vertices)-len(groups)))
    _boots(role)
    mark(0.)
    _coat(role,cloth)
    mark(.25)
    _head(role,skin)
    mark(.50)
    poses={
        'Guard': [((- .34,.739,.012),(-.193,.74,.145)),((.375,.768,.09),(.42,1.,.243))],
        'Smith': [((-.42,.95,.16),(-.417,1.225,.267)),((.345,.76,.063),(.252,.782,.307))],
        'Student': [((-.329,.784,.157),(-.064,.87,.245)),((.294,.839,.257),(.04,.856,.546))]
    }
    for s,(e,h) in zip((-1,1),poses[role]):
        elbow,hand=p(*e),p(*h)
        _sleeve(s,elbow,cloth,role=='Guard')
        mark(.75)
        _wrist(elbow,hand,cloth,skin)
        if role=='Smith' and s<0:
            beam(hand-p(0,.143,.046),hand+p(0,.345,.112),.033,LEATHER,7)
            box(-.417,1.554,.366,.157,.143,.313,INK)
            box(-.417,1.554,.363,.176,.153,.084,brass)
            box(-.417,1.554,.526,.162,.145,.045,STEEL)
            mark(1.)
        else: mark(.75)
    if role=='Guard': _spear()
    if role=='Student': _bow()
    mark(.75)
    complete(role)
    mesh=bpy.data.objects[role].data
    uv=mesh.uv_layers.new(name='Motion')
    for loop in mesh.loops:
        uv.data[loop.index].uv=(groups[loop.vertex_index],0.)


def build_disciples():
    for role in ('Guard','Smith','Student'):
        _figure(role)
