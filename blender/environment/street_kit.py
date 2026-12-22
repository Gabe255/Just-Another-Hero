"""What people on the street are busy with. Run blender -b -t 3 -P blender/environment/street_kit.py. Shares build_kit.py's helpers.
Held things: Broom and Axe are drawn along +Z from the lower hand, so the game only has to point them at the other hand.
"""
from pathlib import Path
src=(Path(__file__).resolve().parent/'build_kit.py').read_text()
exec(src[:src.index('# Compact cab and long-roof')])
W="fbf4e2";T="c98a4b";K="1a1d2b";S="8f99ad"
def pawn(x,y,z,c,tall=.055):
    bar((x,y,z),(x,y+tall,z),.016,c,6,.008);oval(x,y+tall,z,.013,.013,.013,c,6)
start()
bar((0,0,0),(0,.05,0),.28,S,12,.24);bar((0,.05,0),(0,.7,0),.05,S,8);bar((0,.7,0),(0,.75,0),.46,T,8)
box(0,.757,0,.5,.014,.5,"5b3420")
for i in range(8):
    for j in range(8):
        if (i+j)%2:box(-.21+i*.06,.766,-.21+j*.06,.058,.008,.058,W)
for i,j,c,t in [(0,0,W,.09),(1,1,W,.05),(3,1,W,.05),(2,3,W,.05),(4,0,W,.1),(6,1,W,.05),(5,2,W,.07),(1,6,K,.05),(3,5,K,.05),(4,7,K,.1),(6,6,K,.05),(7,7,K,.08),(4,4,K,.05),(2,7,K,.07)]:pawn(-.21+i*.06,.768,-.21+j*.06,c,t)
for i,c in enumerate([W,K,W]):pawn(.33,.752,-.1+i*.05,c)
for s in [-1,1]:
    bar((0,0,s*.82),(0,.04,s*.82),.17,S,10);bar((0,.04,s*.82),(0,.42,s*.82),.04,S,8);bar((0,.42,s*.82),(0,.48,s*.82),.2,"d8434a",12,.19)
finish("Chess")
start()
bar((0,0,-.45),(0,0,1.0),.016,T,8);bar((0,0,1.0),(0,0,1.08),.03,"d8434a",8,.07)
loft([[(x*.8,-.035,1.08),(x*.8,.035,1.08),(x,.03,1.16),(x,-.03,1.16)] for x in (-.13,.13)],"d8434a")
loft([[(x*.95,-.03,1.15),(x*.95,.03,1.15),(x*1.2,.05,1.36),(x*1.2,-.05,1.36)] for x in (-.13,-.06,0,.06,.13)],"e9c46a")
finish("Broom")
start()  # guitar: body at the origin, neck runs +Z, strings face +Y
def disc(z,r1,r2,y,h,c):
    loft([[(r1*cos(tau*i/14),y+k,z+r2*sin(tau*i/14)) for i in range(14)] for k in (0,h)],c)
disc(-.13,.19,.17,-.05,.1,"c9772f");disc(.09,.145,.13,-.05,.1,"c9772f")
disc(-.13,.17,.15,.05,.006,"eab464");disc(.09,.125,.11,.05,.006,"eab464")
disc(.02,.05,.05,.057,.004,K);box(0,.062,-.19,.12,.016,.03,K)
box(0,.045,.42,.05,.03,.48,"5b3420");box(0,.045,.72,.075,.026,.14,"5b3420")
for x in (-.045,.045):
    for z in (.68,.72,.76):oval(x,.045,z,.012,.01,.012,"ffd23c",6)
finish("Axe")
start()  # open case with coins
def case(y,lid):
    r=[(-.42,.21),(-.2,.23),(.0,.16),(.16,.17),(.3,.09),(.78,.085)]
    for (z1,a),(z2,b) in zip(r,r[1:]):
        loft([[(-a,y,z1),(a,y,z1),(a,y+.03,z1),(-a,y+.03,z1)],[(-b,y,z2),(b,y,z2),(b,y+.03,z2),(-b,y+.03,z2)]],K)
        loft([[(-a+.03,y+.03,z1),(a-.03,y+.03,z1),(a-.03,y+.045,z1),(-a+.03,y+.045,z1)],[(-b+.03,y+.03,z2),(b-.03,y+.03,z2),(b-.03,y+.045,z2),(-b+.03,y+.045,z2)]],"b8324a")
        for s in [-1,1]:bar((s*a,y+.05,z1),(s*b,y+.05,z2),.035,K,6)
case(0,False)
for i in range(11):
    a=i*2.4;r=.035+.012*i
    bar((r*cos(a),.045,-.2+r*sin(a)),(r*cos(a),.056,-.2+r*sin(a)),.02,"ffd23c" if i%3 else S,8)
for x,z,t in [(-.06,-.05,.3),(.07,.05,-.5)]:box(x,.05,z,.13,.006,.06,"6fbf73",0,.0,t)
finish("Case")
start()
box(0,.2,0,.78,.36,.24,K,.0,.03);box(0,.46,0,.5,.03,.05,S)
for s in [-1,1]:box(s*.24,.42,0,.03,.08,.05,S)
for s in [-1,1]:
    bar((s*.25,.18,.115),(s*.25,.18,.14),.135,"ff4fae",14);bar((s*.25,.18,.135),(s*.25,.18,.15),.105,"2a2f45",14,.05)
box(0,.25,.125,.16,.1,.02,"+45e0ff");box(0,.12,.125,.18,.05,.02,S)
for i in range(4):box(-.06+i*.04,.34,.125,.028,.02,.02,"ffd23c")
finish("Boombox")
start()  # window washers' cradle, long side against the glass (glass at -Z)
box(0,.05,0,3.2,.1,.8,S)
for z in (-.4,.4):
    for y in (.55,1.05):bar((-1.6,y,z),(1.6,y,z),.025,"ffb13b",6)
    for x in (-1.6,-.55,.55,1.6):bar((x,.1,z),(x,1.05,z),.025,"ffb13b",6)
for x in (-1.6,1.6):
    for y in (.55,1.05):bar((x,y,-.4),(x,y,.4),.025,"ffb13b",6)
    bar((x,1.05,-.3),(x,1.75,0),.03,S,6);bar((x,1.05,.3),(x,1.75,0),.03,S,6);bar((x,1.75,0),(x,16,0),.014,K,5)
    box(x,.35,.3,.24,.34,.2,"3c8fff")
box(0,.32,.42,2.9,.36,.03,"ff7a2f")
bar((-.9,.1,.15),(-.9,.42,.15),.13,"45b6ff",10,.16);bar((-.9,.4,.15),(-.9,.43,.15),.14,W,10)
finish("Cradle")
start()
loft([[(-.1,.1+k,z1),(.1,.1+k,z1),(.1,.115+k,z1),(-.1,.115+k,z1)] for z1,k in ((-.42,.055),(-.3,0),(.3,0),(.42,.055))],"ff4f6d")
loft([[(-.09,.115+k,z1),(.09,.115+k,z1),(.09,.121+k,z1),(-.09,.121+k,z1)] for z1,k in ((-.4,.05),(-.3,0),(.3,0),(.4,.05))],K)
for z in (-.24,.24):
    box(0,.085,z,.06,.03,.08,S)
    for s in (-1,1):bar((s*.06,.045,z),(s*.1,.045,z),.043,W,10)
finish("Board")
start()  # hoop, court on +Z, rim centre at (0,3.05,.62)
bar((0,0,-.7),(0,2.4,-.7),.09,"3a4256",8,.075);bar((0,2.4,-.7),(0,3.3,-.05),.07,"3a4256",8)
box(0,3.45,0,1.5,1.0,.05,W);box(0,3.3,.03,.6,.45,.012,"d8434a");box(0,3.3,.036,.5,.35,.012,W)
for y in (2.96,3.94):box(0,y,.03,1.5,.05,.02,"d8434a")
for x in (-.73,.73):box(x,3.45,.03,.05,1.0,.02,"d8434a")
n=14
for i in range(n):
    a,b=tau*i/n,tau*(i+1)/n
    bar((.23*cos(a),3.05,.62+.23*sin(a)),(.23*cos(b),3.05,.62+.23*sin(b)),.016,"ff7a2f",6)
    if i%2==0:
        c=tau*(i+1)/n
        bar((.23*cos(a),3.04,.62+.23*sin(a)),(.13*cos(c),2.62,.62+.13*sin(c)),.007,W,4);bar((.23*cos(a),3.04,.62+.23*sin(a)),(.13*cos(a-tau/n),2.62,.62+.13*sin(a-tau/n)),.007,W,4)
box(0,3.05,.33,.12,.04,.2,"ff7a2f")
finish("Hoop")
start()
oval(0,0,0,.12,.12,.12,"e8742f",14)
for a in (0,.785,1.571,2.356):
    pts=[(.1215*cos(tau*i/16)*cos(a),.1215*sin(tau*i/16),.1215*cos(tau*i/16)*sin(a)) for i in range(17)]
    for p,q in zip(pts,pts[1:]):bar(p,q,.004,K,4)
finish("Ball")
start()  # easel, canvas faces +Z
for x in (-.42,.42):bar((x,0,.18),(x*.25,1.75,-.05),.024,T,6)
bar((0,0,-.55),(0,1.6,-.07),.024,T,6);box(0,.82,.1,.9,.04,.09,T)
box(0,1.2,.05,.86,.68,.04,W)
box(0,1.2,.072,.8,.62,.01,"8fd3ff")
for x,h,c in [(-.33,.3,"5b6cc9"),(-.2,.42,"38425e"),(-.08,.26,"d8434a"),(.05,.5,"5b6cc9"),(.18,.34,"e0a33a"),(.31,.24,"38425e")]:box(x,.89+h*.5,.079,.11,h,.012,c)
oval(.27,1.4,.078,.06,.06,.008,"ffd23c",10);box(0,.915,.084,.8,.05,.012,"3f8f6f")
finish("Easel")
start();box(0,.012,0,.62,.024,1.75,"*ffffff");box(0,.027,0,.5,.006,1.6,"fff1cf");finish("Mat")
start()  # hot dog cart, customer side +Z
box(0,.62,0,1.7,.7,.8,"d8434a",0,.05);box(0,.98,0,1.8,.06,.9,S)
for i in range(-3,4):box(i*.24,.62,.405,.12,.66,.012,W)
for x in (-.6,.6):bar((x,.28,.36),(x,.28,.42),.28,K,14);bar((x,.28,.42),(x,.28,.435),.16,S,12)
box(-.45,1.06,-.1,.7,.12,.5,K)
for i in range(5):bar((-.7,1.14,-.28+i*.09),(-.2,1.14,-.28+i*.09),.03,"b5532f",7)
box(.5,1.12,-.05,.55,.24,.45,"ffd23c",0,.03)
for i in range(3):
    x=.32+i*.18
    bar((x,1.24,-.2),(x,1.24,.1),.05,"eab464",7);bar((x,1.28,-.22),(x,1.28,.12),.028,"b5532f",6)
for i,c in enumerate(["ffd23c","d8434a"]):bar((.0+i*.1,1.01,.3),(.0+i*.1,1.17,.3),.032,c,8,.028);
bar((0,1.0,0),(0,2.35,0),.03,S,6)
m=10
for i in range(m):
    a,b=tau*i/m,tau*(i+1)/m
    loft([[(0,2.62,0),(1.25*cos(a),2.18,1.25*sin(a)),(1.25*cos(b),2.18,1.25*sin(b))],[(0,2.58,0),(1.25*cos(a),2.14,1.25*sin(a)),(1.25*cos(b),2.14,1.25*sin(b))]],"d8434a" if i%2 else W)
    x,z=1.24*cos((a+b)/2)*.95,1.24*sin((a+b)/2)*.95
bar((-.8,1.55,.3),(-.8,1.0,.3),.02,S,6)
finish("HotCart")
start();box(0,0,0,.4,.05,.07,S);bar((0,0,0),(0,0,-.0001-.3),.018,T,6);box(0,0,.045,.42,.03,.03,K);finish("Squeegee")
bpy.ops.export_scene.gltf(filepath=str(root/'game/assets/city/Street.glb'),export_format='GLB',export_yup=True,export_animations=False,**({'export_vertex_color':'ACTIVE'} if bpy.app.version>=(4,2,0) else {'export_colors':True}))
