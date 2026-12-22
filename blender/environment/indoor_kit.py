"""Everything inside the buildings: shop fixtures, cafe, home, arcade, pharmacy, books, police, trophies.
Run blender -b -t 3 -P blender/environment/indoor_kit.py [-- sheet.png]. Metres, Y up, fronts face +Z, origin on the floor.
Shares the drawing helpers of build_kit.py. '*' = tintable paint, '+' = lit, '~' = glass.
"""
from pathlib import Path
src=(Path(__file__).resolve().parent/'build_kit.py').read_text()
exec(src[:src.index('# Compact cab and long-roof')])
import sys
random.seed(4)
OAK="b9794a";OAKD="8a5434";WAL="6a4030";WHT="f3efe4";STL="aeb9c8";GRY="59647c";RED="d8434a";YEL="f4b63a";GRN="3fa06a";BLU="3c6fd0";PUR="8a5bc8";PNK="ef7fa8";TEA="2ba7a5";ORG="ee7b3c";CRM="ffe9c4"
FUN=[RED,YEL,GRN,BLU,PUR,ORG,TEA,WHT,PNK]
pick=random.choice
rnd=random.uniform
def legs(w,d,h,r,c,inset=.06):
    for a in [-1,1]:
        for b in [-1,1]:bar((a*(w/2-inset),0,b*(d/2-inset)),(a*(w/2-inset),h,b*(d/2-inset)),r,c,8)
def cush(x,y,z,a,b,d,c,r=.07): # soft block: rounded top and bottom edges
    r=min(r,b*.48,a*.3,d*.3)
    def ring(k,h):return [(x+i*(a/2-k),h,z+j*(d/2-k)) for i,j in [(-1,-.55),(-.75,-1),(.75,-1),(1,-.55),(1,.55),(.75,1),(-.75,1),(-1,.55)]]
    loft([ring(r,y-b/2),ring(r*.3,y-b/2+r*.35),ring(0,y-b/2+r),ring(0,y+b/2-r),ring(r*.3,y+b/2-r*.35),ring(r,y+b/2)],c)
def lathe(x,y,z,rows,c,n=12):loft([[(x+r*cos(tau*j/n),y+h,z+r*sin(tau*j/n)) for j in range(n)] for h,r in rows],c)
def bottle(x,y,z,s,c,cap=WHT):
    lathe(x,y,z,[(0,.045*s),(.17*s,.045*s),(.23*s,.018*s),(.27*s,.018*s)],c,8);disk(x,y+.285*s,z,.022*s,.03*s,cap,8)
def can(x,y,z,c):disk(x,y+.07,z,.042,.14,c,10);disk(x,y+.145,z,.036,.012,STL,10)
def carton(x,y,z,w,h,d,c,yaw=0):
    box(x,y+h/2,z,w,h,d,c,yaw=yaw);box(x+.0*w,y+h*.6,z+d/2*cos(yaw),w*.72,h*.3,.012,pick([WHT,CRM,YEL]),yaw=yaw)
def bag(x,y,z,w,h,c):
    loft([[(x-w/2,y+k,z-e),(x+w/2,y+k,z-e),(x+w/2,y+k,z+e),(x-w/2,y+k,z+e)] for k,e in [(0,.03),(h*.3,.07),(h*.75,.06),(h*.93,.012),(h,.012)]],c)
    disk(x,y+h*.5,z+.055,w*.26,.02,pick([WHT,YEL,CRM])) if False else box(x,y+h*.5,z+.062,w*.5,h*.28,.012,pick([WHT,YEL,CRM]))
def books(x0,x1,y,z,h=.24,d=.17,lean=True):
    x=x0
    while x<x1-.02:
        w=rnd(.022,.05);t=h*rnd(.72,1.0);c=pick([RED,BLU,GRN,YEL,PUR,TEA,CRM,"7a4034","2d3a66",WHT,ORG])
        if x+w>x1:break
        box(x+w/2,y+t/2,z,w*.92,t,d*rnd(.85,1),c)
        if w>.034:box(x+w/2,y+t*.78,z+d/2,w*.93,t*.06,.008,CRM)
        x+=w
def leafs(x,y,z,n,length,c,droop=.5,wide=.16):
    for j in range(n):
        a=tau*j/n+rnd(-.25,.25);l=length*rnd(.75,1.1);up=rnd(.35,1.0);w=wide*rnd(.8,1.15)
        dx,dz=cos(a),sin(a);px,pz=-dz,dx;rings=[]
        for t,k in [(0,.12),(.3,.8),(.62,1),(.88,.5),(1,.05)]:
            r=l*t*(.95-.25*up);h=l*(up*t-droop*t*t)
            rings.append([(x+dx*r+px*w*k*s/1,y+h+q-.05*abs(s)*k,z+dz*r+pz*w*k*s) for s,q in [(-1,.0),(0,-.03),(1,.0),(0,.012)]])
        loft(rings,pick([c,c,"3f9a55","2f8048"]))
def screen(x,y,z,w,h,c,yaw=0,frame=I,t=.05):
    box(x,y,z,w,h,t,frame,cut=.012,yaw=yaw);box(x+sin(yaw)*t*.56,y,z+cos(yaw)*t*.56,w*.9,h*.86,.012,'+'+c,yaw=yaw)
def picture(x,y,z,w,h): # a tiny drawn scene
    box(x,y,z,w,h,.03,WAL);box(x,y,z+.02,w*.86,h*.84,.01,pick(["9ad4e8","f6c77a","e79ab0"]));box(x,y-h*.24,z+.026,w*.86,h*.36,.01,pick([GRN,BLU,PUR]));disk

# ---------- shops ----------
def gondola(name,fill):
    start();box(0,.09,0,1.24,.18,.86,I);box(0,.86,0,1.2,1.4,.06,"cfd8e2")
    for s in [-1,1]:box(s*.61,.8,0,.035,1.6,.8,"8794aa")
    for k,(y,d) in enumerate([(.19,.8),(.62,.7),(1.03,.6)]):
        box(0,y,0,1.2,.04,d,WHT)
        for s in [-1,1]:
            box(0,y,s*(d/2+.008),1.2,.055,.012,YEL)
            for t in range(4):box(-.42+t*.28,y,s*(d/2+.016),.1,.04,.01,WHT)
            fill(y+.02,s*(d/2-.1),s,k)
    box(0,1.6,0,1.24,.05,.1,"8794aa");finish(name)
def snacks(y,z,s,k):
    x=-.55
    while x<.5:
        c=pick(FUN);w=rnd(.14,.2);h=rnd(.24,.34)
        for q in range(2):
            if x+w<.58:(bag if k!=1 else carton)(*( (x+w/2,y,z,w*.94,h,c) if k!=1 else (x+w/2,y,z,w*.9,h,.08,c)))
            x+=w
def pantry(y,z,s,k):
    x=-.55
    while x<.52:
        c=pick(FUN)
        for q in range(3):
            if x<.55:
                if k==0:bottle(x+.05,y,z,1.05,c,pick([WHT,I]))
                elif k==1:
                    can(x+.05,y,z,c);can(x+.05,y+.15,z,c)
                else:lathe(x+.05,y,z,[(0,.045),(.14,.045),(.17,.035)],c,8);disk(x+.05,y+.18,z,.04,.03,YEL,8)
            x+=.1
def house(y,z,s,k):
    x=-.5
    while x<.5:
        c=pick([BLU,TEA,PNK,GRN,WHT])
        if k==2:
            for q in range(2):disk(x+.08,y+.07+q*.14,z,.07,.13,WHT,12)
            x+=.17
        elif k==1:bottle(x+.06,y,z,1.25,c,pick([RED,YEL]));x+=.13
        else:box(x+.11,y+.16,z,.2,.3,.15,c,cut=.03);box(x+.11,y+.2,z+.08,.14,.12,.012,WHT);box(x+.11,y+.35,z,.07,.08,.05,YEL);x+=.25
gondola("GondolaSnacks",snacks);gondola("GondolaPantry",pantry);gondola("GondolaHouse",house)

start() # glass-door drinks fridge: bottles stand behind an open frame, glare strips sell the glass
box(0,1.1,-.36,1.3,2.2,.06,"e8edf2");box(0,.12,0,1.3,.24,.78,I);box(0,2.12,0,1.3,.18,.78,"dfe6ee");box(0,2.12,.4,1.16,.11,.02,"+9fe4ff")
for s in [-1,1]:box(s*.63,1.12,0,.05,1.9,.78,"c3cdd9")
box(0,1.1,-.31,1.2,1.8,.02,"+bfeaff")
for r in range(5):
    y=.28+r*.36;box(0,y,-.02,1.2,.025,.6,STL)
    for k in range(9):
        c=[RED,TEA,YEL,GRN,ORG][(k//3+r)%5]
        bottle(-.5+k*.125,y+.012,.12,.98,c) if r%2 else (can(-.5+k*.125,y+.012,.12,c),can(-.5+k*.125,y+.16,.12,c))
for x in [-.6,0,.6]:box(x,1.13,.38,.05,1.8,.05,I)
for y in [.26,2.02]:box(0,y,.38,1.24,.05,.05,I)
for x in [-.08,.08]:bar((x,.9,.43),(x,1.4,.43),.018,STL,6)
finish("Cooler")
start() # stacked wooden produce bins
box(0,.36,-.1,2.4,.1,1.2,OAKD);legs(2.4,1.2,.4,.05,OAKD);box(0,.62,-.6,2.4,.75,.05,OAK)
for t,(yy,zz) in enumerate([(.44,.3),(.78,-.22)]):
    box(0,yy-.02,zz,2.4,.06,.52,OAK,)
    for z in [zz-.26,zz+.26]:box(0,yy+.06,z,2.4,.16,.035,OAK)
    for x in [-1.2,-.4,.4,1.2]:box(x,yy+.06,zz,.035,.16,.52,OAKD)
    for b in range(3):
        c=[["d93a3a","f08a2c","8cc63f"],["f6d23c","7a3d8f","3f8f4a"]][t][b]
        for r in range(3):
            for k in range(6):oval(-.8+b*.8-.29+k*.116,yy+.13+(.05 if (r+k)%2 else 0),zz-.15+r*.15,.07,.065,.07,c,7)
        box(-.8+b*.8,yy+.02,zz+.285,.26,.12,.015,I);box(-.8+b*.8,yy+.02,zz+.295,.2,.03,.01,YEL)
finish("Produce")
start() # checkout with belt, register and candy
box(0,.5,0,2.6,1.0,.8,"*ffffff",cut=.05);box(0,.12,0,2.62,.2,.82,I);box(0,.62,.405,2.5,.05,.02,CRM);box(0,.3,.405,2.5,.05,.02,CRM)
box(0,1.02,0,2.7,.06,.9,WHT,cut=.06);box(.55,1.06,-.02,1.3,.03,.56,K)
for k in range(9):box(-.05+k*.15,1.077,-.02,.012,.006,.56,GRY)
box(-.62,1.12,0,.42,.14,.4,GRY,cut=.04);screen(-.62,1.4,-.05,.42,.3,"8fe8c0",.35);bar((-.62,1.18,-.05),(-.62,1.3,-.05),.03,I)
screen(-.2,1.22,.2,.12,.18,"8fd4ff",-.3,I,.03);bag(-1.06,1.05,0,.3,.42,"c49a62");carton(.35,1.08,0,.18,.26,.09,RED);bottle(.72,1.08,.05,1,GRN);can(.95,1.08,-.05,YEL)
for r in range(3):
    box(.6,.36+r*.24,.47,1.2,.03,.14,STL)
    for k in range(9):box(.07+k*.13,.43+r*.24,.47,.1,.12,.07,FUN[(k+r)%8],cut=.01)
finish("Checkout")
start() # chest freezer
box(0,.42,0,1.9,.84,.9,WHT,cut=.08);box(0,.1,0,1.86,.2,.86,I);box(0,.5,.455,1.5,.3,.015,"9fdcf5");box(0,.87,0,1.92,.08,.92,BLU,cut=.08)
box(0,.88,0,1.7,.07,.7,"+cfeeff")
for x in range(7):
    for z in range(3):box(-.7+x*.235,.93,-.22+z*.22,.18,.05,.15,FUN[(x+z*2)%8],cut=.03)
for x in [-.45,.45]:box(x,.985,0,.85,.02,.74,"~cfeeff") if False else bar((x-.4,.98,.33),(x+.4,.98,.33),.014,STL,6)
finish("Freezer")
start() # nested hand baskets, slatted sides
for k in range(5):
    y=.03+k*.07;box(0,y,0,.46,.02,.3,"a82c34",cut=.04)
    for s in [-1,1]:
        box(s*.25,y+.2,0,.03,.035,.38,"f0666c");box(0,y+.2,s*.18,.53,.035,.03,"f0666c")
        if k in (0,4):
            for j in range(9):bar((-.2+j*.05,y,s*.15),(-.22+j*.055,y+.2,s*.18),.007,RED,4)
            for j in range(6):bar((s*.22,y,-.12+j*.048),(s*.25,y+.2,-.15+j*.06),.007,RED,4)
for s in [-1,1]:bar((s*.24,.53,0),(s*.2,.68,.0),.014,I,6)
bar((-.2,.68,0),(.2,.68,0),.018,I,6);finish("Baskets")
start() # shopping cart
for s in [-1,1]:
    for z in [-.32,.36]:disk(s*.22,.05,z,.05,.03,K,8) if False else bar((s*.24-.015,.05,z),(s*.24+.015,.05,z),.05,K,10)
    bar((s*.24,.1,-.36),(s*.24,.1,.42),.018,STL,6);bar((s*.24,.1,-.3),(s*.27,.95,-.42),.018,STL,6)
box(0,.52,.02,.48,.02,.78,STL)
for y in [.58,.66,.74,.82]:
    for s in [-1,1]:bar((s*(.25+(y-.5)*.1),y,-.38),(s*(.25+(y-.5)*.1),y,.44),.008,STL,5)
    bar((-.27,y,.44),(.27,y,.44),.008,STL,5)
bar((-.28,.95,-.44),(.28,.95,-.44),.024,RED,8);bag(.06,.53,.1,.24,.36,YEL);carton(-.12,.53,-.05,.16,.3,.1,GRN);finish("Cart")

# ---------- cafe ----------
start() # bar front with slats, stone top and a glass pastry case
box(0,.55,0,4.6,1.1,.8,WAL)
for k in range(38):box(-2.2+k*.119,.6,.41,.07,.96,.04,OAK if k%2 else "a86a3e")
box(0,.08,.4,4.6,.16,.06,I);box(0,1.13,.02,4.8,.07,.98,WHT,cut=.05)
box(1.35,1.3,.12,1.5,.28,.5,"+ffe3ae");box(1.35,1.62,.0,1.6,.05,.62,I,cut=.03)
for x in [.58,2.12]:box(x,1.38,.05,.03,.44,.6,STL)
for r in range(2):
    box(1.35,1.2+r*.2,.2,1.5,.02,.42,WHT)
    for k in range(7):
        x=.72+k*.21;c=["d88a3c","8a4a28","f0c47a","c96a8a"][(k//2+r)%4]
        if (k//2+r)%4==0:oval(x,1.26+r*.2,.3,.085,.045,.06,c,8)
        elif (k//2+r)%4==1:disk(x,1.25+r*.2,.3,.06,.05,c,12);disk(x,1.285+r*.2,.3,.045,.03,PNK,12)
        else:box(x,1.25+r*.2,.3,.14,.07,.12,c,cut=.03)
box(-.5,1.3,.1,.32,.22,.28,I,cut=.04,yaw=.2);screen(-.5,1.42,.16,.34,.26,"9ff0cf",.2);lathe(.12,1.165,.24,[(0,.07),(.2,.07),(.24,.05)],"cfeaf5",10);disk(.12,1.2,.24,.06,.06,YEL,8)
for k in range(3):lathe(-1.0,1.165+k*.07,.2,[(0,.04),(.1,.055)],WHT,10)
finish("CafeBar")
start() # two-group espresso machine
box(0,.1,0,1.0,.2,.6,I,cut=.05);box(0,.42,-.08,.98,.48,.42,"c8d2dd",cut=.06);box(0,.7,-.02,1.04,.1,.6,RED,cut=.05);box(0,.5,.14,.86,.1,.02,I)
for x in [-.25,.25]:
    disk(x,.44,.2,.07,.12,I,12);bar((x,.4,.2),(x,.36,.42),.022,WAL,8);lathe(x,.21,.2,[(0,.035),(.09,.05)],WHT,10);disk(x,.52,.155,.02,.02,"+ff7a4a",8)
bar((.46,.5,.16),(.5,.24,.22),.012,STL,6)
for k in range(8):lathe(-.4+k*.115,.75,-.06,[(0,.035),(.08,.045)],[WHT,TEA,CRM][k%3],8)
box(.72,.2,0,.22,.4,.26,I,cut=.04);lathe(.72,.4,0,[(0,.05),(.2,.13),(.23,.13)],"9a6a4a",10);finish("Espresso")
start() # back shelf: mugs, beans, syrups, a trailing plant
for y in [.0,.52]:
    box(0,y,0,2.6,.05,.3,OAK);[box(s*1.1,y-.09,.02,.04,.14,.2,I) for s in [-1,1]]
    x=-1.2
    while x<1.15:
        t=pick("mmbbs")
        if t=="m":lathe(x+.06,y+.03,.03,[(0,.04),(.1,.055)],pick([WHT,TEA,RED,YEL]),10);x+=.15
        elif t=="b":box(x+.1,y+.16,.0,.18,.26,.12,pick(["c49a62","3a2a30","7a4a34"]),cut=.03);box(x+.1,y+.16,.065,.11,.1,.01,CRM);x+=.23
        else:bottle(x+.05,y+.03,.02,1.1,pick([ORG,PNK,GRN]),I);x+=.13
leafs(1.12,.62,.05,9,.34,GRN,1.2,.06);finish("BackBar")
start() # round table with cups
disk(0,.73,0,.44,.05,OAK,22);disk(0,.755,0,.4,.012,"cf9560",22);bar((0,.03,0),(0,.72,0),.035,I);disk(0,.03,0,.26,.05,I,18)
disk(.14,.768,.08,.085,.012,WHT,12);lathe(.14,.77,.08,[(0,.035),(.07,.05)],TEA,10);disk(.14,.838,.08,.042,.006,WAL,10);disk(-.16,.77,-.06,.09,.015,WHT,12);oval(-.16,.8,-.06,.07,.035,.045,"d88a3c",8);finish("CafeTable")
start()
legs(.44,.44,.45,.02,I,.03);cush(0,.48,0,.46,.07,.46,"*ffffff",.03)
for s in [-1,1]:bar((s*.19,.45,-.2),(s*.19,.92,-.26),.02,I)
loft([[(x,y,z+.02*(1-abs(x)*5)) for x,y,z in [(-.21,.66,-.25),(.21,.66,-.25),(.21,.92,-.28),(-.21,.92,-.28)]],[(x,y,z) for x,y,z in [(-.21,.66,-.21),(.21,.66,-.21),(.21,.92,-.24),(-.21,.92,-.24)]]],OAK);finish("CafeChair")
start()
disk(0,.74,0,.19,.07,"*ffffff",16);bar((0,.02,0),(0,.72,0),.03,STL);disk(0,.02,0,.2,.03,I,16)
for j in range(12):
    a,b=tau*j/12,tau*(j+1)/12;bar((.15*cos(a),.28,.15*sin(a)),(.15*cos(b),.28,.15*sin(b)),.012,STL,5)
finish("Stool")
start() # deep leather armchair
cush(0,.3,0,.72,.24,.72,"*ffffff",.1);cush(0,.45,.05,.6,.16,.62,"*ffffff",.07);cush(0,.72,-.32,.74,.72,.2,"*ffffff",.09)
for s in [-1,1]:cush(s*.43,.42,.02,.18,.5,.8,"*ffffff",.08)
legs(.8,.66,.14,.03,OAKD,.04);cush(.08,.64,-.14,.34,.3,.13,YEL,.05);finish("Armchair")

# ---------- home ----------
start() # sofa: three seats, throw and cushions
cush(0,.28,0,2.3,.26,.9,"*ffffff",.1);cush(0,.72,-.36,2.3,.74,.24,"*ffffff",.1)
for x in [-.7,0,.7]:cush(x,.47,.06,.68,.18,.74,"*ffffff",.07);cush(x,.78,-.2,.66,.46,.18,"*ffffff",.08)
for s in [-1,1]:cush(s*1.2,.42,0,.24,.56,.94,"*ffffff",.1)
legs(2.3,.8,.14,.035,OAKD,.1);cush(-.92,.7,.02,.4,.36,.14,YEL,.06);cush(.9,.7,.0,.4,.36,.14,CRM,.06);cush(.55,.7,.04,.34,.3,.13,RED,.05)
loft([[(x,y,z) for x in [.2,.62]]+[(x,y+.02,z+.01) for x in [.62,.2]] for y,z in [(1.12,-.5),(1.12,-.24),(.6,-.06),(.58,.45),(.3,.47)]],PUR);finish("Sofa")
start() # coffee table somebody actually uses
box(0,.4,0,1.3,.07,.66,OAK,cut=.06);legs(1.2,.56,.38,.035,OAKD);box(0,.16,0,1.1,.03,.5,OAKD);books(-.4,.0,.18,0,.05,.3)
box(.3,.46,.02,.44,.05,.44,"c49a62",yaw=.2);box(.3,.49,.02,.42,.012,.42,"e3c08a",yaw=.2);disk(.3,.5,.02,.18,.012,YEL,14);[disk(.3+.1*cos(k*1.3),.51,.02+.1*sin(k*1.3),.028,.01,RED,8) for k in range(5)]
box(-.3,.45,.12,.18,.04,.1,I,cut=.03,yaw=.4);box(-.08,.45,.16,.18,.04,.1,WHT,cut=.03,yaw=-.3)
can(-.45,.435,-.15,GRN);can(-.36,.435,-.2,RED);box(-.1,.45,-.16,.24,.02,.3,TEA,yaw=.3);finish("CoffeeTable")
start() # TV, console and a mess of cables
box(0,.26,0,2.2,.44,.46,OAK,cut=.03);box(0,.02,0,2.0,.05,.4,I)
for x in [-.72,0,.72]:box(x,.26,.235,.66,.36,.012,OAKD)
box(0,.26,.24,.62,.3,.02,K);box(0,.2,.22,.4,.09,.12,WHT,cut=.02);box(.12,.2,.285,.05,.015,.01,"+63ff9b")
bar((-.5,.5,0),(.5,.5,0),.03,I);box(0,1.08,0,1.9,1.08,.07,I,cut=.02);box(0,1.08,.04,1.8,.98,.01,"0b1020")
box(-.92,.62,.06,.16,.3,.16,I,cut=.03);disk(-.92,.62,.145,.05,.01,GRY,10) if False else box(-.92,.66,.145,.09,.09,.012,GRY);leafs(.95,.52,.02,8,.26,GRN,.7,.05);lathe(.95,.48,.02,[(0,.05),(.1,.07)],ORG,10);finish("TVStand")
start()
disk(0,.02,0,.18,.04,I,16);bar((0,.03,0),(0,1.55,0),.016,I);bar((0,1.55,0),(.24,1.74,0),.014,I);lathe(.28,1.48,0,[(0,.2),(.22,.12),(.24,.03)],CRM,16);disk(.28,1.475,0,.18,.012,"+fff0c4",16);finish("FloorLamp")
start()
lathe(0,0,0,[(0,.16),(.04,.17),(.34,.22),(.38,.22)],"*ffffff",16);disk(0,.36,0,.19,.03,WAL,14);bar((0,.36,0),(.03,.75,.02),.025,OAKD);leafs(0,.42,0,9,.85,GRN,.42,.17);leafs(0,.72,0,7,.6,GRN,.3,.14);finish("PlantBig")
start()
lathe(0,0,0,[(0,.07),(.13,.1)],"*ffffff",12);leafs(0,.12,0,11,.26,GRN,.6,.05);finish("PlantSmall")
start() # kitchen run: drawers, sink, stove, backsplash things, uppers and hood
box(0,.46,0,3.8,.84,.62,"*ffffff");box(0,.05,-.03,3.8,.1,.56,I);box(0,.9,.01,3.86,.06,.68,"4a4350",cut=.03)
for k in range(6):
    x=-1.58+k*.632
    if k!=4:
        box(x,.38,.315,.58,.56,.02,WHT);box(x,.76,.315,.58,.16,.02,WHT);box(x+.18,.6,.335,.12,.02,.02,YEL);box(x,.76,.335,.16,.02,.02,YEL)
box(.95,.47,.32,.6,.7,.03,I,cut=.02);box(.95,.42,.34,.44,.3,.01,"+ffb85a");bar((.72,.68,.37),(1.18,.68,.37),.016,STL,6);[disk(.75+j*.13,.79,.345,.03,.03,RED,8) for j in range(4)]
for dx,dz in [(-.14,-.13),(.14,-.13),(-.14,.14),(.14,.14)]:disk(.95+dx,.94,dz,.1,.025,K,14)
lathe(.81,.95,-.13,[(0,.1),(.13,.12),(.14,.1)],RED,14);bar((.93,1.05,-.13),(1.1,1.08,-.13),.014,K,6);lathe(1.09,.95,.14,[(0,.08),(.1,.09),(.17,.03)],TEA,12)
box(-.7,.925,.02,.72,.03,.46,STL);box(-.7,.935,.02,.6,.02,.36,GRY);bar((-.7,.93,-.2),(-.7,1.25,-.2),.02,STL);bar((-.7,1.25,-.2),(-.7,1.2,.0),.02,STL)
box(-1.5,1.1,-.05,.34,.3,.24,I,cut=.03);box(-1.52,1.1,.075,.2,.2,.01,"3a4260");box(.1,1.05,-.1,.26,.2,.18,RED,cut=.04);[box(.1,1.16,-.13+j*.06,.16,.03,.03,CRM) for j in range(2)]
lathe(.42,.93,.0,[(0,.09),(.06,.15)],WHT,14);[oval(.42+.06*cos(k*2),1.02,.06*sin(k*2),.05,.045,.05,[RED,YEL,GRN][k],7) for k in range(3)]
for k in range(3):can(-.18+k*.0,.93,-.18+k*.1,[BLU,YEL,RED][k])
for x in [-1.42,-.62,.12]:box(x,1.95,-.13,.76,.74,.36,"*ffffff",cut=.02);box(x,1.95,.055,.7,.68,.015,WHT);box(x+.28,1.7,.07,.02,.14,.02,YEL)
box(1.66,1.95,-.13,.5,.74,.36,"*ffffff",cut=.02);box(1.66,1.95,.055,.44,.68,.015,WHT)
loft([[(.95+a*w,y,-.1+b*d) for a,b in [(-1,-1),(1,-1),(1,1),(-1,1)]] for y,w,d in [(1.62,.36,.26),(1.72,.36,.26),(1.95,.16,.14),(2.32,.16,.14)]],STL);finish("Kitchen")
start() # fridge with the whole friendship on its door
box(0,.95,0,.8,1.86,.72,"*ffffff",cut=.05);box(0,.02,0,.74,.05,.66,I);box(0,1.32,.365,.78,.015,.01,GRY);[box(-.31,y,.385,.03,h,.03,STL) for y,h in [(1.55,.3),(1.05,.4)]]
for x,y,c in [(.1,1.62,YEL),(.26,1.55,PNK),(.02,1.45,"9ad4e8"),(.2,1.1,CRM),(-.02,.95,GRN),(.24,.85,ORG)]:box(x,y,.366,.14,.14,.01,c,tilt=rnd(-.15,.15));disk(x,y+.06,.375,.012,.01,RED,6) if False else box(x,y+.06,.374,.024,.024,.01,RED)
bag(-.18,1.89,.02,.26,.3,RED);carton(.16,1.89,-.02,.18,.28,.09,YEL);finish("Fridge")
start() # bed with a thrown-back blanket
box(0,.2,0,1.7,.22,2.2,OAK,cut=.03);box(0,.6,-1.1,1.8,.95,.1,OAKD,cut=.02);cush(0,.42,.02,1.6,.26,2.1,WHT,.08)
loft([[(x,y,z) for x,y in [(-.86,.24),(-.86,.57),(-.78,.62),(-.3,.63),(.2,.61),(.78,.62),(.86,.57),(.86,.24)]] for z in [-.35,-.2,.5,1.12]],"*ffffff")
cush(0,.62,-.42,1.68,.1,.34,CRM,.04);cush(-.38,.63,-.8,.62,.18,.4,WHT,.08);cush(.38,.63,-.8,.62,.18,.4,WHT,.08);cush(.1,.7,-.62,.36,.3,.14,YEL,.05);legs(1.6,2.1,.12,.04,OAKD);finish("Bed")
start() # desk with laptop, lamp, homework
box(0,.72,0,1.6,.05,.7,OAK,cut=.03);box(.52,.4,-.02,.46,.6,.6,OAKD);[box(.52,.24+k*.19,.285,.4,.16,.02,OAK) for k in range(3)];[box(-.74,.36,z,.05,.7,.05,I) for z in [-.28,.28]]
box(-.1,.76,.05,.42,.02,.28,STL,cut=.02);screen(-.1,.92,-.12,.42,.28,"9ad9ff",0,I,.02);bar((.6,.75,-.18),(.6,1.05,-.22),.014,I);bar((.6,1.05,-.22),(.42,1.2,-.05),.014,I);lathe(.4,1.1,-.02,[(0,.1),(.1,.05)],RED,12);disk(.4,1.095,-.02,.08,.01,"+fff0c4",12)
box(-.55,.76,.1,.22,.015,.3,WHT,yaw=.3);box(-.52,.775,.06,.22,.015,.3,YEL,yaw=.1);lathe(.25,.745,.1,[(0,.035),(.09,.045)],TEA,10);[bar((.8-.06+k*.03,.75,.2),(.78-.06+k*.04,.95,.18),.008,FUN[k],5) for k in range(3)];books(-.75,-.35,.745,-.22,.24,.17);finish("Desk")
start() # desk chair
for j in range(5):bar((0,.12,0),(.28*cos(tau*j/5),.05,.28*sin(tau*j/5)),.022,I,6)
bar((0,.1,0),(0,.44,0),.03,STL);cush(0,.48,0,.5,.1,.48,"*ffffff",.04);bar((0,.46,-.22),(0,.78,-.28),.025,I);cush(0,.88,-.27,.46,.5,.09,"*ffffff",.04);finish("DeskChair")
start() # open wardrobe, clothes on hangers, sneakers below
box(0,1.05,-.28,1.7,2.1,.04,OAKD);[box(s*.84,1.05,0,.05,2.1,.6,OAK) for s in [-1,0,1]];box(0,2.1,0,1.74,.06,.62,OAK);box(0,.14,0,1.7,.05,.6,OAK);box(0,.04,0,1.7,.08,.56,I)
bar((-.82,1.85,0),(0,1.85,0),.016,STL,6)
for k in range(8):
    x=-.74+k*.095;c=[BLU,RED,"2d3a66",YEL,GRN,WHT,PUR,"7a4034"][k];h=rnd(.62,.8)
    loft([[(x-.03,y,-w),(x+.03,y,-w),(x+.03,y,w),(x-.03,y,w)] for y,w in [(1.72-h,.2),(1.6,.2),(1.7,.17),(1.78,.05)]],c)
for r in range(4):
    box(.42,.5+r*.4,0,.8,.03,.56,OAK)
    if r:
        for k in range(3):box(.18+k*.25,.56+(r-1)*.4+.0,.03,.22,.08,.36,FUN[(k+r)%8],cut=.03);box(.18+k*.25,.64+(r-1)*.4,.03,.21,.07,.34,FUN[(k*3+r)%8],cut=.03)
for k in range(5):
    x=-.72+k*.3;c=[WHT,RED,I,YEL,BLU][k];[(box(x+s*.055,.2,.02,.09,.07,.26,c,cut=.03),box(x+s*.055,.175,.02,.095,.025,.27,WHT,cut=.03)) for s in [-1,1]]
box(.42,.34,0,.6,.28,.4,"c49a62",cut=.02);finish("Wardrobe")
start()
box(0,.98,-.14,1.2,1.96,.03,OAKD);[box(s*.6,.98,0,.04,1.96,.32,OAK) for s in [-1,1]]
for k in range(6):
    y=.06+k*.37;box(0,y,0,1.2,.035,.32,OAK)
    if k<5:books(-.56,rnd(.05,.56),y+.02,.02,.29,.2)
lathe(.4,.82,.02,[(0,.05),(.1,.07)],WHT,10);leafs(.4,.92,.02,8,.2,GRN,.8,.045);finish("Bookcase")
start() # guitar on a stand, amp behind it
for s in [-1,1]:bar((s*.22,0,.12),(s*.03,.42,0),.012,I,6)
loft([[(x*k*.92,y+.36,.05+t) for x,y in [(.0,-.26),(.17,-.23),(.23,-.08),(.17,.04),(.13,.1),(.17,.2),(.1,.28),(-.1,.28),(-.17,.2),(-.13,.1),(-.17,.04),(-.23,-.08),(-.17,-.23)]] for t,k in [(-.045,.94),(-.035,1),(.035,1),(.045,.94)]],"*ffffff")
box(0,.86,.07,.055,.66,.03,WAL);box(0,1.24,.06,.08,.16,.03,I);disk;box(0,.4,.1,.1,.02,.02,I);box(0,.3,.1,.14,.03,.02,I);[bar((-.018+k*.012,.32,.112),(-.018+k*.012,1.2,.09),.002,WHT,4) for k in range(4)]
box(.62,.28,-.1,.5,.54,.3,I,cut=.03);box(.62,.24,.06,.42,.38,.012,"8a5a3c");box(.62,.5,.06,.42,.05,.012,STL);[box(.48+k*.07,.5,.07,.02,.02,.02,RED) for k in range(5)];finish("Guitar")
start() # Jordan's setup: keys, two monitors, records
box(0,.74,0,1.9,.05,.7,I,cut=.03);[bar((s*.8,0,-.25),(s*.7,.72,.2),.03,STL,8) for s in [-1,1]];[bar((s*.8,0,.25),(s*.7,.72,-.2),.03,STL,8) for s in [-1,1]]
box(-.1,.8,.12,1.3,.07,.34,GRY,cut=.02);[box(-.68+k*.068,.842,.17,.058,.015,.2,WHT) for k in range(18)];[box(-.65+k*.068,.855,.11,.03,.02,.11,K) for k in range(17) if k%7 not in [2,6]]
[(box(s*.82,1.0,-.18,.24,.42,.24,I,cut=.03),lathe(s*.82,.9,-.06,[(0,.02),(.001,.02)],GRY,6),box(s*.82,.95,-.055,.16,.16,.01,GRY),box(s*.82,1.12,-.055,.07,.07,.01,YEL)) for s in [-1,1]];screen(0,1.1,-.24,.86,.46,"b79bff",0,I,.04);bar((0,.76,-.24),(0,.9,-.24),.03,I);[box(-.3+k*.1,1.04+.0,-.21,.05,.05+.14*abs(sin(k*1.7)),.012,"+63f0c0") for k in range(7)]
finish("Studio")
start() # crate of vinyl with a turntable on top
box(0,.22,0,.72,.4,.42,OAK);box(0,.23,0,.66,.36,.44,OAKD);[box(-.29+k*.036,.44,0,.02,.1,.36,FUN[k%9],tilt=.08) for k in range(17)];finish("Records")
start()
box(0,.06,0,.5,.1,.4,I,cut=.03);disk(-.06,.12,0,.17,.015,K,22);disk(-.06,.13,0,.06,.012,RED,14);bar((.18,.14,-.12),(.02,.14,.07),.01,STL,5);finish("Turntable")
start()
loft([[(x*w,y,z*w) for x,z in [(-.25,-.18),(.25,-.18),(.25,.18),(-.25,.18)]] for y,w in [(0,.86),(.02,.9),(.4,1.05),(.42,1)]],WHT);[box(rnd(-.12,.12),.43+k*.03,rnd(-.08,.08),.3,.07,.22,FUN[k*2],cut=.04,yaw=rnd(0,3)) for k in range(4)];finish("Laundry")
start()
[(box(-.45+k*.26+s*.06,.05,rnd(-.03,.03),.095,.08,.27,[WHT,RED,I,BLU][k],cut=.035),box(-.45+k*.26+s*.06,.02,0,.1,.03,.28,WHT,cut=.035)) for k in range(4) for s in [-1,1]];finish("Shoes")
start() # kitchen island with breakfast stools tucked under
box(0,.48,-.1,1.9,.88,.62,"*ffffff",cut=.03);box(0,.05,-.1,1.84,.1,.54,I);box(0,.95,.05,2.1,.07,1.0,OAK,cut=.04)
for k in range(4):box(-.7+k*.467,.5,.215,.42,.62,.02,WHT)
for x in [-.6,.6]:disk(x,.66,.36,.17,.06,YEL,14);bar((x,.02,.36),(x,.63,.36),.025,I);disk(x,.02,.36,.17,.03,I,14)
lathe(-.5,.985,-.05,[(0,.1),(.07,.17),(.08,.17)],TEA,14);[oval(-.5+.08*cos(k*2),1.07,-.05+.08*sin(k*2),.055,.05,.055,[RED,YEL,GRN][k],7) for k in range(3)]
box(.35,.995,-.1,.42,.02,.28,"d9a468",cut=.03,yaw=.2);oval(.33,1.04,-.1,.14,.05,.07,"c98a4a",9);bar((.52,1.01,.0),(.62,1.01,-.16),.012,STL,5);lathe(.78,.985,.1,[(0,.035),(.09,.045)],WHT,10);finish("Island")
start() # punching bag on a stand, wrapped in tape
box(0,.05,-.45,1.0,.1,.7,I,cut=.06);bar((0,.08,-.6),(0,2.25,-.6),.045,I);bar((0,2.22,-.62),(0,2.22,.05),.04,I);bar((0,2.2,0),(0,1.95,0),.014,STL,6)
lathe(0,.72,0,[(0,.12),(.04,.2),(1.12,.2),(1.18,.14),(1.22,.03)],"*ffffff",16);lathe(0,1.1,0,[(0,.203),(.1,.203)],WHT,16);lathe(0,1.4,0,[(0,.203),(.05,.203)],WHT,16);finish("PunchBag")
start() # bicycle leaning on its stand
def ring(z,r,t,c,n=20):
    pts=[(0,.36+r*sin(tau*j/n),z+r*cos(tau*j/n)) for j in range(n+1)];[bar(a,b,t,c,5) for a,b in zip(pts,pts[1:])]
for z in [-.56,.56]:
    ring(z,.34,.022,K);ring(z,.315,.008,STL);bar((-.03,.36,z),(.03,.36,z),.035,STL,8)
    for j in range(8):bar((0,.36,z),(0,.36+.31*sin(tau*j/8),z+.31*cos(tau*j/8)),.004,STL,4)
for a,b in [((.36,-.56),(.38,-.04)),((.38,-.04),(.86,.36)),((.38,-.04),(.84,-.2)),((.84,-.2),(.86,.36)),((.36,-.56),(.8,-.19)),((.36,.56),(1.0,.37))]:bar((0,a[0],a[1]),(0,b[0],b[1]),.024,"*ffffff",7)
box(0,.92,-.22,.13,.05,.28,K,cut=.04);bar((-.26,1.04,.35),(.26,1.04,.35),.018,K,6);[bar((s*.26,1.04,.35),(s*.26,1.02,.22),.02,K,6) for s in [-1,1]];disk(0,.38,-.04,.09,.02,STL,12) if False else bar((-.02,.38,-.04),(.02,.38,-.04),.09,STL,12);finish("Bike")
start() # beanbag
lathe(0,0,0,[(0,.36),(.08,.46),(.3,.47),(.48,.34),(.6,.16),(.64,.05)],"*ffffff",14);finish("Beanbag")
start() # trophy shelf; the trophies are separate so they can be earned
for y in [.9,1.5,2.05]:box(0,y,0,3.0,.05,.34,OAK);[box(s*1.3,y-.08,.0,.04,.12,.26,I) for s in [-1,1]];box(0,y-.03,.16,2.9,.015,.015,"+ffe6b0")
finish("TrophyShelf")
start();disk(0,.02,0,.1,.04,I,12);bar((0,.04,0),(0,.12,0),.02,YEL);lathe(0,.12,0,[(0,.03),(.06,.09),(.17,.12),(.19,.11)],YEL,14);[bar((s*.1,.16,0),(s*.17,.25,0),.012,YEL,6) for s in [-1,1]];[bar((s*.17,.25,0),(s*.11,.29,0),.012,YEL,6) for s in [-1,1]];finish("Cup")
start() # Heavyweight's title belt on a stand
box(0,.03,0,.5,.05,.14,I);bar((0,.05,0),(0,.16,0),.02,I);box(0,.24,0,.62,.13,.05,RED,cut=.02);lathe(0,.0,0,[(0,.001),(.001,.001)],YEL,6);box(0,.24,.035,.2,.2,.03,YEL,cut=.012);box(0,.24,.055,.1,.1,.02,TEA);[box(s*.2,.24,.03,.1,.12,.02,YEL) for s in [-1,1]];finish("Belt")
start();disk(0,.02,0,.16,.04,I,14);disk(0,.05,0,.17,.02,K,18);lathe(0,.06,0,[(0,.11),(.2,.115),(.215,.1)],K,18);lathe(0,.075,0,[(0,.114),(.035,.115)],RED,18);finish("TopHat")
start();disk(0,.02,0,.13,.04,I,12);lathe(0,.04,0,[(0,.07),(.12,.08),(.14,.1),(.2,.1)],WHT,12);box(0,.29,.0,.19,.14,.13,YEL,cut=.03);[box(-.07+k*.047,.37,.02,.04,.05,.09,YEL,cut=.012) for k in range(4)];box(.1,.28,.05,.05,.07,.07,YEL,cut=.012);bar((-.05,.2,.075),(.06,.33,.08),.012,"+fff27a",5);finish("Gauntlet")
start();disk(0,.02,0,.13,.04,I,12);loft([[(x*k,y+.22,z) for x,y in [(.0,-.16),(.12,-.1),(.16,.04),(.1,.16),(-.02,.2),(.05,.08),(.04,-.04),(-.04,-.1)]] for z,k in [(-.02,1),(.02,1)]],PUR);finish("Moon")
start();disk(0,.02,0,.13,.04,I,12);box(0,.2,0,.24,.3,.2,"b98a5a");[box(s*.055,.22,.105,.05,.05,.012,WHT) for s in [-1,1]];bar((-.05,.11,.105),(.05,.13,.105),.008,I,5);finish("PaperBag")
start();disk(0,.03,0,.09,.05,I,12);bar((0,.05,0),(0,.52,0),.012,OAKD);loft([[(.01,.5,z),(.17,.47,z+.03),(.32,.5,z),(.32,.3,z),(.17,.27,z+.03),(.01,.3,z)] for z in [-.006,.006]],"*ffffff");finish("Flag")
start();lathe(0,.0,0,[(0,.09),(.05,.13),(.14,.13),(.2,.1)],PNK,12);lathe(0,.19,0,[(0,.07),(.05,.1),(.13,.09),(.17,.04)],PNK,12);[lathe(s*.07,.33,0,[(0,.03),(.05,.035),(.07,.01)],PNK,8) for s in [-1,1]];[box(s*.035,.28,.093,.02,.03,.012,I) for s in [-1,1]];box(0,.25,.1,.03,.02,.012,YEL);finish("Plush")

# ---------- arcade ----------
def cabinet(name,extra):
    start()
    for s in [-1,1]:
        prof=[(-.38,0),(.32,0),(.32,.78),(.46,.9),(.44,1.0),(.14,1.12),(.02,1.62),(.3,1.72),(.3,1.95),(-.38,1.95)]
        loft([[(s*.35+t*.02,y,z) for z,y in prof] for t in [-1,1]],"*ffffff")
    box(0,.42,-.02,.66,.8,.64,I);box(0,.9,.32,.66,.12,.28,I,cut=.02);box(0,1.0,-.2,.66,1.9,.3,K);box(0,1.83,.24,.66,.2,.06,I);box(0,1.83,.275,.62,.17,.012,"*ffffff" if False else "+ffd76a")
    loft([[(x,y,z+t) for x,y,z in [(-.3,1.14,.13),(.3,1.14,.13),(.3,1.6,.02),(-.3,1.6,.02)]] for t in [0,.015]],"0a0f22")
    box(0,.55,.305,.3,.34,.02,GRY);[box(s*.07,.6,.32,.04,.06,.012,"+ff5a4a") for s in [-1,1]];extra();finish(name)
def stick():
    bar((-.17,.96,.34),(-.17,1.07,.34),.012,STL,6);oval(-.17,1.09,.34,.035,.035,.035,RED,8);[disk(.04+k%3*.09,.975,.3+k//3*.09,.03,.03,["+ff5a5a","+ffd23c","+5ad0ff"][k%3],10) for k in range(6)]
def wheelc():
    for j in range(14):
        a,b=tau*j/14,tau*(j+1)/14;bar((.14*cos(a),1.08+.13*sin(a),.42-.05*sin(a)),(.14*cos(b),1.08+.13*sin(b),.42-.05*sin(b)),.02,K,6)
    bar((0,1.08,.42),(0,1.02,.28),.03,GRY);bar((-.13,1.08,.42),(.13,1.08,.42),.014,GRY,5)
cabinet("Cabinet",stick);cabinet("Racer",wheelc)
start() # claw machine full of plush
box(0,.4,0,1.0,.8,1.0,"*ffffff",cut=.05);box(0,.06,0,.94,.1,.94,I);box(0,2.0,0,1.0,.24,1.0,"*ffffff",cut=.05);box(0,2.0,.505,.8,.14,.015,"+ffe27a");[box(a*.48,1.35,b*.48,.05,1.12,.05,STL) for a in [-1,1] for b in [-1,1]]
box(0,1.35,-.47,.94,1.1,.02,"+9fd8ff");box(0,.86,0,.92,.1,.92,PUR)
for k in range(16):
    x,z=-.33+(k%4)*.22,-.33+(k//4)*.2;c=[PNK,YEL,TEA,ORG,WHT,GRN][k%6];y=.94+rnd(0,.1);oval(x,y,z,.11,.1,.1,c,8);oval(x,y+.13,z+.02,.075,.07,.07,c,8);[oval(x+s*.05,y+.2,z+.02,.025,.03,.02,c,6) for s in [-1,1]]
bar((-.4,1.82,0),(.4,1.82,0),.015,STL,6);bar((.1,1.82,0),(.1,1.55,0),.012,STL,6);[bar((.1,1.56,0),(.1+.1*cos(j*2.1),1.42,.1*sin(j*2.1)),.012,YEL,6) for j in range(3)]
box(.0,.74,.53,.5,.1,.14,I,cut=.02);bar((-.1,.78,.55),(-.1,.88,.55),.012,STL,6);oval(-.1,.9,.55,.03,.03,.03,RED,8);disk(.1,.8,.55,.04,.03,"+63ff9b",10);box(-.22,.3,.5,.34,.3,.02,I);finish("Claw")
start() # air hockey
box(0,.72,0,1.2,.16,2.2,"*ffffff",cut=.1);box(0,.805,0,1.04,.02,2.02,WHT,cut=.06);box(0,.82,0,1.04,.006,.03,RED);disk(0,.819,0,.2,.006,"+9fd8ff",18);[box(s*.56,.83,0,.08,.06,2.2,I) for s in [-1,1]];[box(0,.83,s*1.06,1.1,.06,.08,I) for s in [-1,1]];[box(a*.4,.32,b*.8,.16,.64,.2,I,cut=.03) for a in [-1,1] for b in [-1,1]];[(disk(x,.835,z,.07,.03,c,12),disk(x,.87,z,.025,.05,c,8)) for x,z,c in [(.15,.75,RED),(-.2,-.7,BLU)]];disk(.1,.828,.1,.045,.015,ORG,12);finish("AirHockey")
start() # prize counter
box(0,.5,0,3.0,1.0,.7,I,cut=.04);box(0,.6,.355,2.8,.7,.015,"+ffe3f4");box(0,1.02,0,3.06,.05,.76,WHT,cut=.04)
for r in range(2):
    box(0,.3+r*.32,.33,2.8,.02,.12,STL)
    for k in range(13):
        x=-1.28+k*.213;c=FUN[(k+r*2)%9];(oval(x,.38+r*.32,.385,.07,.065,.03,c,8) if k%3==0 else box(x,.38+r*.32,.385,.13,.13,.04,c,cut=.01) if k%3==1 else lathe(x,.31+r*.32,.385,[(0,.04),(.14,.04),(.16,.02)],c,8))
box(-1.1,1.15,0,.3,.2,.28,RED,cut=.04);screen(1.1,1.22,.0,.32,.28,"ffd76a",-.2);finish("PrizeBar")
start()
box(0,.75,0,.5,1.5,.44,"*ffffff",cut=.04);box(0,1.15,.225,.38,.3,.012,"+ffd76a");box(0,.75,.225,.3,.14,.015,I);box(0,.45,.24,.3,.12,.08,STL,cut=.02);[disk(0,1.53+k*.0,0,.0,.0,I,6) for k in []];finish("Tokens")

# ---------- pharmacy ----------
def meds(y,z,s,k):
    x=-.54
    while x<.5:
        c=pick([WHT,TEA,BLU,GRN,PNK,ORG])
        for q in range(3):
            if x<.52:
                if k==1:lathe(x+.04,y,z,[(0,.036),(.12,.036),(.14,.03)],c,8);disk(x+.04,y+.16,z,.034,.035,WHT,8)
                else:box(x+.05,y+.07,z,.085,.14,.07,c);box(x+.05,y+.08,z+.037*s,.05,.035,.012,RED if c==WHT else WHT)
            x+=.1
gondola("GondolaMeds",meds)
start() # raised pharmacy counter with a cross
box(0,.55,0,4.2,1.1,.7,WHT,cut=.04);box(0,.12,0,4.2,.2,.72,TEA);box(0,1.12,.02,4.3,.06,.84,TEA,cut=.04);box(0,.62,.36,.16,.52,.02,"+4fe0a0");box(0,.62,.36,.52,.16,.022,"+4fe0a0")
screen(-1.4,1.42,.05,.4,.3,"9ad9ff",.2);bar((-1.4,1.14,.05),(-1.4,1.3,.05),.025,I);box(1.3,1.26,.05,.34,.22,.26,WHT,cut=.04);[bag(.4+k*.22,1.15,.1,.18,.26,WHT) for k in range(2)];lathe(-.6,1.15,.12,[(0,.05),(.08,.07)],"b9c4d2",10);bar((-.58,1.2,.12),(-.52,1.33,.16),.014,"b9c4d2",6);finish("PharmaBar")
start() # wall of prescriptions
box(0,1.1,-.1,3.6,2.2,.04,"cfe6e6");[box(x,1.1,.03,.04,2.2,.3,WHT) for x in [-1.8,-.6,.6,1.8]]
for r in range(6):
    y=.12+r*.36;box(0,y,.03,3.6,.03,.3,WHT)
    for k in range(27):
        x=-1.72+k*.131
        if min(abs(x+.6),abs(x-.6))<.05:continue
        c=pick([WHT,ORG,TEA,WHT,BLU]);(box(x,y+.12,.07,.1,.2,.14,c) if (k//3+r)%2 else (lathe(x,y+.015,.08,[(0,.04),(.13,.04)],ORG,8),disk(x,y+.165,.08,.042,.03,WHT,8)))
finish("PillWall")
start()
for x in [-.6,0,.6]:cush(x,.46,0,.5,.07,.46,"*ffffff",.03);cush(x,.74,-.24,.5,.4,.06,"*ffffff",.03)
bar((-.85,.4,0),(.85,.4,0),.025,STL);[(bar((s*.7,.4,0),(s*.7,.02,.22),.022,STL,6),bar((s*.7,.4,0),(s*.7,.02,-.22),.022,STL,6)) for s in [-1,1]];finish("WaitChairs")

# ---------- books ----------
start() # tall case with a rolling ladder
box(0,1.3,-.16,1.6,2.6,.03,OAKD);[box(s*.8,1.3,0,.06,2.6,.36,OAK) for s in [-1,1]];box(0,2.64,0,1.72,.1,.42,OAK,cut=.03)
for k in range(7):
    y=.08+k*.36;box(0,y,0,1.6,.04,.35,OAK);books(-.75,.75,y+.02,.03,.29,.22)
finish("TallBooks")
start();[bar((s*.22,0,.55),(s*.2,2.5,.05),.025,WAL,8) for s in [-1,1]];[bar((-.22+k*.002,.3+k*.33,.49-k*.066),(.22-k*.002,.3+k*.33,.49-k*.066),.018,OAK,6) for k in range(7)];finish("Ladder")
start() # display table of stacks and stand-up covers
box(0,.7,0,1.7,.07,.95,OAK,cut=.04);legs(1.6,.85,.68,.045,OAKD);box(0,.2,0,1.5,.04,.75,OAKD)
for k in range(8):
    x,z=-.62+(k%4)*.41,-.22+(k//4)*.42;n=random.randint(2,5);c=pick(FUN)
    for q in range(n):box(x,.755+q*.045,z,.25,.04,.32,c if q%2 else pick(FUN),yaw=rnd(-.08,.08))
    box(x,.76+n*.045,z+.03,.16,.012,.14,CRM)
for k in range(3):box(-.4+k*.4,1.0,-.02,.24,.33,.03,[RED,BLU,YEL][k],cut=.004);box(-.4+k*.4,1.03,.0,.14,.12,.012,WHT)
books(-.7,.7,.22,0,.24,.5);finish("BookTable")
start() # spinner rack of comics
disk(0,.03,0,.3,.05,I,16);bar((0,.05,0),(0,1.75,0),.025,STL)
for r in range(4):
    for j in range(4):
        a=tau*j/4+.4;x,z=.23*sin(a),.23*cos(a);y=.4+r*.36;box(x,y,z,.24,.3,.02,FUN[(j+r*3)%8],yaw=a);box(x+sin(a)*.014,y+.1,z+cos(a)*.014,.2,.06,.01,YEL,yaw=a);box(x+sin(a)*.014,y-.03,z+cos(a)*.014,.13,.13,.01,[WHT,I][(j+r)%2],yaw=a);box(x+sin(a)*.03,y-.14,z+cos(a)*.03,.26,.03,.05,STL,yaw=a)
box(0,1.84,0,.4,.16,.05,RED,cut=.01);finish("ComicSpinner")
start() # sleeping cat
oval(0,.1,0,.24,.11,.17,"*ffffff",12);oval(.2,.13,.08,.1,.085,.09,"*ffffff",10);[loft([[(.2+s*.05+dx*.03,.19,.08+dz*.02) for dx,dz in [(-1,-1),(1,-1),(1,1),(-1,1)]],[(.2+s*.055+dx*.004,.26,.08+dz*.004) for dx,dz in [(-1,-1),(1,-1),(1,1),(-1,1)]]],"*ffffff") for s in [-1,1]]
pts=[(-.2,.07,.05),(-.22,.06,.16),(-.1,.05,.22),(.04,.05,.21)];[bar(p,q,.03,"*ffffff",7) for p,q in zip(pts,pts[1:])];finish("Cat")

# ---------- police ----------
start() # sergeant's raised desk
box(0,.6,0,3.4,1.2,.9,WAL,cut=.05);box(0,1.23,0,3.6,.08,1.06,OAK,cut=.05);[box(x,.62,.46,.86,.8,.03,OAKD,cut=.01) for x in [-1.1,0,1.1]];box(0,.08,0,3.5,.16,1.0,I)
loft([[(x*k,.64+y*k,z) for x,y in [(0,.3),(.09,.12),(.28,.12),(.14,-.02),(.19,-.22),(0,-.1),(-.19,-.22),(-.14,-.02),(-.28,.12),(-.09,.12)]] for z,k in [(.47,1),(.51,.9)]],YEL);screen(-1.1,1.5,-.1,.46,.34,"9ad9ff",.3);box(.9,1.31,.1,.34,.05,.26,CRM,yaw=.2);lathe(.35,1.27,.2,[(0,.04),(.1,.055)],BLU,10);lathe(1.4,1.27,0,[(0,.07),(.04,.07),(.09,.03)],YEL,12);finish("SergeantDesk")
start()
box(0,.44,0,1.9,.06,.44,OAK,cut=.03);[box(s*.75,.21,0,.08,.42,.4,I) for s in [-1,1]];[box(0,.6+k*.13,-.22-k*.02,1.9,.09,.035,OAK) for k in range(3)];finish("Bench")
start() # case board: photos, notes, red string
box(0,1.55,0,2.5,1.4,.06,OAKD);box(0,1.55,.032,2.38,1.28,.012,"c99a62");pins=[]
for k in range(9):
    x,y=-.95+(k%5)*.47,1.95-(k//5)*.62+rnd(-.08,.08);box(x,y,.045,.26,.3,.012,WHT,tilt=rnd(-.1,.1));box(x,y+.03,.053,.2,.18,.01,["3b3f63",PUR,ORG,"2d3a66",GRY][k%5]);oval(x,y+.04,.058,.05,.06,.012,["e2b08a","a8704a","d9a070"][k%3],8);pins.append((x,y+.12,.075))
for a,b in [(0,1),(1,6),(6,2),(2,3),(3,8),(8,4),(5,6),(7,3)]:bar(pins[a],pins[b],.006,RED,4)
[oval(*p,.018,.018,.012,RED,6) for p in pins];[box(rnd(-1,1),rnd(1.1,1.2),.045,.16,.12,.012,YEL,tilt=rnd(-.2,.2)) for k in range(4)];finish("CaseBoard")
start() # holding cell front
box(0,2.45,0,3.0,.14,.14,I);box(0,.06,0,3.0,.1,.14,I);[bar((-1.45+k*.145,.1,0),(-1.45+k*.145,2.4,0),.022,GRY,8) for k in range(21)];[box(0,y,0,3.0,.07,.05,GRY) for y in [.9,1.6]];box(.62,1.15,.05,.2,.3,.1,STL,cut=.02);finish("CellBars")
start()
[(box(-.48+k*.48,.66,0,.46,1.32,.6,GRY,cut=.02),[(box(-.48+k*.48,.24+r*.4,.305,.4,.35,.02,"7a86a0"),box(-.48+k*.48,.32+r*.4,.32,.12,.025,.02,STL),box(-.48+k*.48,.24+r*.4,.317,.12,.05,.01,CRM)) for r in range(3)]) for k in range(3)];box(-.3,1.42,0,.36,.2,.3,"c49a62");lathe(.4,1.33,0,[(0,.06),(.1,.08)],ORG,10);leafs(.4,1.42,0,9,.28,GRN,.8,.05);finish("Files")
start() # detective desk
box(0,.72,0,1.6,.05,.8,GRY,cut=.03);[box(s*.58,.36,0,.4,.7,.7,"7a86a0") for s in [-1,1]];[box(s*.58,.2+r*.22,.355,.34,.18,.015,STL) for s in [-1,1] for r in range(3)];screen(-.3,1.02,-.1,.46,.34,"9ad9ff",.2);bar((-.3,.75,-.12),(-.3,.88,-.12),.03,I);box(.35,.78,.1,.24,.06,.32,CRM,yaw=.2);box(.38,.83,.08,.24,.04,.32,"c49a62",yaw=-.1);lathe(.08,.75,.2,[(0,.035),(.09,.045)],WHT,10);box(.66,.8,-.1,.2,.1,.24,I,cut=.03);disk(-.6,.77,.15,.09,.015,WHT,12);disk(-.6,.79,.15,.06,.03,PNK,12);finish("CopDesk")
start() # vending machine
box(0,.95,0,.95,1.9,.78,"*ffffff",cut=.05);box(-.12,1.12,.395,.6,1.3,.015,"+cfeeff")
for r in range(5):
    box(-.12,.55+r*.25,.41,.6,.02,.03,STL);[box(-.35+k*.115,.64+r*.25,.415,.085,.15,.04,FUN[(k+r*2)%9],cut=.008) for k in range(5)]
box(.34,1.3,.395,.14,.3,.015,I);box(.34,1.36,.405,.1,.06,.01,"+63ff9b");[box(.31+k%2*.055,1.26-k//2*.05,.405,.035,.03,.01,WHT) for k in range(6)];box(-.12,.3,.4,.5,.16,.02,I);finish("Vending")
start();disk(0,.04,0,.2,.08,YEL,14);bar((0,.05,0),(0,2.3,0),.022,YEL,8);oval(0,2.34,0,.05,.05,.05,YEL,8);loft([[(0,2.2,z),(.12,2.16,z+.09),(.3,1.9,z+.02),(.34,1.2,z+.05),(.18,1.05,z+.1),(.02,1.15,z)] for z in [-.012,.012]],"*ffffff");finish("FlagStand")

# ---------- fittings ----------
start() # shop door with a push bar; opens to the street
box(0,2.52,0,1.9,.14,.22,"*ffffff");[box(s*.9,1.24,0,.12,2.5,.22,"*ffffff") for s in [-1,1]];box(0,.02,.1,1.7,.03,.5,GRY)
for s in [-1,1]:
    [box(s*.42,y,0,.8,.1,.06,"*ffffff") for y in [.12,2.38]];[box(s*(.42+q*.37),1.25,0,.07,2.3,.06,"*ffffff") for q in [-1,1]];bar((s*.12,1.05,-.07),(s*.72,1.05,-.07),.02,YEL,8);bar((s*.12,1.05,.07),(s*.72,1.05,.07),.02,YEL,8)
finish("Door")
start() # window frame, 2.6 x 1.7, sill in the room (+Z)
box(0,.9,0,2.8,.1,.16,"*ffffff");box(0,-.9,.06,2.9,.1,.32,"*ffffff",cut=.03);[box(s*1.36,0,0,.1,1.8,.16,"*ffffff") for s in [-1,1]];box(0,0,0,.05,1.8,.08,"*ffffff");box(0,.25,0,2.7,.04,.07,"*ffffff");finish("Window")
start();bar((0,0,0),(0,-.5,0),.01,I,5);lathe(0,-.78,0,[(0,.24),(.05,.23),(.2,.08),(.28,.05)],"*ffffff",18);disk(0,-.785,0,.2,.012,"+fff0c4",18);finish("Pendant")
start();box(0,-.05,0,1.6,.08,.34,WHT,cut=.03);box(0,-.095,0,1.5,.015,.26,"+fbfdff");finish("Tube")
start();box(0,0,0,.72,.3,.28,WHT,cut=.03);[box(0,-.1+k*.045,.145,.62,.015,.012,GRY) for k in range(3)];finish("AirCon")
start();disk(0,.3,0,.15,.6,GRY,14,.18);disk(0,.62,0,.19,.05,I,14);finish("Bin")

bpy.ops.export_scene.gltf(filepath=str(root/'game/assets/city/Indoor.glb'),export_format='GLB',export_yup=True,export_animations=False,**({'export_vertex_color':'ACTIVE'} if bpy.app.version>=(4,2,0) else {'export_colors':True}))
