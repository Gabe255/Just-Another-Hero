"""The biggest crimes: demolition walker (in jointed parts), stolen bank vault, street racer, paint bomb.
Run blender -b -t 3 -P blender/environment/heist_kit.py -- [sheet.png]. Shares the drawing helpers of the other kits.
Walker parts hang from their own joint: hull origin = hips, thigh and shin run down -Y, arms run along +Z.
"""
from pathlib import Path
here=Path(__file__).resolve().parent
text=(here/'rescue_kit.py').read_text()
__file__=str(here/'rescue_kit.py')
exec(text[:text.index('# Getaway van')])
Y="ffb52e";YD="d98a1c";H="2a2f49";HL="454c70";ST="8b93ad";RD="d8434a"

def stripes(x0,x1,y,z,h,n=7,face=1): # hazard tape on a panel that faces z
    w=(x1-x0)/n
    box((x0+x1)/2,y,z,x1-x0,h,.05,Y)
    for k in range(n):
        a=x0+k*w
        q=[(a,y-h/2,z+face*.03),(a+w*.5,y-h/2,z+face*.03),(a+w*.95,y+h/2,z+face*.03),(a+w*.45,y+h/2,z+face*.03)]
        pane(q,I,.012)

# ---- walker
start()
box(0,-.1,0,2.6,1.0,1.9,H,cut=.3)                         # pelvis
for s in [-1,1]:bar((s*1.0,0,0),(s*2.15,0,0),.72,ST,16);bar((s*2.1,0,0),(s*2.3,0,0),.5,H,16)
disk(0,.62,0,1.25,.5,ST,20);disk(0,.62,0,1.32,.16,I,20)
loft([[(-w,y,b+k),(-w+k,y,b),(w-k,y,b),(w,y,b+k),(w,y,f-k),(w-k,y,f),(-w+k,y,f),(-w,y,f-k)] for y,w,b,f,k in [(.85,1.9,-1.9,1.5,.4),(1.5,2.6,-2.5,2.0,.5),(3.4,2.8,-2.7,2.1,.5),(4.3,2.3,-2.4,1.5,.45),(4.6,1.6,-1.9,.9,.4)]],Y)
loft([[(-w,y,b),(w,y,b),(w,y,f),(-w,y,f)] for y,w,b,f in [(1.62,2.72,-1.2,1.0),(3.2,2.9,-1.3,1.05)]],YD)
stripes(-2.0,2.0,1.72,2.08,.42,9)
# operator's cabin, offset like a real excavator
box(-1.0,3.2,2.1,1.9,1.9,1.5,H,cut=.16);box(-1.0,3.35,2.87,1.55,1.25,.04,"~1d385c");box(-1.97,3.35,2.15,.04,1.2,1.0,"~1d385c");box(-.03,3.35,2.15,.04,1.2,1.0,"~1d385c")
box(-1.0,4.22,2.15,2.05,.14,1.7,RD,cut=.05)
for k in range(5):box(-1.6+k*.3,3.35,2.93,.05,1.3,.05,I)
for x in [-1.6,-1.0,-.4]:bar((x,4.38,2.85),(x,4.38,3.0),.14,"+fff2bd",12);box(x,4.38,2.8,.34,.3,.14,I)
# chest vents and big rivets
for k in range(4):box(1.15,2.5+k*.3,2.1,1.7,.12,.12,I)
for x in [-2.3,2.3]:
    for y in [1.7,2.4,3.1]:bar((x,y,2.0),(x,y,2.16),.1,ST,8)
# exhausts, engine deck
for s in [-1,1]:
    bar((s*1.5,4.2,-1.5),(s*1.5,6.0,-1.7),.24,I,12);bar((s*1.5,5.8,-1.68),(s*1.5,6.2,-1.72),.3,ST,12)
    bar((s*2.4,3.3,-.1),(s*3.5,3.3,-.1),.85,ST,18);bar((s*3.4,3.3,-.1),(s*3.62,3.3,-.1),.6,RD,18) # shoulders
box(0,2.7,-2.75,3.2,2.2,.3,H,cut=.1)
for s in [-1,1]:box(s*1.0,5.0,.2,.2,.8,.2,I);oval(s*1.0,5.5,.2,.26,.3,.26,"+ff8a3d",10)
finish("MechHull")
start()
bar((-.55,0,0),(.55,0,0),.78,ST,16)
loft([[(-w,y,-d),(w,y,-d),(w,y,d),(-w,y,d)] for y,w,d in [(-.2,.62,.62),(-.8,.8,.85),(-2.4,.66,.72),(-3.2,.5,.55)]],Y)
for s in [-1,1]:bar((s*.5,-.5,.9),(s*.5,-2.9,.7),.14,ST,10);bar((s*.5,-.5,.9),(s*.5,-1.7,.8),.2,H,10)
stripes(-.6,.6,-1.5,.86,.4,4)
finish("MechThigh")
start()
bar((-.7,0,0),(.7,0,0),.5,H,16)
loft([[(-w,y,-b),(w,y,-b),(w,y,d),(-w,y,d)] for y,w,b,d in [(-.35,.5,.5,.5),(-1.0,.72,.7,.72),(-2.5,.6,.55,.6),(-2.9,.5,.5,.5)]],YD)
box(0,-1.2,.78,.9,1.3,.12,Y,cut=.05)
bar((-.6,-2.9,0),(.6,-2.9,0),.42,ST,14)
finish("MechShin")
start()  # ankle at the origin, so the sole can stay flat
loft([[(-w,y,b+k),(-w+k,y,b),(w-k,y,b),(w,y,b+k),(w,y,f-k),(w-k,y,f),(-w+k,y,f),(-w,y,f-k)] for y,w,b,f,k in [(-.7,1.15,-1.2,1.9,.3),(-.4,1.15,-1.2,1.9,.3),(-.1,.75,-.8,.9,.2)]],H)
for x in [-.75,0,.75]:box(x,-.48,1.95,.5,.42,.5,ST,cut=.08)
finish("MechFoot")
start()  # the weak spot: a hot hydraulic joint
bar((-.86,0,0),(.86,0,0),.66,"+ff8a2e",18)
for x in [-.92,.92]:bar((x-.08,0,0),(x+.08,0,0),.78,I,18);bar((x-.1,0,0),(x+.1,0,0),.34,"+fff0a0",12)
finish("MechJoint")
start()
oval(0,0,0,.95,.95,.7,"+ff5a2a",16);oval(0,0,-.35,.62,.62,.6,"+fff0a0",14)
for k in range(8):
    t=tau*k/8;box(1.05*sin(t),1.05*cos(t),0,.3,.3,.5,I)
finish("MechCore")
start()  # left arm: demolition claw
bar((-.4,0,0),(.4,0,0),.6,ST,14)
box(0,0,1.5,.8,.9,2.6,Y,cut=.1);bar((0,.5,.5),(0,.3,2.8),.15,ST,10)
box(0,-.1,3.1,.7,.7,1.0,H,cut=.08)
for a in [0,tau/3,2*tau/3]:
    d=Vector((sin(a),cos(a),0));o=Vector((0,-.1,3.5))
    bar(o+d*.25,o+d*1.0+Vector((0,0,.7)),.2,ST,8);bar(o+d*1.0+Vector((0,0,.7)),o+d*.35+Vector((0,0,1.7)),.2,ST,8,.05)
finish("MechClaw")
start()  # right arm: lattice crane boom, the ball hangs from its tip in game
bar((-.4,0,0),(.4,0,0),.6,ST,14)
for x in [-.34,.34]:
    for y in [-.34,.34]:bar((x,y,.3),(x*.5,y*.5,5.2),.08,RD,6)
for k in range(8):
    z=.5+k*.58;q=.34*(1-.5*k/8)
    for x in [-1,1]:bar((x*q,-q,z),(x*q*.95,q,z+.55),.045,RD,6)
    for y in [-1,1]:bar((-q,y*q,z),(q*.95,y*q,z+.55),.045,RD,6)
bar((-.22,0,5.2),(.22,0,5.2),.3,I,14)
finish("MechBoom")
start()
oval(0,0,0,1.0,1.0,1.0,H,18)
for y in [-.45,0,.45]:
    r=(1-y*y)**.5;disk(0,y,0,r+.02,.09,HL,20)
disk(0,1.02,0,.24,.24,ST,12)
finish("MechBall")

# ---- the vault, torn out of a bank with a bit of wall still on it
start()
box(0,1.7,0,3.4,3.4,2.8,HL,cut=.22)
for s in [-1,1]:
    for y in [.35,3.05]:box(s*1.35,y,1.42,.5,.5,.1,ST,cut=.1)
bar((0,1.7,1.35),(0,1.7,1.72),1.28,ST,28);bar((0,1.7,1.7),(0,1.7,1.8),1.1,"aeb6ca",28);bar((0,1.7,1.78),(0,1.7,1.9),.34,G,18)
for k in range(5):
    t=tau*k/5;bar((0,1.7,1.9),(.82*sin(t),1.7+.82*cos(t),1.94),.055,G,8);oval(.82*sin(t),1.7+.82*cos(t),1.94,.11,.11,.09,G,8)
for k in range(12):
    t=tau*k/12;bar((1.18*sin(t),1.7+1.18*cos(t),1.7),(1.18*sin(t),1.7+1.18*cos(t),1.84),.07,I,8)
for x,y,w,h in [(-1.95,.6,.6,1.1),(1.9,2.6,.55,.8),(-1.85,2.5,.4,.6),(1.95,.5,.5,.7)]:box(x,y,-.3,w,h,1.3,"b05c46",tilt=.12*(1 if x>0 else -1));box(x,y+.1,.37,w*.9,.06,.03,C)
for s in [-1,1]:
    for z in [-1.0,1.0]:bar((s*1.3,3.3,z),(s*1.3,3.75,z),.12,I,10)
finish("Vault")

# ---- street racer: wide, low, painted per car
start()
shell([(.16,.92,-2.05,2.2,.2),(.3,1.06,-2.12,2.3,.24),(.46,1.08,-2.12,2.3,.2)],I)
shell([(.38,1.08,-2.08,2.26,.24),(.66,1.12,-2.1,2.2,.28),(.86,1.06,-2.06,1.7,.3),(.94,.98,-1.98,1.1,.3)],"*ffffff")
shell([(.9,.92,-1.55,.95,.2),(1.3,.72,-1.05,.12,.16),(1.36,.62,-.95,.02,.14)],"*ffffff")
cab(.68,-.2,[(.9,.92,.95),(1.3,.72,.12)],.95,1.27)
for s in [-1,1]:
    for z in [-1.36,1.42]:arch(s,1.13,.4,z);wheel(s,z,.4,1.08)
    box(s*.3,.955,1.35,.22,.03,1.3,C);box(s*.3,1.375,-.45,.2,.02,.9,C)
    box(s*.74,.66,2.24,.42,.13,.08,"+fff2bd");box(s*.7,.7,-2.12,.5,.1,.05,"+ff3149")
    box(s*.78,1.2,-1.86,.08,.36,.3,I);bar((s*.45,.36,-2.1),(s*.45,.36,-2.3),.09,ST,10)
    box(s*1.08,.3,.0,.1,.16,1.7,I)
box(0,1.4,-1.9,2.1,.07,.42,"*ffffff",cut=.03);box(0,.42,2.28,1.5,.2,.1,I,cut=.04);box(0,.24,2.36,2.0,.06,.3,I,cut=.03)
finish("Racer")

# ---- the savings bank's front: steps, columns, a pediment with a coin on it, brass doors
start()
STN="efe4cc";STD="c9b896";GR="2f6b5a"
for k,(d,h) in enumerate([(2.7,.15),(2.3,.3),(1.9,.45)]):box(0,h-.075,d/2,8.0-.0*k,.15,d,STN if k%2==0 else STD)
box(0,2.5,.12,7.7,4.2,.24,STD)
for x in [-3.3,-1.75,1.75,3.3]:
    box(x,.56,1.4,.78,.22,.78,STN,cut=.06);bar((x,.6,1.4),(x,4.0,1.4),.29,STN,12,.25);box(x,4.06,1.4,.76,.2,.76,STN,cut=.05)
    for k in range(6):
        t=tau*k/6+.2;bar((x+.285*sin(t),.75,1.4+.285*cos(t)),(x+.25*sin(t),3.9,1.4+.25*cos(t)),.025,STD,5)
box(0,4.5,.95,8.1,.7,1.9,GR);box(0,4.2,1.0,8.25,.09,2.0,G);box(0,4.88,1.0,8.35,.12,2.05,STN)
loft([[(-4.15,4.94,z),(4.15,4.94,z),(0,6.35,z)] for z in [0,1.95]],STN);loft([[(-3.4,5.06,z),(3.4,5.06,z),(0,6.12,z)] for z in [1.9,1.98]],GR)
bar((0,5.44,1.95),(0,5.44,2.08),.36,G,20);bar((0,5.44,2.05),(0,5.44,2.12),.27,"ffd98a",20);box(0,5.44,2.14,.07,.36,.03,GR);box(0,5.52,2.14,.2,.06,.03,GR);box(0,5.36,2.14,.2,.06,.03,GR)
box(0,1.75,.3,2.5,2.7,.14,I);box(0,3.3,.34,2.5,.5,.1,"+ffe0a0")
for s in [-1,1]:
    box(s*2.55,1.95,.28,1.0,1.9,.1,I);box(s*2.55,1.95,.34,.84,1.74,.03,"~1d385c");box(s*2.55,1.95,.37,.05,1.74,.03,G)
    bar((s*3.3,2.7,1.68),(s*3.3,2.7,1.92),.04,M,6);oval(s*3.3,2.72,1.98,.15,.19,.15,"+ffe6a8",10)
box(3.55,3.55,.36,.34,.34,.22,R,cut=.04);bar((3.55,3.55,.46),(3.55,3.55,.56),.12,C,12)
finish("BankFront")
start()  # one door leaf, hinge at the origin
box(.58,1.15,0,1.14,2.3,.1,"b5832f",cut=.02)
for y in [.55,1.65]:box(.58,y,.06,.84,.86,.04,"d9a441",cut=.02)
bar((1.0,.95,.1),(1.0,1.45,.1),.035,C,8)
finish("BankDoor")
start()
oval(0,.32,0,.34,.36,.28,"d9c49a",10);bar((0,.6,0),(0,.76,0),.12,"d9c49a",8,.19);bar((0,.6,0),(0,.64,0),.15,R,8)
box(0,.32,.27,.05,.3,.04,GR);box(0,.38,.275,.18,.05,.04,GR);box(0,.26,.275,.18,.05,.04,GR)
finish("MoneyBag")

# ---- paint bomb: a drum of slime with a clock on it
start()
disk(0,.42,0,.34,.8,"4a3b78",18)
for y in [.08,.42,.76]:disk(0,y,0,.365,.07,I,18)
disk(0,.59,0,.35,.2,"+b8ff3c",18)
disk(0,.9,0,.2,.16,ST,14);oval(0,1.02,0,.11,.13,.11,"+ff3149",10)
box(0,.45,.37,.4,.26,.1,I,cut=.03);box(0,.45,.425,.32,.17,.02,"+ff5a2a")
for s in [-1,1]:bar((s*.12,.6,.36),(s*.2,.95,.06),.025,RD if s<0 else "+b8ff3c",6);oval(s*.23,1.06,-.04,.12,.14,.05,"4a3b78",10)
finish("PaintBomb")

bpy.ops.export_scene.gltf(filepath=str(root/'game/assets/city/Heist.glb'),export_format='GLB',export_yup=True,export_animations=False,**({'export_vertex_color':'ACTIVE'} if bpy.app.version>=(4,2,0) else {'export_colors':True}))
if sys.argv[-1].endswith('.png'):
    O=bpy.data.objects
    def put(n,x,y,z,rx=0,copy=False):
        o=O[n] if not copy else O[n].copy()
        if copy:bpy.context.collection.objects.link(o)
        o.location=(x,-z,y);o.rotation_euler=(rx,0,0)
    h=6.6
    put("MechHull",0,h,0);put("MechCore",0,h+2.7,-3.0)
    for i,s in enumerate([-1,1]):
        a=.35
        put("MechThigh",s*1.75,h,0,-a,i);put("MechJoint",s*1.75,h-3.2*cos(a),3.2*sin(a),0,i);put("MechShin",s*1.75,h-3.2*cos(a),3.2*sin(a),a*.86,i)
    put("MechClaw",-3.6,h+3.3,0,.35);put("MechBoom",3.6,h+3.3,0,-.5);put("MechBall",3.6,h+2.2,4.7)
    put("Vault",9.5,0,1);put("Racer",15,0,2);put("PaintBomb",18.4,0,3.5)
    world=bpy.data.worlds.new("w");bpy.context.scene.world=world;world.use_nodes=True
    world.node_tree.nodes["Background"].inputs[0].default_value=(.5,.6,.75,1)
    sun=O.new("s",bpy.data.lights.new("s",'SUN'));sun.data.energy=3;sun.rotation_euler=(.7,.3,.4);bpy.context.collection.objects.link(sun)
    cam=O.new("c",bpy.data.cameras.new("c"));bpy.context.collection.objects.link(cam);bpy.context.scene.camera=cam
    cam.location=(-5,-27,8);cam.data.lens=36
    cam.rotation_euler=(Vector((7,0,5.2))-cam.location).to_track_quat('-Z','Y').to_euler()
    s=bpy.context.scene;s.render.engine='CYCLES';s.cycles.samples=12;s.cycles.use_denoising=False
    s.render.resolution_x=1300;s.render.resolution_y=700;s.render.filepath=sys.argv[-1];bpy.ops.render.render(write_still=True)
