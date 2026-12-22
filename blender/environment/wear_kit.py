"""Hats, hair, glasses, vests, aprons and coats for the people of Westbrook. Attached to bones by npc.gd wear().
Run blender -b -t 3 -P blender/environment/wear_kit.py. Metres, Y up, faces +Z.
Head pieces: origin = Head bone (chin -.054, eyes .055, crown .18). Body pieces: origin = Spine2 bone (shoulders .19, waist -.3).
"""
from pathlib import Path
here=Path(__file__).resolve().parent
kit=(here/'indoor_kit.py').read_text().replace("__file__","str(here/'indoor_kit.py')")
exec(kit[:kit.index('# ---------- shops ----------')])
flat=finish
def finish(name): # soft shading, hard edges only where the shape really turns
    flat(name);m=bpy.data.objects[name].data;[setattr(q,'use_smooth',True) for q in m.polygons]
    if hasattr(m,'use_auto_smooth'):m.use_auto_smooth=True;m.auto_smooth_angle=.75
    else:m.set_sharp_from_angle(angle=.75)
P='*ffffff';GLD="f1ba3c";NAV="1c2c58"
def ell(y,rx,rz,n=22,zc=0,x=0):return [(x+rx*cos(tau*j/n),y,zc+rz*sin(tau*j/n)) for j in range(n)]
def dome(y0,y1,rx,rz,c,k=6,flat=.8,zc=.004):
    loft([ell(y0+(y1-y0)*sin(t*pi/2),rx*cos(t*pi/2)**flat+.004,rz*cos(t*pi/2)**flat+.004,zc=zc) for t in [i/k for i in range(k+1)]],c)
def visor(y,rx,rz,L,drop,c,wide=1.05,m=6,zc=.004,t=.009):
    out=[]
    for j in range(-m,m+1):
        a=pi/2+j/m*wide;r=L*cos(j/m*1.42)**.75+.004;q=drop*cos(j/m*1.3)
        ix,iz=rx*cos(a),zc+rz*sin(a);ox,oz=(rx+r*.25)*cos(a),zc+rz*sin(a)+r
        out.append([(ix,y,iz),(ox,y-q,oz),(ox,y-q-t,oz),(ix,y-t*1.6,iz)])
    loft(out,c)
def front(a):return max(0,sin(a)) # 1 straight ahead, 0 at the ears and behind
def scalp(rim,top,rx=.107,rz=.118,puff=lambda a,t:0,c=P,k=7,n=28,zc=.0,yc=.055):
    # hair that hugs the skull from a hairline up to the crown
    rows=[]
    for i in range(k+1):
        t=i/k;row=[]
        for j in range(n):
            a=tau*j/n;y0=rim(a);y=y0+(top-y0)*sin(t*pi/2)**.9
            up=max(0,(y-yc)/(top-yc));w=(1-up**2.4)**.5 if up<1 else 0
            q=puff(a,t);row.append(((rx*w+q)*cos(a),y+q*up,zc+(rz*w+q)*sin(a)))
        rows.append(row)
    loft(rows,c)
def line(front_y=.112,side=.045,back=-.015):return lambda a:(side+(front_y-side)*front(a)**.6) if sin(a)>0 else side+(back-side)*(-sin(a))**.8
def tube(pts,r,c,n=8):
    rows=[]
    for i,p in enumerate(pts):
        a=pts[max(0,i-1)];b=pts[min(len(pts)-1,i+1)];d=[b[k]-a[k] for k in range(3)];l=sum(v*v for v in d)**.5;d=[v/l for v in d]
        u=(d[1],-d[0],0) if abs(d[2])>.9 else (-d[2]*0+d[1],-d[0],0);m=sum(v*v for v in u)**.5 or 1;u=[v/m for v in u]
        w=[d[1]*u[2]-d[2]*u[1],d[2]*u[0]-d[0]*u[2],d[0]*u[1]-d[1]*u[0]];R=r[i] if isinstance(r,(list,tuple)) else r
        rows.append([tuple(p[k]+R*(cos(tau*j/n)*u[k]+sin(tau*j/n)*w[k]) for k in range(3)) for j in range(n)])
    loft(rows,c)

# ---------- hats ----------
start() # police
loft([ell(.088,.114,.127),ell(.128,.116,.13)],I);loft([ell(.128,.117,.131),ell(.158,.132,.146,zc=.01),ell(.194,.152,.164,zc=.014),ell(.212,.14,.15,zc=.012),ell(.22,.05,.06,zc=.01)],NAV)
visor(.098,.114,.128,.062,.022,I);box(0,.166,.166,.052,.056,.014,GLD,cut=.014,tilt=0);box(0,.168,.175,.024,.026,.008,"fff1c2")
box(0,.107,.134,.15,.012,.008,GLD);finish("CapPolice")
start() # firefighter
dome(.082,.25,.126,.142,P,k=7,flat=.62);visor(.09,.124,.14,.045,.012,P)
loft([ell(.078,.128,.144),ell(.072,.158,.178,zc=-.016),ell(.062,.16,.182,zc=-.016),ell(.066,.126,.142)],P)
loft([[(-.012,.2,.12),(.012,.2,.12),(.012,.236,.12),(-.012,.236,.12)],[(-.014,.255,.0),(.014,.255,.0),(.014,.283,.0),(-.014,.283,.0)],[(-.012,.19,-.125),(.012,.19,-.125),(.012,.224,-.13),(-.012,.224,-.13)]],GLD)
box(0,.165,.144,.082,.1,.014,GLD,cut=.02);box(0,.165,.154,.05,.06,.008,I,cut=.012);loft([ell(.092,.1285,.1445),ell(.106,.1285,.1445)],"f6f0c8");finish("HelmetFire")
start() # hard hat
dome(.092,.236,.124,.138,P,k=7,flat=.6);visor(.098,.122,.136,.05,.01,P);loft([ell(.09,.125,.139),ell(.088,.142,.156),ell(.08,.142,.156),ell(.08,.124,.138)],P)
for x in [-.045,0,.045]:tube([(x*1.1,.15+.03*(x==0),.126-abs(x)*.5),(x,.226+.012*(x==0),.06),(x,.24+.008*(x==0),-.01),(x,.2+.02*(x==0),-.095)],.011,P,6)
finish("HardHat")
start() # baseball cap
dome(.086,.212,.114,.127,P,k=7,flat=.62);visor(.096,.112,.125,.088,.012,P);disk(0,.216,.004,.012,.012,P,8);loft([ell(.084,.1155,.1285),ell(.096,.1155,.1285)],I);box(0,.14,.129,.05,.04,.012,WHT,cut=.012,tilt=0);finish("BallCap")
start() # the same cap, worn backwards
dome(.086,.212,.114,.127,P,k=7,flat=.62)
loft([[(-x,y,-z) for x,y,z in r] for r in [[(.112*cos(pi/2+j/6*1.05),.096,.125*sin(pi/2+j/6*1.05)),((.112+.02)*cos(pi/2+j/6*1.05),.082,.125*sin(pi/2+j/6*1.05)+.08*cos(j/6*1.42)**.75+.004),((.112+.02)*cos(pi/2+j/6*1.05),.073,.125*sin(pi/2+j/6*1.05)+.08*cos(j/6*1.42)**.75+.004),(.112*cos(pi/2+j/6*1.05),.082,.125*sin(pi/2+j/6*1.05))] for j in range(-6,7)]],P)
loft([ell(.084,.1155,.1285),ell(.096,.1155,.1285)],I);box(0,.115,.131,.06,.028,.008,I,cut=.01);finish("CapBack")
start() # beanie
dome(.1,.25,.117,.129,P,k=8,flat=.7);loft([ell(.074,.119,.131),ell(.08,.126,.138),ell(.118,.127,.139),ell(.126,.117,.129)],P)
for j in range(16):a=tau*j/16;tube([(.121*cos(a),.128,.004+.133*sin(a)),(.1*cos(a),.2,.004+.11*sin(a)),(.045*cos(a),.243,.004+.05*sin(a))],.006,P,5)
finish("Beanie")
start() # beanie with a pompom
dome(.1,.25,.117,.129,P,k=8,flat=.7);loft([ell(.074,.119,.131),ell(.08,.126,.138),ell(.118,.127,.139),ell(.126,.117,.129)],WHT)
for j in range(9):oval(.022*cos(j*2.4),.272+.012*((j%3)-1),.022*sin(j*2.4),.026,.026,.026,WHT,6)
finish("BeaniePom")
start() # wide brim hat
loft([ell(.1,.114,.127),ell(.15,.112,.125),ell(.2,.1,.112),ell(.216,.09,.1),ell(.208,.03,.05)],P);loft([ell(.104,.116,.129),ell(.134,.1155,.1285)],I)
loft([ell(.106,.112,.126),ell(.092,.17,.19),ell(.1,.205,.222),ell(.094,.205,.222),ell(.084,.17,.19),ell(.096,.112,.126)],P);finish("SunHat")
start() # headset: the man in the chair
tube([(.128*cos(a),.05+.172*sin(a),-.004) for a in [pi*i/12 for i in range(13)]],.013,I,7);tube([(.112*cos(a),.055+.158*sin(a),-.004) for a in [pi*(.24+.52*i/8) for i in range(9)]],.012,P,7)
for s in [-1,1]:
    for r,x,c in [(.046,.122,I),(.04,.142,P),(.026,.153,"+5fe9ff")]:loft([[(s*(x-.012),.05+r*cos(tau*j/14),-.004+r*sin(tau*j/14)) for j in range(14)],[(s*(x+.006),.05+r*cos(tau*j/14),-.004+r*sin(tau*j/14)) for j in range(14)]],c)
tube([(-.14,.03,.02),(-.135,-.012,.07),(-.098,-.03,.115),(-.05,-.028,.138)],.006,I,6);oval(-.042,-.027,.14,.014,.011,.012,"+5fe9ff",7);finish("Headset")
start() # headphones round the ears
tube([(.126*cos(a),.05+.172*sin(a),-.004) for a in [pi*i/12 for i in range(13)]],.012,P,7)
for s in [-1,1]:
    for r,x,c in [(.05,.122,I),(.043,.142,P),(.024,.153,WHT)]:loft([[(s*(x-.012),.05+r*cos(tau*j/14),-.004+r*sin(tau*j/14)) for j in range(14)],[(s*(x+.006),.05+r*cos(tau*j/14),-.004+r*sin(tau*j/14)) for j in range(14)]],c)
finish("Headphones")
start() # sweatband
loft([ell(.092,.111,.124),ell(.096,.117,.13),ell(.12,.116,.129),ell(.124,.109,.122)],P);loft([ell(.104,.1175,.1305),ell(.112,.1173,.1303)],WHT);finish("Sweatband")

# ---------- hair ----------
wave=lambda a,t:.004*sin(a*9+t*5)
start();scalp(line(.108,.035,-.03),.198,puff=lambda a,t:.004+.003*sin(a*14));finish("HairShort")
def bobrim(low,back):return lambda a:.092 if front(a)>.72 else (.092+(low-.092)*min(1,(.72-front(a))/.22) if sin(a)>0 else low+(back-low)*(-sin(a))**1.5)
start();scalp(bobrim(-.065,-.1),.212,.112,.124,puff=lambda a,t:.006+.02*(1-t)*(1-front(a))*.6+.003*sin(a*13));finish("HairBob")
start() # long: falls behind the shoulders and over the front
scalp(bobrim(-.07,-.12),.212,.112,.124,puff=lambda a,t:.006+.022*(1-t)*(1-front(a))+.003*sin(a*13))
for s in [-1,1]:
    tube([(s*.112,.02,.035),(s*.128,-.08,.05),(s*.13,-.18,.115),(s*.118,-.29,.15),(s*.1,-.36,.152)],[.036,.044,.042,.034,.008],P,8);tube([(s*.09,.0,-.06),(s*.118,-.1,-.07),(s*.12,-.16,-.12)],[.04,.05,.03],P,8)
loft([[(-w,y,z-d),(w,y,z-d),(w*.92,y,z+d),(-w*.92,y,z+d)] for y,w,z,d in [(-.04,.1,-.1,.034),(-.13,.13,-.15,.04),(-.22,.135,-.205,.034),(-.33,.115,-.262,.026),(-.4,.06,-.258,.008)]],P);finish("HairLong")
start() # ponytail
scalp(line(.11,.05,-.01),.2,puff=lambda a,t:.003+.002*sin(a*16));tube([(0,.13,-.1),(0,.155,-.135)],.026,"d8434a",9)
tube([(0,.15,-.13),(0,.165,-.18),(.01,.11,-.225),(.02,.0,-.235),(.01,-.1,-.225),(-.005,-.17,-.205)],[.022,.042,.05,.045,.032,.006],P,9);finish("HairPony")
start() # top bun
scalp(line(.11,.05,-.012),.2,puff=lambda a,t:.003+.002*sin(a*16));lathe(0,.19,-.045,[(0,.03),(.014,.034),(.018,.028)],YEL,12)
for j in range(8):oval(.032*cos(j*2.4),.236+.013*((j%3)-1),-.045+.032*sin(j*2.4),.036,.032,.036,P,8)
finish("HairBun")
start() # afro
scalp(lambda a:.098 if front(a)>.8 else (.098-.09*min(1,(.8-front(a))/.3) if sin(a)>0 else .008-.03*(-sin(a))),.27,.128,.138,puff=lambda a,t:.03+.014*sin(a*9+t*4)*cos(t*13+a*4),k=9,n=32,zc=-.012,yc=.08);finish("HairAfro")
start() # two buns
scalp(line(.11,.05,-.012),.2,puff=lambda a,t:.003+.002*sin(a*16))
for s in [-1,1]:
    for j in range(7):oval(s*.085+.022*cos(j*2.4),.2+.012*((j%3)-1),-.02+.022*sin(j*2.4),.031,.031,.031,P,8)
finish("HairPuffs")
start() # locs
scalp(line(.108,.04,-.01),.205,puff=lambda a,t:.008+.005*sin(a*11))
for j in range(15):
    a=-pi/2+(j-7)*.25;x,z=.108*cos(a),.118*sin(a);l=.15-.02*(j%3)
    tube([(x*.9,.09,z*.9),(x*1.13,.02,z*1.13),(x*1.24,-.05,z*1.22-.004*(j%2)),(x*1.26,-l+.02,z*1.28)],[.013,.017,.016,.009],P,6)
    if j%3==1:tube([(x*1.23,-.045,z*1.215),(x*1.245,-.062,z*1.235)],.0195,GLD,6)
finish("HairLocs")
start() # two braids
scalp(line(.11,.05,-.02),.2,puff=lambda a,t:.004*(abs(cos(a))>.06)+.002*sin(a*16))
for s in [-1,1]:
    for j in range(8):oval(s*(.108+.012*min(j,3)),.01-j*.045,.02+.019*j-.0012*j*j,.03-.0012*j,.032,.03-.0012*j,P,7)
    disk(s*.144,-.345,.112,.021,.022,"ef7fa8",9);oval(s*.144,-.375,.113,.02,.03,.02,P,7)
finish("HairBraids")
start() # crest
scalp(line(.1,.05,.0),.186,puff=lambda a,t:.001)
for j in range(9):
    t=j/8;a=pi*(.18+.72*t);z,y=.115*cos(a),.055+.125*sin(a);tube([(0,y,z),(0,y+.05*sin(a)+.02,z*1.25),(0,y+.1*sin(a)+.018,z*1.5-.012)],[.03,.024,.003],P,6)
finish("HairCrest")

# ---------- faces ----------
def frames(r,c,lens,h=1.0):
    start()
    for s in [-1,1]:
        q=lambda k,z:[(s*.037+k*cos(tau*j/14),.056+k*h*sin(tau*j/14),z-.012*abs(cos(tau*j/14))*(cos(tau*j/14)*s>0)) for j in range(14)]
        [loft([[p0,p1,p2,p3],[r0,r1,r2,r3]],c) for p0,p1,p2,p3,r0,r1,r2,r3 in [(q(r,.116)[j],q(r+.007,.116)[j],q(r+.007,.123)[j],q(r,.123)[j],q(r,.116)[(j+1)%14],q(r+.007,.116)[(j+1)%14],q(r+.007,.123)[(j+1)%14],q(r,.123)[(j+1)%14]) for j in range(14)]]
        if lens:loft([q(r,.118),q(r,.121)],lens)
        bar((s*(.037+r+.004),.062,.106),(s*.106,.062,.0),.0045,c,5)
    bar((-.014,.062,.122),(.014,.062,.122),.0045,c,5)
frames(.025,I,None,.95);finish("Glasses")
frames(.029,I,"0d0f1a",.74);finish("Shades")
start() # beard and moustache
rows=[]
for j in range(-7,8):
    a=pi/2+j/7*1.5;k=abs(j)/7;x,z=cos(a),sin(a);rows.append([(.09*x,.03*k+.0-.016*(1-k),.004+.1*z),(.1*x,.03*k-.004-.016*(1-k),.004+.116*z),(.094*x,-.075+.055*k,.004+.112*z),(.07*x,-.072+.05*k,.004+.07*z)])
loft(rows,P);tube([(-.034,.004,.112),(-.016,.014,.122),(0,.012,.125),(.016,.014,.122),(.034,.004,.112)],[.004,.009,.008,.009,.004],P,6);finish("Beard")
start() # bandana over the nose, knot behind
rows=[]
for j in range(-9,10):
    a=pi/2+j/9*pi*.98;k=abs(j)/9;x,z=cos(a),sin(a);f=max(0,1-k*2.2);rows.append([(.106*x,.032+.004*f,.004+.118*z+.012*f),(.113*x,.03,.004+.125*z+.014*f),(.105*x,-.045-.075*f,.004+.118*z+.012*f),(.095*x,-.04-.07*f,.004+.108*z+.01*f)])
loft(rows,P)
for s in [-1,1]:loft([[(0,.0,-.12),(0,-.02,-.12),(0,-.02,-.13),(0,.0,-.13)],[(s*.05,-.03,-.135),(s*.035,-.09,-.135),(s*.035,-.09,-.142),(s*.05,-.03,-.142)]],P)
for s in [-1,1]:
    for k in range(3):box(s*(.03+k*.026),-.012,.139-k*.013-k*k*.003,.012,.012,.006,WHT,yaw=s*(.35+k*.25))
finish("Bandana")

# ---------- bodies ----------
def sq(y,rx,rz,zc=0,n=24):return [(rx*(abs(cos(tau*j/n))**.72)*(1 if cos(tau*j/n)>=0 else -1),y,zc+rz*(abs(sin(tau*j/n))**.72)*(1 if sin(tau*j/n)>=0 else -1)) for j in range(n)]
def vest(c,trim,plate):
    loft([sq(-.34,.186,.152),sq(-.2,.2,.166),sq(-.02,.212,.172),sq(.05,.196,.166)],c)
    for s in [-1,1]:tube([(s*.115,.03,.166),(s*.125,.13,.13),(s*.13,.175,.02),(s*.125,.13,-.115),(s*.115,.03,-.165)],.034,c,8)
    if plate=="cop":
        box(0,-.04,.176,.2,.055,.012,WHT);box(-.075,.03,.178,.045,.055,.016,GLD,cut=.012);box(.09,.0,.18,.04,.09,.034,I);bar((.105,.04,.18),(.105,.11,.178),.005,I,5)
        for k in range(4):box(-.13+k*.087,-.2,.176,.07,.1,.036,trim,cut=.01);box(-.13+k*.087,-.158,.196,.07,.022,.01,I)
        box(0,-.03,-.176,.27,.075,.012,WHT)
        for k,w in enumerate([.03,.022,.03,.012,.03,.03]):box(-.095+k*.038,-.03,-.184,w,.045,.006,I)
    else:
        for y in [-.27,-.1]:loft([sq(y-.022,.206 if y>-.2 else .194,.172 if y>-.2 else .162),sq(y+.022,.211 if y>-.2 else .199,.175 if y>-.2 else .166)],trim)
        for s in [-1,1]:box(s*.115,-.0,.176,.036,.12,.008,trim)
        box(0,-.17,.17,.012,.34,.012,I)
start();vest(NAV,"2f4378","cop");finish("VestPolice")
start();vest("*ffffff","f6f6d8","hi");finish("VestSafety")
start() # apron: bib, skirt, pocket, strings
loft([[(-w,y,z),(w,y,z),(w,y,z-.02),(-w,y,z-.02)] for y,w,z in [(.06,.1,.17),(-.06,.13,.186),(-.18,.15,.186),(-.3,.17,.17)]],P)
loft([[(-w,y,z),(-w*.5,y,z+.03),(w*.5,y,z+.03),(w,y,z),(w,y,z-.02),(-w,y,z-.02)] for y,w,z in [(-.3,.17,.165),(-.45,.185,.17),(-.62,.19,.175)]],P)
box(0,-.4,.206,.2,.1,.012,I);box(0,-.352,.212,.2,.014,.008,WHT);loft([sq(-.315,.186,.17),sq(-.29,.186,.17)],P)
for s in [-1,1]:tube([(s*.09,.05,.165),(s*.105,.14,.125),(s*.09,.2,.02),(s*.05,.18,-.09)],.012,P,6)
box(.045,-.33,.214,.012,.09,.01,YEL);finish("Apron")
start() # medic bag and cross
tube([(-.15,.13,.1),(-.05,.02,.172),(.1,-.14,.178),(.2,-.3,.12)],.016,I,6);tube([(-.15,.13,.1),(-.16,.17,0),(-.05,.06,-.165),(.12,-.16,-.17),(.21,-.32,-.05)],.016,I,6)
box(.27,-.42,.02,.13,.22,.27,"d8434a",cut=.04);box(.34,-.42,.02,.012,.12,.04,WHT);box(.34,-.42,.02,.012,.04,.12,WHT);finish("MedicBag")
start() # long coat: open skirt from the waist to the knee, collar and lapels
def hem(rows,c,gap,m=22):
    out=[]
    for y,rx,rz,zc in rows:
        ring=[(rx*cos(a),y,zc+rz*sin(a)*(1+.0)) for a in [pi/2+gap+(tau-2*gap)*j/m for j in range(m+1)]]
        out.append(ring+[(x*.93,y,zc+(z-zc)*.92) for x,y,z in ring[::-1]])
    loft(out,c)
hem([(-.26,.2,.155,0),(-.36,.215,.17,-.005),(-.55,.25,.2,-.015),(-.78,.29,.235,-.025)],P,.34)
for s in [-1,1]:
    loft([[(s*.05,.12,.155),(s*.14,.15,.12),(s*.145,.12,.135),(s*.055,.09,.17)],[(s*.035,-.02,.168),(s*.13,.02,.165),(s*.13,.0,.172),(s*.038,-.04,.178)],[(s*.03,-.2,.165),(s*.045,-.2,.165),(s*.045,-.21,.17),(s*.03,-.21,.17)]],P)
    box(s*.165,-.42,.16,.09,.02,.012,I,yaw=s*.55)
loft([ell(.14,.13,.125,zc=-.015),ell(.225,.115,.115,zc=-.02),ell(.23,.105,.105,zc=-.02),ell(.14,.118,.112,zc=-.015)],P);finish("Coat")
start() # skirt
loft([sq(-.27,.186,.15),sq(-.34,.205,.17),sq(-.5,.255,.215),sq(-.66,.3,.25),sq(-.665,.285,.235),sq(-.5,.24,.2)],P);loft([sq(-.285,.19,.154),sq(-.25,.188,.153)],I)
finish("Skirt")
start() # scarf
loft([ell(.15,.12,.13,zc=.0),ell(.17,.142,.15),ell(.21,.138,.146),ell(.228,.108,.118),ell(.2,.1,.11)],P)
loft([[(-.09,y,z),(-.03,y,z),(-.03,y,z-.02),(-.09,y,z-.02)] for y,z in [(.17,.15),(.05,.182),(-.1,.186),(-.17,.182)]],P)
for k in range(4):box(-.08+k*.014,-.19,.175,.008,.05,.01,WHT)
box(-.06,-.1,.189,.06,.022,.004,WHT);finish("Scarf")
start() # tie and collar
for s in [-1,1]:loft([[(0,.175,.125),(s*.075,.2,.09),(s*.075,.185,.1),(0,.16,.135)],[(s*.035,.125,.15),(s*.06,.13,.14),(s*.06,.12,.142),(s*.035,.115,.155)]],WHT)
loft([[(-.02,.15,.15),(.02,.15,.15),(.02,.15,.136),(-.02,.15,.136)],[(-.013,.12,.166),(.013,.12,.166),(.013,.12,.15),(-.013,.12,.15)],[(-.032,-.13,.178),(.032,-.13,.178),(.032,-.13,.164),(-.032,-.13,.164)],[(-.004,-.18,.176),(.004,-.18,.176),(.004,-.18,.166),(-.004,-.18,.166)]],P);finish("Tie")
start() # closes the back of the jacket once the backpack is off
loft([[(-.075,y,z),(.075,y,z),(.075,y,z+.02),(-.075,y,z+.02)] for y,z in [(-.335,-.118),(-.2,-.137),(-.05,-.143),(.07,-.138),(.13,-.118)]],P);box(0,-.1,-.143,.012,.4,.008,I);finish("Back")
start() # tote bag on the shoulder
tube([(.2,-.16,.09),(.21,.05,.07),(.19,.17,.0),(.21,.05,-.07),(.2,-.16,-.09)],.011,CRM,6);loft([[(.2,y,-d),(.2,y,d),(.2+w,y,d),(.2+w,y,-d)] for y,w,d in [(-.15,.05,.13),(-.3,.085,.14),(-.44,.08,.14)]],CRM);box(.284,-.3,0,.008,.12,.14,P);finish("Tote")

bpy.ops.export_scene.gltf(filepath=str(root/'game/assets/city/Wear.glb'),export_format='GLB',export_yup=True,export_animations=False,**({'export_vertex_color':'ACTIVE'} if bpy.app.version>=(4,2,0) else {'export_colors':True}))
print("WEAR",[(o.name,len(o.data.polygons)) for o in bpy.data.objects if o.type=="MESH"])
