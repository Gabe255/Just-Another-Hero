"""Westbrook street and rooftops. Run blender -b -t 3 -P blender/environment/build_kit.py.
Authoring coordinates use metres, Y up and +Z facing the viewer.
Separate named objects are reusable kit parts, with one vertex-colour material.
"""
from pathlib import Path
from mathutils import Vector, Matrix
from math import sin, cos, tau, pi
import bpy, bmesh, random
root=Path(__file__).resolve().parents[2]
bpy.ops.wm.read_factory_settings(use_empty=True)
bpy.context.preferences.filepaths.save_version=0
mat=bpy.data.materials.new("Westbrook / printed enamel")
mat.use_nodes=True
node=mat.node_tree.nodes.new('ShaderNodeVertexColor')
node.layer_name="Color"
mat.node_tree.links.new(node.outputs[0],mat.node_tree.nodes.get("Principled BSDF").inputs['Base Color'])
I="13203a"; K="0c162c"; S="425373"; M="8ba3b8"; C="fff1cf"; G="ffb744"; W="bd6340"; D="5a3232"; B="297ca1"; R="e94451"
# Alpha stores a shading class (solid, illuminated, car paint, glass).
def color(code):
    s=code.lstrip('+*~')
    return [((i/255+.055)/1.055)**2.4 for i in bytes.fromhex(s)]+[{'+':.25,'*':.5,'~':.75}.get(code[0],1.)]
def start():
    global verts,faces,tints
    verts=[];faces=[];tints=[]
def poly(v,f,c):
    n=len(verts)
    verts.extend((x,-z,y) for x,y,z in v)
    faces.extend(tuple(i+n for i in face) for face in f)
    tints.extend([color(c)]*len(v))
def loft(rings,c):
    n=len(rings[0]);v=sum(rings,[])
    f=[list(range(n)),list(reversed(range(len(v)-n,len(v))))]
    for a in range(len(v)-n):
        b=a-a%n+(a+1)%n
        f.append([a,b,b+n,a+n])
    poly(v,f,c)
def bar(p,q,r,c,n=8,r2=None):
    p,q=Vector(p),Vector(q)
    a=(q-p).normalized()
    u=a.orthogonal().normalized()
    w=a.cross(u)
    loft([[v+d*(cos(j*tau/n)*u+sin(j*tau/n)*w) for j in range(n)] for v,d in [(p,r),(q,r if r2 is None else r2)]],c)
def box(x,y,z,a,b,d,c,tilt=0,cut=0,yaw=0):
    f=Matrix.Rotation(tilt,3,'Z') @ Matrix.Rotation(yaw,3,'Y')
    a/=2;b/=2;d/=2
    pairs=[(-a,-d),(a,-d),(a,d),(-a,d)]
    if cut:
        pairs=[(-a,-d+cut),(-a+cut,-d),(a-cut,-d),(a,-d+cut),(a,d-cut),(a-cut,d),(-a+cut,d),(-a,d-cut)]
    loft([[Vector((x,y,z))+f@Vector((i,h,k)) for i,k in pairs] for h in [-b,b]],c)
def disk(x,y,z,r,h,c,n=14,r2=None):
    bar((x,y-h/2,z),(x,y+h/2,z),r,c,n,r2)
def oval(x,y,z,a,b,d,c,n=9):
    loft([[(x+cos(tau*j/n)*a*cos(t),y+b*sin(t),z+sin(tau*j/n)*d*cos(t)) for j in range(n)] for t in [-1.44,-.63,.1,.82,1.44]],c)
def finish(name):
    m=bpy.data.meshes.new(name)
    m.from_pydata(verts,[],faces)
    m.materials.append(mat)
    col=m.color_attributes.new('Color','FLOAT_COLOR','POINT')
    for a,b in zip(col.data,tints):a.color=b
    bm=bmesh.new();bm.from_mesh(m)
    bmesh.ops.recalc_face_normals(bm,faces=list(bm.faces))
    assert all(e.is_manifold for e in bm.edges)
    bm.to_mesh(m);bm.free();m.update()
    # glTF can omit vertex alpha for an opaque material. Carry the class on U instead.
    uv=m.uv_layers.new(name='Finish')
    for loop in m.loops:uv.data[loop.index].uv=(tints[loop.vertex_index][3],.5)
    o=bpy.data.objects.new(name,m)
    bpy.context.collection.objects.link(o)
    print('KIT',name,sum(len(f.vertices)-2 for f in m.polygons))

# Compact cab and long-roof service wagon. Axle centres match the existing traffic path.
for taxi in [True,False]:
    start()
    paint="*ffbc27"
    def shell(rows,c):
        rings=[]
        for y,w,back,front,k in rows:
            rings.append([(x,y,z) for x,z in [(-w,back+k),(-w+k,back),(w-k,back),(w,back+k),(w,front-k),(w-k,front),(-w+k,front),(-w,front-k)]])
        loft(rings,c)
    shell([(.16,.79,-1.86,1.87,.2),(.3,.93,-1.95,1.98,.18),(.51,.948,-1.93,1.98,.15)],I)
    shell([(.37,.92,-1.91,1.96,.17),(.66,.956,-1.94,1.98,.22),(.86,.9,-1.91,1.79,.18),(.95,.88,-1.83,1.26,.2)],paint)
    back=-1.17 if taxi else -1.64
    shell([(.92,.866,back-.14,1.2,.19),(1.02,.84,back-.1,1.13,.19),(1.48,.695,back+.26,.5,.17)],"~1d385c")
    shell([(1.445,.72,back+.22,.54,.18),(1.51,.712,back+.28,.46,.16),(1.55,.596,back+.37,.38,.15)],paint)
    box(0,.57,1.981,.94,.24,.028,K,cut=.012)
    for h in [.49,.57,.65]:box(0,h,2,.88,.024,.02,M)
    for e in [-1,1]:
        box(0,.36,1.982*e,1.48,.058,.07,M)
        box(0,.49,2.015*e,.33,.12,.015,C)
        for s in [-1,1]:
            x=s*.94
            box(s*.645,.71,1.956*e,.31,.144,.11,I,cut=.04)
            box(s*.645,.71,2.017*e,.259,.092,.015,"+fff2bd" if e>0 else "+ff3149")
            z=e*1.23
            for w,r,c in [(.935,.348,K),(.982,.244,M),(.996,.18,S),(1.005,.077,C)]:
                bar((s*(w-.115),.347,z),(s*w,.347,z),r,c,14)
            for j in range(5):
                t=tau*j/5
                box(s*1.008,.347+.109*cos(t),z+.109*sin(t),.022,.074,.069,M)
            box(s*.951,.62,e*.38,.016,.044,.8,I if taxi else S)
            box(s*.927,.843,e*.49,.037,.042,.18,C)
            if taxi:
                for j in range(5):
                    box(s*.96,.69-.065*(j%2),.088*e*(j+.45),.012,.065,.083,I)
        bar((.855*e,.98,.88),(1.062*e,1.045,.88),.052,I)
        box(1.05*e,1.055,.88,.2,.115,.175,paint,cut=.05)
        for zz in [-.55,.063]:
            bar((e*.846,.93,zz),(e*.703,1.47,zz),.045,I,6)
        for z0,z1 in [(back-.09,back+.3),(1.125,.481)]:
            bar((e*.727,.977,z0),(e*.583,1.48,z1),.045,paint,6)
        if not taxi:bar((e*.49,1.56,back+.42),(e*.49,1.56,.22),.04,I)
    if taxi:
        box(0,1.6,-.04,.69,.164,.255,I,cut=.045)
        box(0,1.624,-.04,.62,.111,.264,"+ffe3a1")
        for x in [-.22,-.11,0,.11,.22]:box(x,1.62,-.04,.062,.072,.27,K)
    finish("Cab" if taxi else "Wagon")

start()
for j in range(4):
    a=pi/4+pi*j/2
    x=1.18*cos(a);z=1.18*sin(a)
    bar((x,0,z),(x,2.25,z),.11,I,6)
    bar((x,.32,z),(1.18*cos(a+pi/2),2.1,1.18*sin(a+pi/2)),.053,S,5)
    box(x,.09,z,.41,.18,.41,M)
disk(0,2.32,0,1.29,.24,D,20)
for i in range(28):
    t=tau*i/28
    box(1.308*sin(t),3.66,1.308*cos(t),.287,2.56,.077,[W,"d4894d","96512f","ae5f3d"][i%4],yaw=t)
disk(0,3.66,0,1.28,2.56,D,28)
for y in [2.55,2.83,3.65,4.5,4.83]:disk(0,y,0,1.364,.075,I,28)
disk(0,4.99,0,1.53,.15,I,24)
disk(0,5.49,0,1.48,.86,"48838b",24,.11)
disk(0,5.96,0,.19,.16,I,10)
for x in [-.25,.25]:bar((x,.4,1.46),(x,5.11,1.46),.032,I)
for j in range(14):bar((-.25,.52+j*.34,1.46),(.25,.52+j*.34,1.46),.028,M,6)
finish('Tank')

start()
box(0,.12,0,1.44,.24,1.04,I,cut=.08)
box(0,.49,0,1.62,.72,1.22,M,cut=.064)
box(0,.86,0,1.67,.095,1.27,C,cut=.06)
for x in [-.384,.384]:
    disk(x,.92,0,.335,.04,I,18)
    disk(x,.969,0,.062,.06,M,8)
    for j in range(6):
        t=j*pi/3
        box(x+.162*cos(t),.95,.162*sin(t),.255,.024,.085,S,yaw=-t-.26)
    for j in range(5):box(x,.986,(j-2)*.1,.55,.016,.014,"7490aa")
for e in [-1,1]:
    box(0,.51,.617*e,1.32,.53,.019,I)
    for j in range(6):box(0,.31+j*.077,.64*e,1.3,.024,.066,S)
    box(.812*e,.6,0,.035,.23,.34,G)
finish("Chiller")

start()
disk(0,.08,0,.36,.16,S)
disk(0,.41,0,.227,.55,M)
disk(0,.56,0,.278,.065,I)
for i in range(4):disk(0,.72+i*.1,0,.36,.089,S,14,.235)
disk(0,1.1,0,.394,.125,M,14,.12)
finish("Vent")

start()
for i in range(5):box(0,.443,-.226+.112*i,1.9,.077,.095,"ba5c34" if i%2 else "d58843")
for i in range(3):box(0,.61+i*.134,-.251-i*.02,1.9,.112,.055,W)
for s in [-.78,.78]:
    for e in [-1,1]:bar((s,.035,e*.234),(s,.405,e*.14),.056,I,6)
    box(s,.385,0,.102,.082,.593,I)
    bar((s,.32,-.22),(s,.96,-.33),.045,I,6)
    bar((s,.67,-.26),(s,.67,.206),.04,I)
    bar((s,.67,.206),(s,.427,.206),.04,I)
finish("Bench")

start()
disk(0,.51,0,.293,.88,"204553",12,.347)
for j in range(12):
    t=tau*j/12
    bar((.302*sin(t),.1,.302*cos(t)),(.35*sin(t),.94,.35*cos(t)),.023,"508582",5)
for y in [.09,.91,1.06]:disk(0,y,0,.36,.079,I)
disk(0,1,0,.34,.11,"328078")
disk(0,1.1,0,.216,.014,K)
finish("Bin")

start()
for x in [-.95,.95]:
    bar((x,0,0),(x,1.8,0),.043,I)
    disk(x,.18,0,.112,.35,S)
    disk(x,1.75,0,.135,.15,"+ffbd32")
for k in range(3):
    box(0,.51+k*.34,0,2.16,.29,.106,C)
    for j in range(-3,4):box(j*.29,.51+k*.34,0,.148,.3,.113,"f56631",-.43)
finish("Barrier")

# A stylised crown with bent wood, a stippled silhouette and amber new leaves.
start()
rand=random.Random(141)
bar((0,0,0),(.12,2.65,.06),.177,"503135",8,.107)
for j in range(9):
    t=j*2.4
    x=1.09*cos(t);z=1.09*sin(t)
    bar((.08,1.62+j*.13,0),(x,3.06+j*.11,z),.085,D,6,.032)
    for k in range(3):
        y=2.94+j*.134+k*.37
        xx=x*(1-.32*k);zz=z*(1-.32*k)
        a=rand.uniform(.68,1.03)
        oval(xx,y,zz,a,a*.76,a*.88,["104b50","12705a","399449","75b944","abd94e"][min(4,(j+2*k)//3)],6)
for j in range(66):
    t=j*2.4
    y=rand.uniform(-.93,1)
    rad=1.84*(1-y*y)**.5
    x=rad*cos(t);z=rad*sin(t)
    box(x,3.84+y*1.41,z,.18,.069,.14,"9ad94b" if y>0 else "47a349",t,yaw=t)
finish("Linden")

# Shop-window dressing. Set the rear wall at the original plane.
for shop in ['Bakery','Vinyl','Grocer','Diner','Books','Arcade','Gear']:
    start()
    box(0,1.13,.035,3.42,2.22,.05,"1d233c")
    for j in range(10):
        box(-1.51+.333*j,1.32,.075,.309,1.67,.05,"623a3d" if shop in ['Bakery','Books','Diner'] else "263852")
    for e in [-1,1]:
        box(e*1.714,1.25,.24,.083,2.38,.44,I)
        box(e*1.706,1.25,.472,.04,2.38,.03,G)
        bar((e*.82,2.28,.329),(e*.82,1.97,.329),.016,I)
        disk(e*.82,1.91,.329,.192,.133,"fb7939",10,.075)
        disk(e*.82,1.827,.329,.167,.037,"+fff4b4",10)
    box(0,.19,.29,3.45,.38,.52,I)
    box(0,.398,.29,3.45,.044,.56,G)
    box(0,2.26,.29,3.46,.07,.55,"+ffe497")
    for j in range(2):
        y=.46+j*.594
        box(0,y,.312,3.42,.067,.47,W)
        if shop=='Vinyl':
            for k in range(6):
                x=-1.367+k*.55
                box(x,y+.293,.255,.504,.517,.06,[R,B,G,"73ccbb"][k%4])
                bar((x,y+.29,.292),(x,y+.29,.34),.205,K,15)
                bar((x,y+.29,.34),(x,y+.29,.36),.076,C)
        elif shop=='Books':
            for k in range(23):
                h=rand.uniform(.28,.51)
                box(-1.54+k*.14,y+.035+h/2,.34,.122,h,.26,rand.choice([R,B,W,M,C,G]))
        elif shop=='Grocer':
            for k in range(5):
                x=-1.32+k*.66
                box(x,y+.13,.34,.62,.18,.358,W)
                for i in range(3):oval(x+(i-1)*.18,y+.287,.32,.108,.11,.116,[R,"a8d944","ff7a24",G,"7bb047"][(k+j)%5],6)
        elif shop in ['Bakery','Diner']:
            for k in range(8):
                x=-1.43+k*.408
                if j==1:
                    disk(x,y+.192,.292,.097,.317,[B,C,R,"20b9ab"][k%4],8,.13)
                    disk(x,y+.36,.292,.136,.035,C,10)
                else:
                    disk(x,y+.086,.29,.184,.06,C)
                    oval(x,y+.196,.29,.154,.096,.143,"dc843c",7)
                    oval(x-.04,y+.237,.307,.021,.067,.126,C,6)
        elif shop=='Arcade':
            if j:continue
            for k in range(3):
                x=(k-1)*1.04
                box(x,1.16,.27,.77,1.36,.32,[R,B,"8254cc"][k])
                box(x,1.363,.46,.667,.57,.08,K)
                box(x,1.377,.515,.58,.47,.04,"+32c0db")
                box(x,1,.51,.745,.133,.19,I)
                disk(x-.22,1.11,.542,.045,.107,R)
        else:
            for k in range(5):
                x=-1.31+k*.65
                box(x,y+.217,.285,.32,.307,.25,[G,R,M,B,C][k],cut=.04)
                box(x,y+.136,.298,.47,.14,.28,C,cut=.06)
                box(x,y+.324,.41,.185,.041,.058,I)
    finish(shop)

# A swept coastal fan palm with a layered crown. Thin folded fronds are closed wedges.
start()
for j in range(13):
    bar((j*j*.002,j*.349,0),((j+1)**2*.002,(j+1)*.349+.023,0),.196-j*.004,[D,W,"a65f38"][j%3],8,.167-j*.004)
for j in range(14):
    t=j*2.4
    axis=Vector((cos(t),0,sin(t)))
    side=Vector((-sin(t),0,cos(t)))
    up=Vector((0,1,0))
    rings=[]
    for k,w in enumerate([.028,.27,.345,.244,.008]):
        p=Vector((.34,4.47,0))+axis*(k*(.62 if j<8 else .445))+up*(sin(k*.8)*.68+k*(.23 if j>=8 else -.19))
        rings.append([p-side*w,p+up*.09,p+side*w,p-up*.039])
    loft(rings,["227359","349e5b","6bb741","348340"][j%4])
for j in [-1,0,1]:oval(.3+.22*j,4.29,.16,.139,.205,.16,D,6)
finish("Palm")

# Cafe blade facing the two approaches, with a cutout cup, saucer and curls of steam.
start()
bar((0,0,-.11),(0,0,.11),.86,I,28)
for e in [-1,1]:
    bar((0,0,e*.11),(0,0,e*.14),.785,"+ffaf30",28)
    bar((0,0,e*.14),(0,0,e*.15),.72,"194450",28)
    box(-.061,-.116,e*.17,.687,.397,.054,"+fff5d1",cut=.024)
    box(-.061,-.382,e*.17,.89,.065,.061,"+fff5d1")
    for k in range(9):
        a=k*pi/9-pi/2
        b=a+pi/9
        bar((.28+.18*cos(a),-.091+.146*sin(a),e*.175),(.28+.18*cos(b),-.091+.146*sin(b),e*.175),.034,"+fff5d1",6)
    for x in [-.24,-.035,.17]:
        for k in range(5):
            bar((x+.039*sin(k*1.3),.173+.064*k,e*.17),(x+.039*sin((k+1)*1.3),.237+.064*k,e*.17),.024,"+fff5d1",6)
finish("Cup")

bpy.ops.wm.save_as_mainfile(filepath=str(root/'blender/environment/Borough.blend'),compress=True)
bpy.ops.export_scene.gltf(filepath=str(root/'game/assets/city/Borough.glb'),export_format='GLB',export_yup=True,export_animations=False,export_vertex_color='ACTIVE')
