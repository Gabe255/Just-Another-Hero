"""Moving parts of the big city calls: getaway van, news helicopter, flames, barrel, snowman, parade balloon.
Run blender -b -t 3 -P blender/environment/rescue_kit.py. Shares the drawing helpers of build_kit.py.
"""
from pathlib import Path
src=(Path(__file__).resolve().parent/'build_kit.py').read_text()
exec(src[:src.index('# Compact cab and long-roof')])
import sys
N="1c2036"

def shell(rows,c):
    rings=[]
    for y,w,back,front,k in rows:
        rings.append([(x,y,z) for x,z in [(-w,back+k),(-w+k,back),(w-k,back),(w,back+k),(w,front-k),(w-k,front),(-w+k,front),(-w,front-k)]])
    loft(rings,c)
def wheel(s,z,r=.4,x=1.02):
    for w,q,c in [(x,r,K),(x+.045,r*.68,M),(x+.06,r*.5,S),(x+.07,r*.2,C)]:
        bar((s*(w-.2),r,z),(s*w,r,z),q,c,14)
    for j in range(5):
        t=tau*j/5
        box(s*(x+.072),r+.3*r*cos(t),z+.3*r*sin(t),.022,.08,.07,M)

# Glass or trim laid flat on a sloped panel: four corners, pushed a little proud of the body.
def pane(q,c="~1d385c",t=.022):
    q=[Vector(p) for p in q]
    n=(q[1]-q[0]).cross(q[3]-q[0]).normalized()
    loft([[p-n*t for p in q],[p+n*t for p in q]],c)
def arch(s,x,r,z,w=.12,h=None):bar((s*(x-w),h or r*.9,z),(s*(x+.012),h or r*.9,z),r*1.28,I,16)
# Raised light bar: red on one side, blue on the other, always a little lit.
def beacons(y,z,w=1.3):
    box(0,y,z,w,.06,.34,I)
    for s,c in [(-1,"+d2202c"),(1,"+2a5fe0")]:
        box(s*w*.29,y+.1,z,w*.38,.15,.27,c,cut=.04)
        for k in [-1,0,1]:box(s*w*.29+k*w*.12,y+.1,z,.03,.17,.29,I)
    box(0,y+.1,z,w*.14,.13,.25,C)
def cab(front_x,side_x,rows,sill=1.34,top=2.04):
    (y0,w0,z0),(y1,w1,z1)=rows
    at=lambda y:((y-y0)/(y1-y0));z=lambda y:z0+(z1-z0)*at(y);x=lambda y:w0+(w1-w0)*at(y)
    pane([(-front_x,sill,z(sill)),(front_x,sill,z(sill)),(front_x*.94,top,z(top)),(-front_x*.94,top,z(top))])
    for s in [-1,1]:
        q=[(s*x(sill),sill,side_x),(s*x(sill),sill,z(sill)-.3),(s*x(top),top,z(top)-.2),(s*x(top),top,side_x)]
        pane(q)

# Getaway van: flat strong roof to land on, sloped nose, sliding door, dented rear doors, stolen-goods grin on the side.
start()
shell([(.2,.86,-2.45,2.5,.2),(.36,1.02,-2.56,2.62,.18),(.58,1.04,-2.56,2.62,.15)],I)
shell([(.44,1.03,-2.52,2.58,.17),(.82,1.06,-2.55,2.6,.2),(1.12,1.05,-2.55,2.42,.2),(1.28,1.04,-2.55,2.05,.18)],"3b3f63")
shell([(1.24,1.04,-2.55,1.98,.18),(2.12,.97,-2.5,1.18,.16),(2.26,.93,-2.44,1.02,.16),(2.31,.84,-2.32,.9,.12)],"4a4f7a")
cab(.8,.28,[(1.24,1.04,1.98),(2.12,.97,1.18)])
for s in [-1,1]:
    box(s*1.058,.98,-.1,.03,.2,4.6,"ff7a35")
    box(s*1.066,.98,-.1,.02,.05,4.6,C)
    box(s*1.035,1.6,-1.5,.03,.05,1.5,N)
    box(s*1.05,1.18,.18,.05,.06,.26,M)
    for z in [.62,-.95]:box(s*1.052,1.5,z,.02,1.1,.035,N)
    bar((s*1.0,1.42,1.5),(s*1.26,1.5,1.56),.035,I)
    box(s*1.28,1.52,1.56,.12,.28,.2,"3b3f63",cut=.04)
    for z in [-1.62,1.62]:
        arch(s,1.06,.42,z);wheel(s,z,.42,1.04)
    box(s*.76,.86,2.58,.34,.22,.1,I,cut=.03);box(s*.76,.86,2.63,.28,.15,.03,"+fff2bd")
    box(s*.9,1.3,-2.57,.16,.44,.05,I);box(s*.9,1.4,-2.6,.11,.16,.03,"+ff3149");box(s*.9,1.2,-2.6,.11,.12,.03,"+ffb238")
    box(s*.42,1.32,-2.57,.78,1.5,.05,"4a4f7a",cut=.02)
    box(s*.42,1.78,-2.6,.52,.4,.03,"~1d385c")
    box(s*.1,1.16,-2.61,.07,.26,.05,M)
for h in [.72,.82,.92]:box(0,h,2.62,.9,.03,.03,M)
box(0,.42,2.66,1.9,.2,.14,S,cut=.04);box(0,.42,-2.62,1.9,.2,.14,S,cut=.04)
for z in [-2.0,-1.2,-.4,.4]:box(0,2.33,z,1.5,.05,.08,"3b3f63")
for s in [-1,1]:bar((s*.72,2.38,-2.1),(s*.72,2.38,.7),.035,M)
bar((.55,2.3,.6),(.7,2.95,.35),.014,K)
finish("Van")

# CityWatch news helicopter. Fuselage only; the rotors spin as separate parts.
start()
def hull(rows,c,n=20):
    loft([[(w*cos(tau*j/n),y+h*sin(tau*j/n),z) for j in range(n)] for z,y,w,h in rows],c)
hull([(-1.7,1.98,.26,.3),(-1.1,1.72,.72,.68),(-.3,1.55,1.0,.94),(.6,1.5,1.03,.96),(1.3,1.42,.92,.82),(1.9,1.3,.62,.56),(2.25,1.22,.26,.24)],"f6f1e6")
hull([(.3,1.62,.96,.9),(.62,1.62,1.06,.93),(1.15,1.57,.99,.86),(1.62,1.48,.83,.7),(2.0,1.37,.56,.47),(2.2,1.31,.3,.26)],"~1d385c",24)
bar((0,2.5,.66),(0,1.62,2.1),.035,"f6f1e6",6)
hull([(-6.0,2.42,.1,.11),(-3.6,2.2,.17,.19),(-1.5,2.0,.3,.33)],"f6f1e6",10)
hull([(-4.6,2.31,.155,.17),(-4.1,2.26,.17,.185)],"e94451",10)
box(0,2.86,-5.98,.09,1.15,.62,"e94451",cut=.03);box(0,2.05,-5.9,.07,.6,.4,"e94451",cut=.02)
box(0,2.45,-5.25,1.7,.06,.42,"e94451",cut=.02)
hull([(-1.2,2.5,.2,.18),(-.7,2.5,.44,.3),(.3,2.5,.42,.28),(.75,2.42,.2,.16)],"cfd6e0",10)
bar((0,2.6,-.2),(0,3.02,-.2),.07,I)
for s in [-1,1]:
    box(s*.98,1.35,-.35,.08,.3,1.5,"e94451");box(s*1.0,1.1,-.35,.06,.07,1.5,"ffb744")
    box(s*.985,1.72,-.1,.06,.62,.74,"~1d385c")
    for z in [-.62,.86]:bar((s*.55,.86,z),(s*1.12,.2,z),.05,S,6)
    bar((s*1.12,.17,-1.35),(s*1.12,.17,1.6),.07,I)
    bar((s*1.12,.17,1.6),(s*1.12,.42,1.95),.07,I)
box(0,.66,1.3,.34,.3,.34,K,cut=.06);bar((0,.62,1.42),(0,.58,1.62),.09,S,10)
box(0,.42,-1.0,.16,.14,.16,"+ff3149")
finish("Copter")
start()
for j in range(4):
    t=tau*j/4
    box(2.3*sin(t),0,2.3*cos(t),.3,.045,4.1,"3a4260",yaw=t)
    box(4.15*sin(t),.002,4.15*cos(t),.31,.05,.34,"ffb744",yaw=t)
disk(0,0,0,.3,.2,I)
finish("Rotor")
start()
for j in range(3):
    t=tau*j/3
    box(0,.42*cos(t),.42*sin(t),.04,.8,.12,"3a4260") if j==0 else bar((0,.08*cos(t),.08*sin(t)),(0,.84*cos(t),.84*sin(t)),.05,"3a4260",6)
bar((-.08,0,0),(.08,0,0),.1,I)
finish("TailRotor")

# Drawn fire: nested tongues, hot in the middle.
start()
for a,(w,h,c,r) in enumerate([(.62,1.55,"+ff5a2a",0),(.44,1.15,"+ffa02e",.12),(.26,.74,"+fff0a0",.24)]):
    for k,(x,lean,s) in enumerate([(-.3,-.1,.72),(.02,.04,1.),(.32,.12,.66)]):
        hh=h*s
        loft([[((x+lean*t*2)*w*1.5+q*w*.52*sin(pi*min(.97,.16+t*.84))*s,hh*t,r+z*.16*(1-t)) for q,z in [(-1,0),(0,-1),(1,0),(0,1)]] for t in [0,.22,.5,.78,1.0]],c)
finish("Flame")

start()
disk(0,.5,0,.36,1.,"d5562f",16)
for y in [.06,.34,.66,.96]:disk(0,y,0,.385,.07,S,16)
disk(0,1.01,0,.3,.03,N,16);box(0,.5,.36,.4,.24,.05,C)
finish("Barrel")

start()
oval(0,.55,0,.62,.6,.62,"f4fbff",12);oval(0,1.32,0,.45,.44,.45,"f4fbff",12);oval(0,1.93,0,.32,.31,.32,"f4fbff",12)
for s in [-1,1]:
    oval(s*.11,1.99,.29,.04,.045,.03,K,6);bar((s*.38,1.4,0),(s*.95,1.72,.05),.03,D,5);bar((s*.8,1.63,.04),(s*.98,1.58,.06),.02,D,5)
bar((0,1.92,.3),(0,1.89,.62),.05,"ff8a2e",7,.008)
for k in range(5):oval(-.14+k*.07,1.81-.02*sin(pi*k/4),.28,.02,.02,.02,K,5)
disk(0,2.2,0,.42,.04,K,14);disk(0,2.4,0,.27,.4,K,14);disk(0,2.26,0,.28,.09,R,14)
disk(0,1.66,0,.34,.11,R,12);box(.22,1.45,.3,.12,.4,.05,R)
finish("Snowman")

# Parade balloon: a round-bellied robot waving at the rooftops. Tethers are drawn in the game.
start()
oval(0,2.3,0,1.9,2.1,1.6,"ff8a3d",18);oval(0,5.2,0,1.5,1.25,1.35,"ffd24a",18)
oval(0,2.4,.55,1.35,1.4,1.2,"fff1cf",16)
box(0,5.25,1.2,1.7,.7,.35,N,cut=.14)
for s in [-1,1]:
    oval(s*.4,5.27,1.34,.19,.21,.12,"+7ff0ff",10)
    bar((s*1.4,3.2,0),(s*2.7,4.5 if s>0 else 2.0,.2),.42,"ff8a3d",12,.36);oval(s*2.85,4.75 if s>0 else 1.8,.2,.58,.58,.5,"ffd24a",12)
    oval(s*.85,.35,.2,.72,.6,.9,"ffd24a",12)
bar((0,6.35,0),(0,7.1,0),.08,S);oval(0,7.25,0,.26,.26,.26,"+ff4152",10)
finish("Balloon")

# Emergency services. Police cruiser, ambulance on the van body, fire engine with a ladder.
def lamps(y,z,front,rear):
    for s in [-1,1]:
        box(s*.72,y,front,.32,.17,.06,"+fff2bd",cut=.02);box(s*.78,y+.05,rear,.2,.26,.05,"+ff3149")
start()
shell([(.16,.8,-2.2,2.2,.2),(.34,.95,-2.3,2.3,.18),(.52,.97,-2.3,2.3,.15)],I)
shell([(.38,.95,-2.27,2.28,.17),(.7,.98,-2.28,2.3,.22),(.92,.93,-2.25,2.12,.18),(1.0,.9,-2.18,1.5,.2)],"f4f6f4")
shell([(.4,.985,-2.28,-.95,.17),(.72,1.0,-2.29,-.95,.22),(.95,.945,-2.26,-.95,.18)],"22407c")
shell([(.4,.985,.95,2.29,.17),(.72,1.0,.95,2.31,.22),(.95,.945,.95,2.1,.18)],"22407c")
shell([(.96,.87,-1.62,1.35,.19),(1.06,.85,-1.55,1.28,.19),(1.5,.7,-1.0,.55,.17)],"~1d385c")
shell([(1.47,.725,-1.05,.6,.18),(1.55,.7,-.95,.5,.16),(1.59,.6,-.85,.42,.15)],"f4f6f4")
lamps(.72,0,2.28,-2.28)
for s in [-1,1]:
    box(s*.985,.72,0,.02,.1,1.8,"ffb744");box(s*.99,.72,0,.02,.3,.3,"ffb744",cut=.05)
    bar((s*.86,1.0,1.0),(s*1.1,1.08,1.0),.035,I);box(s*1.1,1.1,1.0,.18,.13,.16,"f4f6f4",cut=.04)
    for z in [-1.4,1.4]:arch(s,.985,.36,z,.1);wheel(s,z,.36,.965)
    for z in [-.62,.28]:bar((s*.86,1.0,z*.9),(s*.715,1.5,z*.75),.035,I,6)
    box(s*.96,.86,-.42,.03,.035,.16,M)
beacons(1.63,-.2,1.22)
box(0,.36,2.33,1.7,.13,.1,M,cut=.03);box(0,.36,-2.33,1.7,.13,.1,M,cut=.03)
box(0,.68,2.31,.86,.2,.05,K,cut=.02)
for h in [.62,.68,.74]:box(0,h,2.345,.8,.022,.02,M)
box(0,.5,-2.31,.34,.13,.03,C)
finish("Police")

start()
shell([(.2,.86,-2.75,2.5,.2),(.36,1.02,-2.86,2.62,.18),(.58,1.04,-2.86,2.62,.15)],I)
shell([(.44,1.03,.6,2.58,.17),(.82,1.06,.6,2.6,.2),(1.12,1.05,.6,2.42,.2),(1.28,1.04,.6,2.05,.18)],"f6f8f7")
shell([(1.24,1.0,.6,1.98,.18),(2.1,.93,.6,1.2,.16),(2.2,.86,.6,1.05,.14)],"f6f8f7")
cab(.78,.86,[(1.24,1.0,1.98),(2.1,.93,1.2)],1.34,1.98)
shell([(.5,1.12,-2.85,.72,.1),(2.55,1.12,-2.85,.72,.1),(2.68,1.04,-2.76,.62,.1)],"f6f8f7")
shell([(2.16,1.02,.6,1.3,.16),(2.5,1.0,.6,1.02,.16),(2.62,.94,.6,.9,.14)],"f6f8f7")
for s in [-1,1]:
    box(s*1.125,1.12,-1.07,.03,.24,3.5,"f0642f");box(s*1.13,.94,-1.07,.02,.06,3.5,"22407c")
    box(s*1.02,1.0,1.68,.05,.24,1.5,"f0642f")
    # A blue disc with a heartbeat running through it.
    bar((s*1.11,1.86,-1.05),(s*1.145,1.86,-1.05),.44,"22407c",20)
    beat=[(-.4,0),(-.17,0),(-.08,.2),(.05,-.22),(.14,.08),(.2,0),(.4,0)]
    for a,b in zip(beat,beat[1:]):bar((s*1.155,1.86+a[1],-1.05+a[0]),(s*1.155,1.86+b[1],-1.05+b[0]),.032,C,6)
    box(s*1.13,2.42,-1.07,.03,.1,3.3,"22407c")
    bar((s*1.0,1.42,1.5),(s*1.26,1.5,1.56),.035,I);box(s*1.28,1.52,1.56,.12,.28,.2,"f6f8f7",cut=.04)
    for z in [-1.7,1.62]:
        arch(s,1.125 if z<0 else 1.055,.42,z,.1);wheel(s,z,.42,1.09 if z<0 else 1.03)
    box(s*.5,1.5,-2.87,.92,1.7,.04,"e8edec",cut=.02);box(s*.5,1.9,-2.9,.5,.44,.03,"~1d385c")
    box(s*1.0,2.3,-2.87,.14,.2,.05,"+ff3149")
lamps(.86,0,2.62,-2.88)
box(0,.42,2.66,1.9,.2,.14,S,cut=.04);box(0,.42,-2.92,1.9,.2,.16,S,cut=.04)
beacons(2.64,.55,1.7)
for h in [1.0,1.08]:box(0,h,2.5,.9,.03,.24,M)
finish("Ambulance")

start()
RD="d6332f"
shell([(.3,1.1,-4.1,4.0,.15),(.62,1.2,-4.2,4.1,.12)],I)
shell([(.55,1.2,1.7,4.05,.2),(1.5,1.22,1.7,4.1,.2),(2.6,1.16,1.75,3.95,.2),(2.74,1.05,1.85,3.75,.2)],RD)
shell([(1.55,1.13,3.6,4.14,.1),(2.42,1.08,3.5,4.03,.1)],"~1d385c")
shell([(.55,1.22,-4.15,1.6,.1),(2.2,1.22,-4.15,1.6,.1)],RD)
box(0,2.24,-1.3,2.3,.1,5.5,M)
for s in [-1,1]:
    box(s*1.22,2.0,2.55,.05,.75,1.1,"~1d385c");box(s*1.225,1.05,2.5,.04,.1,2.0,C)
    for z in [-3.2,-1.7,-.2]:
        box(s*1.235,1.5,z,.04,1.0,1.25,M,cut=.02)
        for h in [1.2,1.4,1.6,1.8]:box(s*1.26,h,z,.02,.03,1.15,S)
    box(s*1.24,.78,-1.3,.03,.14,5.6,C);box(s*1.25,.78,-1.3,.02,.05,5.6,"ffb744")
    for z in [-2.6,2.7]:
        arch(s,1.235,.52,z,.2);wheel(s,z,.52,1.2)
    bar((s*.42,2.66,-4.3),(s*.42,2.95,2.3),.07,C,6)
    bar((s*1.15,2.1,3.95),(s*1.45,2.2,4.1),.035,I);box(s*1.47,2.2,4.1,.12,.4,.2,RD,cut=.04)
for j in range(13):bar((-.42,2.67+.0225*j,-4.1+.5*j),(.42,2.67+.0225*j,-4.1+.5*j),.045,C,6)
disk(0,2.42,-3.2,.42,.34,I);bar((0,2.5,1.2),(0,3.3,1.9),.09,S)
lamps(.98,0,4.12,-4.17)
box(0,.6,4.2,2.3,.3,.24,M,cut=.05);box(0,1.2,4.13,1.1,.5,.05,M,cut=.03)
for h in [1.08,1.2,1.32]:box(0,h,4.17,.95,.04,.03,I)
beacons(2.77,3.1,1.8)
finish("FireTruck")

# Mast-arm traffic signal. Lamps sit at (-3.9, 5.16 - .38 i, .24) facing +Z and light up in the game.
start()
YL="e8a21c"
disk(0,.1,0,.3,.2,S,10);bar((0,.15,0),(0,5.55,0),.105,I,10,.085)
bar((0,5.35,0),(-4.35,5.5,0),.07,I,8,.05);bar((0,4.7,0),(-1.1,5.4,0),.035,I,6)
for x in [-3.9]:
    box(x,4.78,.02,.62,1.36,.05,K,cut=.0);box(x,4.78,.1,.44,1.24,.22,YL,cut=.03)
    for i in range(3):
        bar((x,5.16-.38*i,.2),(x,5.16-.38*i,.232),.15,K,16)
        for k in range(7):
            a=pi*k/6
            bar((x+.165*cos(a),5.16-.38*i+.165*sin(a),.2),(x+.165*cos(a),5.16-.38*i+.165*sin(a),.44),.018,K,4)
box(0,2.75,.17,.36,.62,.2,YL,cut=.03);box(0,1.15,.13,.15,.26,.08,YL,cut=.02);disk(0,1.12,.19,.035,.03,C,8)
box(-1.9,5.02,.02,1.5,.34,.05,"1f6b46",cut=.0)
bar((0,5.5,0),(.95,6.15,0),.045,I,6);box(1.15,6.17,0,.55,.09,.24,S,cut=.03);box(1.15,6.115,0,.4,.03,.17,"+fff1c5")
finish("Signal")

# Elevated train. Rail top is y 0, +Z leads. Two cab cars face outwards with a coach between them.
def coach(head):
    a,b=-4.86,(4.3 if head else 4.86)
    shell([(.42,1.12,a+.1,b-.05,.1),(.62,1.27,a,b,.12)],I)
    shell([(.6,1.29,a,b,.14),(2.42,1.29,a,b-(.28 if head else 0),.14),(2.86,1.14,a+.03,b-(.5 if head else .03),.14),(3.02,.8,a+.1,b-(.75 if head else .1),.1)],"e4ecf0")
    for s in [-1,1]:
        box(s*1.3,.98,(a+b)/2,.03,.2,b-a-.1,"ed5644");box(s*1.3,.8,(a+b)/2,.03,.07,b-a-.1,"ffb744")
        for z in [-3.75,-1.55,.65,2.85]:
            box(s*1.3,1.84,z,.035,.8,1.25 if z<2 or not head else 1.0,"~1d385c",cut=.0)
        for z in [-2.65,1.75]:
            box(s*1.305,1.52,z,.03,1.72,.86,"b9c7d3");box(s*1.32,1.85,z-.2,.02,.8,.3,"~1d385c");box(s*1.32,1.85,z+.2,.02,.8,.3,"~1d385c")
        for z in [-3.3,2.9]:
            for d in [-.62,.62]:bar((s*.72,.3,z+d),(s*.86,.3,z+d),.3,K,12)
            box(s*.92,.36,z,.08,.24,1.9,S)
    box(0,.95,a-.02,.9,1.6,.05,K);box(0,.5,a-.14,.3,.2,.3,I)
    for z in [-2.8,1.2]:box(0,3.08,z,1.1,.2,1.9,S,cut=.1)
    if head:
        pane([(-1.02,1.42,b-.09),(1.02,1.42,b-.09),(.98,2.36,b-.24),(-.98,2.36,b-.24)],t=.05)
        bar((0,1.4,b-.02),(0,2.38,b-.18),.035,"e4ecf0",6)
        box(0,1.08,b+.01,2.2,.34,.06,"ed5644",cut=.02);box(0,2.6,b-.3,1.3,.24,.12,"+ffd98a",cut=.02)
        for s in [-1,1]:
            bar((s*.86,1.08,b),(s*.86,1.08,b+.07),.13,"+fff4d0",12);box(s*.52,1.08,b+.05,.2,.12,.03,"+ff3149")
        shell([(.3,1.1,b-.7,b+.26,.3),(.72,1.18,b-.7,b+.16,.25)],"ffb744");box(0,.55,b+.24,.4,.26,.3,I,cut=.05)
    else:
        box(0,.95,b+.02,.9,1.6,.05,K);box(0,.5,b+.14,.3,.2,.3,I)
start();coach(True);finish("TrainHead")
start();coach(False);finish("TrainCar")

# Bus shelter, phone kiosk, bike rack, bollard: things a street corner actually has.
start()
box(0,.06,0,4.2,.12,1.5,S)
for x in [-1.95,1.95]:
    for z in [-.62,.62]:bar((x,.1,z),(x,2.5,z),.05,I,6)
box(0,2.58,0,4.5,.12,1.8,I,cut=.08);box(0,2.66,0,4.3,.05,1.6,"e8742f",cut=.08)
box(0,1.35,-.62,3.8,1.9,.03,"~8fc4de")
box(-1.95,1.35,0,.03,1.9,1.1,"~8fc4de")
box(.1,.52,-.32,2.6,.08,.42,"b0703c");[box(x,.3,-.32,.08,.4,.34,I) for x in [-1.0,1.2]]
box(1.95,1.35,0,.12,1.7,1.0,I);box(2.02,1.35,0,.03,1.5,.84,"+ffd98a");box(2.04,1.6,0,.03,.6,.6,"e64a52");box(2.04,1.08,0,.03,.2,.6,"22407c")
finish("Shelter")
start()
for k in range(3):
    x=-.8+.8*k
    pts=[(x+.32*cos(pi*j/8),.5+.32*sin(pi*j/8)) for j in range(9)]
    pts=[(x+.32,.02)]+pts+[(x-.32,.02)]
    for a,b in zip(pts,pts[1:]):bar((a[0],a[1],0),(b[0],b[1],0),.032,"8ba3b8",6)
for x in [-.45]:
    for z in [-.52,.52]:
        ring=[(z+.33*cos(tau*j/12),.34+.33*sin(tau*j/12)) for j in range(13)]
        for a,b in zip(ring,ring[1:]):bar((x,a[1],a[0]),(x,b[1],b[0]),.026,K,5)
    for a,b in [((.34,-.52),(.38,-.02)),((.38,-.02),(.82,.36)),((.38,-.02),(.8,-.2)),((.8,-.2),(.82,.36)),((.34,-.52),(.8,-.2)),((.34,.52),(.98,.38))]:bar((x,a[0],a[1]),(x,b[0],b[1]),.028,"e8742f",5)
    box(x,.88,-.22,.12,.05,.26,K,cut=.03);bar((x-.24,1.0,.36),(x+.24,1.0,.36),.022,K,5)
finish("Bikes")

# Street photo booth: the changing room. Half-drawn ice-blue curtain, stool, bulbs round the sign, sample strips.
start()
R="c8433f";W="fbf4e2"
box(0,.09,0,1.66,.18,1.5,K,cut=.03)
box(0,1.2,-.68,1.56,2.1,.1,R);box(-.73,1.2,0,.1,2.1,1.4,R);box(.73,1.2,0,.1,2.1,1.4,R)
box(0,2.29,0,1.7,.12,1.54,K,cut=.03);box(0,.2,0,1.4,.04,1.3,"6d4a34")
box(.42,1.2,.66,.66,2.06,.1,R)                       # the panel with the machine in it
box(.42,1.55,.72,.5,.62,.03,K)
for i,c in enumerate(["ffd23c","63efff","ff7a35","8fd77a"]):
    box(.3+(i%2)*.24,1.7-(i//2)*.29,.74,.2,.25,.02,W);box(.3+(i%2)*.24,1.71-(i//2)*.29,.753,.16,.18,.01,c)
    bar((.3+(i%2)*.24,1.7-(i//2)*.29,.75),(.3+(i%2)*.24,1.7-(i//2)*.29,.765),.05,"8a5638",10)
    box(.3+(i%2)*.24,1.635-(i//2)*.29,.762,.11,.05,.012,I)
box(.42,1.02,.73,.42,.26,.05,M,cut=.02);box(.34,1.05,.765,.05,.12,.02,K);box(.5,1.03,.765,.16,.09,.02,"+63ff9b");box(.42,.72,.73,.3,.1,.04,K,cut=.02)
for s in [-1,1]:
    for y in [.38,2.1]:box(s*.79,y,0,.03,.05,1.36,W)
    box(s*.79,1.24,0,.02,.9,.86,W);box(s*.803,1.24,0,.02,.78,.74,"63cfe0")
    for y,w in [(1.44,.4),(1.26,.56),(1.08,.32)]:box(s*.815,y,.0,.02,.07,w,W)
# curtain: folds, drawn two thirds across
folds=[(-.66+.076*i,(.03 if i%2 else -.03)) for i in range(9)]
for (x0,z0),(x1,z1) in zip(folds,folds[1:]):
    pane([(x0,.62,.66+z0*1.5),(x1,.62,.66+z1*1.5),(x1,2.14,.66+z1),(x0,2.14,.66+z0)],"63cfe0" if z0<0 else "3fa6c4",.012)
bar((-.7,2.15,.66),(.1,2.15,.66),.018,M,8)
bar((-.3,.2,-.1),(-.3,.56,-.1),.04,M,8);bar((-.3,.56,-.1),(-.3,.64,-.1),.2,"ff7a35",16)
# lit sign box on the roof with bulbs
box(0,2.56,.5,1.5,.44,.26,K,cut=.05);box(0,2.56,.64,1.36,.32,.02,W)
for i in range(9):
    for y in [2.76,2.36]:bar((-.68+.17*i,y,.63),(-.68+.17*i,y,.675),.026,"+ffd23c",8)
finish("PhotoBooth")

bpy.ops.export_scene.gltf(filepath=str(root/'game/assets/city/Rescue.glb'),export_format='GLB',export_yup=True,export_animations=False,**({'export_vertex_color':'ACTIVE'} if bpy.app.version>=(4,2,0) else {'export_colors':True}))

# Contact sheet for review: every part on its own turntable spot.
out=Path(sys.argv[-1]) if sys.argv[-1].endswith('.png') else None
if out:
    spots={"Van":(-9,0),"Copter":(0,0),"Rotor":(0,0),"TailRotor":(0,0),"Flame":(6,0),"Barrel":(8,0),"Snowman":(10,0),"Balloon":(15,0),"Police":(-8,-8),"Ambulance":(-3,-8),"FireTruck":(3,-8),"Signal":(9,-8),"Shelter":(13,-8),"Bikes":(17,-8),"PhotoBooth":(5,-13),"TrainHead":(-14,-8),"TrainCar":(-18,-8)}
    for name,(x,y) in spots.items():
        o=bpy.data.objects[name];o.location=(x,y,3.02 if name=="Rotor" else (2.86 if name=="TailRotor" else 0))
        if name=="TailRotor":o.location=(x+.12,5.98,2.86)
    world=bpy.data.worlds.new("w");bpy.context.scene.world=world;world.use_nodes=True
    world.node_tree.nodes["Background"].inputs[0].default_value=(.5,.6,.75,1)
    sun=bpy.data.objects.new("s",bpy.data.lights.new("s",'SUN'));sun.data.energy=3;sun.rotation_euler=(.7,.3,.4);bpy.context.collection.objects.link(sun)
    cam=bpy.data.objects.new("c",bpy.data.cameras.new("c"));bpy.context.collection.objects.link(cam);bpy.context.scene.camera=cam
    cam.location=(-12,-30,13);cam.data.lens=38
    cam.rotation_euler=(Vector((2.5,1,2.4))-cam.location).to_track_quat('-Z','Y').to_euler()
    s=bpy.context.scene;s.render.engine='CYCLES';s.cycles.samples=12;s.cycles.use_denoising=False
    s.render.resolution_x=1500;s.render.resolution_y=640;s.render.filepath=str(out);bpy.ops.render.render(write_still=True)
