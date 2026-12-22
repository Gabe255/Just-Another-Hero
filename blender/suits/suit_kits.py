"""Whole new suits worn over the locked hero bodies. The hero files are only read, never written.
Run blender -b -t 3 -P blender/suits/suit_kits.py -- [preview folder]
Each kit exports the hero skeleton plus the new parts, so the game hangs them on the body it already has.
"""
import bpy,bmesh,sys
from math import *
from pathlib import Path
from mathutils import Vector,Matrix,kdtree
from mathutils.bvhtree import BVHTree
ROOT=Path(__file__).resolve().parents[2]
HEROES=ROOT/'game/assets/heroes'
V=Vector

def rgb(h):return [((int(h[i:i+2],16)/255+.055)/1.055)**2.4 if int(h[i:i+2],16)>10 else int(h[i:i+2],16)/255/12.92 for i in (0,2,4)]+[1]
def mat(name,color):
    m=bpy.data.materials.get('Kit'+name)
    if m:return m
    m=bpy.data.materials.new('Kit'+name)
    m.use_nodes=True
    b=m.node_tree.nodes['Principled BSDF']
    b.inputs['Base Color'].default_value=rgb(color)
    b.inputs['Roughness'].default_value=.7
    if name.endswith('_Energy'):
        b.inputs['Emission Color' if 'Emission Color' in b.inputs else 'Emission'].default_value=rgb(color)
        b.inputs['Emission Strength'].default_value=1
    return m

def begin(hero):
    global body,arm,tree,near,parts,names
    bpy.ops.wm.read_factory_settings(use_empty=True)
    bpy.ops.import_scene.gltf(filepath=str(HEROES/(hero+'.glb')))
    body=next(o for o in bpy.data.objects if 'Skin' in o.name)
    arm=next(o for o in bpy.data.objects if o.type=='ARMATURE')
    for o in [o for o in bpy.data.objects if o.name.startswith('Icosphere')]:bpy.data.objects.remove(o)
    arm.animation_data_clear()
    for b in arm.pose.bones:b.matrix_basis=Matrix()
    names={g.index:g.name for g in body.vertex_groups}
    near=[]
    for v in body.data.vertices:
        w=sorted(((g.weight,names[g.group]) for g in v.groups if g.weight>.02),reverse=True)[:4]
        near.append((v.co.copy(),w))
    parts=[]
def tree_of(test):
    ids=[i for i,(co,w) in enumerate(near) if w and test(w[0][1],co)]
    t=kdtree.KDTree(len(ids))
    for i in ids:t.insert(near[i][0],i)
    t.balance()
    return t

def add(name,verts,faces,material,smooth=True,mats=None):
    me=bpy.data.meshes.new(name)
    me.from_pydata([tuple(v) for v in verts],[],faces)
    o=bpy.data.objects.new(name,me)
    bpy.context.collection.objects.link(o)
    me.materials.append(material)
    for p in me.polygons:p.use_smooth=smooth
    bm=bmesh.new();bm.from_mesh(me);bmesh.ops.recalc_face_normals(bm,faces=bm.faces);bm.to_mesh(me);bm.free()
    parts.append(o)
    return o
def modify(o,kind,**k):
    m=o.modifiers.new(kind,kind)
    for a,b in k.items():setattr(m,a,b)
    bpy.context.view_layer.objects.active=o
    for q in bpy.context.selected_objects:q.select_set(False)
    o.select_set(True)
    bpy.ops.object.modifier_apply(modifier=m.name)
def weigh(o,fn):
    for i,v in enumerate(o.data.vertices):
        w=fn(v.co)
        t=sum(w.values()) or 1
        for bone,x in w.items():
            if x/t<.01:continue
            g=o.vertex_groups.get(bone) or o.vertex_groups.new(name=bone)
            g.add([i],x/t,'REPLACE')
def rigid(o,bone):weigh(o,lambda c:{bone:1})
def follow(t,k=6):
    def fn(c):
        out={}
        for co,i,d in t.find_n(c,k):
            for x,b in near[i][1]:out[b]=out.get(b,0)+x/(d+.004)
        return out
    return fn

def tube(name,pts,r,material,closed=False,sides=6):
    vs=[];fs=[];n=len(pts)
    for i,p in enumerate(pts):
        a=pts[(i-1)%n] if closed or i else p
        b=pts[(i+1)%n] if closed or i<n-1 else p
        d=(b-a).normalized()
        u=d.cross(V((0,0,1)) if abs(d.z)<.9 else V((0,1,0))).normalized();w=d.cross(u)
        for k in range(sides):vs.append(p+(u*cos(tau*k/sides)+w*sin(tau*k/sides))*r)
    for i in range(n if closed else n-1):
        for k in range(sides):
            j=(i+1)%n
            fs.append((i*sides+k,i*sides+(k+1)%sides,j*sides+(k+1)%sides,j*sides+k))
    if not closed:fs+=[tuple(range(sides))[::-1],tuple((n-1)*sides+k for k in range(sides))]
    return add(name,vs,fs,material)
def grid(name,rows,material,wrap=False):
    n=len(rows[0]);fs=[]
    for i in range(len(rows)-1):
        for k in range(n if wrap else n-1):fs.append((i*n+k,i*n+(k+1)%n,(i+1)*n+(k+1)%n,(i+1)*n+k))
    return add(name,[p for r in rows for p in r],fs,material)

# Cloth that already fits: melt the body into one soft surface, puff it out, keep the part the garment covers.
def garment(name,test,puff,material,faces):
    bm=bmesh.new();bm.from_mesh(body.data);bm.verts.ensure_lookup_table()
    bmesh.ops.delete(bm,geom=[v for v in bm.verts if not (near[v.index][1] and test(near[v.index][1][0][1],v.co))],context='VERTS')
    me=bpy.data.meshes.new(name);bm.to_mesh(me);bm.free()
    o=bpy.data.objects.new(name,me);bpy.context.collection.objects.link(o)
    me.materials.clear();me.materials.append(material)
    modify(o,'SOLIDIFY',thickness=.02,offset=0)
    modify(o,'REMESH',mode='VOXEL',voxel_size=.011)
    modify(o,'SMOOTH',factor=.5,iterations=7)
    modify(o,'DISPLACE',strength=puff,mid_level=0)
    modify(o,'SMOOTH',factor=.5,iterations=2)
    modify(o,'DECIMATE',ratio=min(1,faces/max(1,len(o.data.polygons)*2)))
    for p in o.data.polygons:p.use_smooth=True
    parts.append(o)
    return o
def cut(o,test):
    bm=bmesh.new();bm.from_mesh(o.data)
    bmesh.ops.delete(bm,geom=[f for f in bm.faces if test(f.calc_center_median())],context='FACES')
    bm.to_mesh(o.data);bm.free()
def slice_at(o,co,no): # cut on a clean line and drop what is beyond it
    bm=bmesh.new();bm.from_mesh(o.data)
    bmesh.ops.bisect_plane(bm,geom=bm.verts[:]+bm.edges[:]+bm.faces[:],plane_co=co,plane_no=no,clear_outer=True)
    bm.to_mesh(o.data);bm.free()
def surface(o):
    bm=bmesh.new();bm.from_mesh(o.data);t=BVHTree.FromBMesh(bm);bm.free();return t

def finish(name,extra=()):
    for o in parts:
        o.parent=arm
        m=o.modifiers.new('Armature','ARMATURE');m.object=arm
    for q in bpy.context.selected_objects:q.select_set(False)
    for o in parts:o.select_set(True)
    bpy.context.view_layer.objects.active=parts[0]
    bpy.ops.object.join()
    kit=bpy.context.view_layer.objects.active
    kit.name=name
    kit.data.name=name
    arm.select_set(True)
    out=HEROES/'suits'/(name+'.glb')
    out.parent.mkdir(exist_ok=True)
    bpy.ops.export_scene.gltf(filepath=str(out),export_format='GLB',use_selection=True,export_animations=False,export_yup=True)
    print('KIT',name,len(kit.data.polygons),'faces',out.stat().st_size//1024,'KB')
    if '--' in sys.argv:preview(name,sys.argv[-1])
def preview(name,folder):
    s=bpy.context.scene
    s.render.engine='BLENDER_WORKBENCH'
    s.display.shading.light='STUDIO';s.display.shading.color_type='MATERIAL';s.display.shading.show_cavity=True;s.display.shading.show_object_outline=True
    for m in bpy.data.materials:
        b=m.node_tree and m.node_tree.nodes.get('Principled BSDF')
        if b:
            c=list(b.inputs['Base Color'].default_value)
            m.diffuse_color=[min(1,x*1.6+.03) for x in c[:3]]+[1]
    s.render.resolution_x=s.render.resolution_y=640
    cam=bpy.data.objects.new('cam',bpy.data.cameras.new('cam'));s.collection.objects.link(cam);s.camera=cam
    cam.data.type='ORTHO';cam.data.ortho_scale=2.05
    for i,a in enumerate([0,35,90,150,180]):
        a=radians(a)
        cam.location=(sin(a)*4,-cos(a)*4,1.15);cam.rotation_euler=(V((0,0,.96))-cam.location).to_track_quat('-Z','Y').to_euler()
        s.render.filepath=f'{folder}/{name}_{i}.png'
        bpy.ops.render.render(write_still=True)

CORE=['Hips','Spine','Spine1','Spine2','Neck','Shoulder.L','Shoulder.R']
ARMS=['UpperArm.L','UpperArm.R','ForeArm.L','ForeArm.R']

# ---------- Storm Coat: hooded long coat, yellow lightning ----------
begin('PoweredHuman')
COAT=mat('Coat_Fabric','2a3a55');LINING=mat('Lining_Fabric','121826');PANEL=mat('Panel_Fabric','3d5378')
BOLT=mat('Bolt_Energy','ffd84a');CLASP=mat('Clasp_Metal','c9d2e6')
fit=tree_of(lambda b,c:b in CORE+ARMS+['UpLeg.L','UpLeg.R'])
coat=garment('Coat',lambda b,c:(b in CORE or b in ARMS) and c.z>.9 and c.z<1.58 or (b.startswith('Hand') and c.z>.95),.005,COAT,6400)
slice_at(coat,(0,0,1.0),(0,0,-1))
slice_at(coat,(0,0,1.56),(0,0,1))
gap=lambda z:.035+max(0,z-1.12)*.17 # the open front, wider toward the collar
bm=bmesh.new();bm.from_mesh(coat.data)
for s in [-1,1]: # score the lapel line first so the edge is clean
    bmesh.ops.bisect_plane(bm,geom=bm.verts[:]+bm.edges[:]+bm.faces[:],plane_co=(s*gap(1.12),0,1.12),plane_no=V((1,0,-s*.17)).normalized())
bm.to_mesh(coat.data);bm.free()
cut(coat,lambda c:c.y<.0 and abs(c.x)<gap(c.z))
cut(coat,lambda c:abs(c.x)<.075 and abs(c.y)<.075 and c.z>1.5) # neck hole
modify(coat,'SOLIDIFY',thickness=.011,offset=1)
weigh(coat,follow(fit))
hull=surface(coat)
bm=bmesh.new();bm.from_mesh(body.data);bm.verts.ensure_lookup_table()
bmesh.ops.delete(bm,geom=[v for v in bm.verts if not (near[v.index][1] and near[v.index][1][0][1] in ['Hips','Spine','UpLeg.L','UpLeg.R','Leg.L','Leg.R'])],context='VERTS')
legs=BVHTree.FromBMesh(bm);bm.free()
def clear_of_legs(p,room=.016): # push cloth outside pockets, straps and knees
    d=V((p.x,p.y,0)).normalized();far=legs.ray_cast(V((0,0,p.z))+d*.7,-d)[0]
    if far and V((far.x,far.y)).length+room>V((p.x,p.y)).length:p=V((far.x,far.y,p.z))+d*room
    return p
def onto(p,d,lift=.007):
    hit=hull.ray_cast(p-d*.6,d)
    return hit[0]-d*lift if hit[0] else p

# Tails: three hanging panels, split up the back and open at the front.
def tail_w(c):
    down=max(0,min(1,(.98-c.z)/.42));leg=down*down*(3-2*down)*.72
    side=max(0,min(1,.5+c.x/.22))
    return {'Hips':1-leg,'UpLeg.L':leg*side,'UpLeg.R':leg*(1-side)}
def hang(a0,a1,length,name):
    rows=[]
    for i in range(12):
        t=i/11;z=1.035-t*length
        flare=t**.8
        rx=.180+.16*flare;ry=.150+.135*flare
        row=[]
        for k in range(13):
            u=k/12;a=a0+(a1-a0)*u
            fold=1+.045*flare*sin(a*7+1.2)
            row.append(clear_of_legs(V((sin(a)*rx*fold,-cos(a)*ry*fold+.012*flare,z-.05*flare*sin(pi*u)))))
        rows.append(row)
    for _ in range(3): # let pushed cloth fall straight from the widest point above it
        rows=[[p if i in(0,11) or k in(0,12) else p*.4+(rows[i-1][k]+rows[i+1][k]+rows[i][k-1]+rows[i][k+1])*.15 for k,p in enumerate(q)] for i,q in enumerate(rows)]
    rows=[[clear_of_legs(p,.020) for p in q] for q in rows]
    o=grid(name,rows,COAT)
    modify(o,'SOLIDIFY',thickness=.012,offset=0)
    weigh(o,tail_w)
    edge=[r[0] for r in rows]+rows[-1][1:]+[r[-1] for r in reversed(rows[:-1])]
    t=tube(name+'Trim',edge,.0062,BOLT);weigh(t,tail_w)
hang(radians(20),radians(174),.60,'TailL')
hang(radians(-20),radians(-174),.60,'TailR')

# Lapels: folded-back lighter cloth following the open edge.
for s in [-1,1]:
    rows=[]
    for i in range(12):
        z=1.06+i*.043;x=gap(z)
        wide=.016+.075*max(0,sin(max(0,(i-1.5)/10)*pi))**.8
        rows.append([onto(V((s*(x+wide*u),0,z+.012*u)),V((0,1,0)),.006+.012*sin(pi*u)) for u in [0,.35,.7,1]])
    o=grid('Lapel',rows,PANEL);modify(o,'SOLIDIFY',thickness=.008,offset=0);weigh(o,follow(fit))
    t=tube('LapelTrim',[r[-1] for r in rows],.005,BOLT);weigh(t,follow(fit))
for z in [1.075,1.135]: # clasps hold the coat at the waist
    pts=[onto(V((x,0,z)),V((0,1,0)),.012) for x in [-.075,-.05]]+[onto(V((x,0,z)),V((0,1,0)),.012) for x in [.05,.075]]
    y=min(p.y for p in pts)-.004
    t=tube('Clasp',[V((x,y,z)) for x in [-.08,-.03,.03,.08]],.011,CLASP,sides=8);weigh(t,follow(fit))

# Hood up: arches from the brow to the back of the head, then the gathered collar.
arches=[(-.142,.128,1.935,1.575),(-.150,.150,1.950,1.56),(-.11,.172,1.962,1.55),(-.03,.184,1.965,1.54),(.06,.182,1.950,1.53),(.13,.158,1.895,1.52),(.178,.112,1.80,1.515),(.196,.060,1.70,1.505),(.200,.028,1.62,1.50),(.200,.002,1.56,1.50)]
rows=[]
for j,(y,w,top,low) in enumerate(arches):
    row=[]
    for k in range(17):
        a=pi*k/16
        x=cos(a)*w*(1 if k not in (0,16) else .86)
        up=sin(a)**.72
        row.append(V((x,y+(.035*(1-up) if j<2 else 0)-(.028*(up**6) if j<2 else 0),low+(top-low)*up)))
    rows.append(row)
hood=grid('Hood',rows,COAT)
modify(hood,'SUBSURF',levels=1,render_levels=1)
modify(hood,'SOLIDIFY',thickness=.013,offset=-1)
def hood_w(c):
    h=max(0,min(1,(c.z-1.53)/.1))
    return {'Head':h,'Neck':(1-h)*.45,'Spine2':(1-h)*.55}
weigh(hood,hood_w)
rim=[r for r in rows[0]]
t=tube('HoodRim',[p+V((0,-.004,0)) for p in rim],.0075,BOLT);weigh(t,hood_w)
for r,(z,w,d) in enumerate([(1.535,.142,.118),(1.565,.126,.108)]): # soft rolls of cloth around the neck
    pts=[V((sin(a)*w,-cos(a)*d+.022,z+.012*cos(a)+.018*(a<pi*0))) for a in [tau*k/28 for k in range(28)]]
    pts=[p for p in pts if not (p.y<-.05 and abs(p.x)<.05)]
    pts=pts[len(pts)//2:]+pts[:len(pts)//2]
    pts.sort(key=lambda p:atan2(p.x,p.y-.022))
    o=tube('Roll',pts,.026-.004*r,PANEL if r else COAT,sides=8);weigh(o,lambda c:{'Spine2':.7,'Neck':.3})

# Shoulder capes and turned-back cuffs.
for s,side in [(1,'.L'),(-1,'.R')]:
    up,fo,ha=[arm.data.bones[b+side].head_local.copy() for b in ['UpperArm','ForeArm','Hand']]
    rows=[]
    for i in range(6):
        t=i/5;row=[]
        c=up.lerp(fo,t*.52)+V((0,0,.018*(1-t)))
        r=.062+.03*sin(t*pi*.62)+.012*t
        for k in range(11):
            a=radians(-62+k*24.5) if s>0 else radians(180+62-k*24.5)
            row.append(c+V((cos(a)*r*1.02,-sin(a-pi/2)*0+sin(a)*r*1.12*-1*(-1),0))+V((s*.004,0,.03*(1-t))))
        rows.append(row)
    d=(ha-fo).normalized();u=d.cross(V((0,1,0))).normalized();w=d.cross(u)
    ring=lambda t,r:[fo.lerp(ha,t)+(u*cos(tau*k/14)+w*sin(tau*k/14))*r for k in range(14)]
    cuff=grid('Cuff',[ring(.50,.056),ring(.52,.068),ring(.78,.074),ring(.80,.066),ring(.79,.05)],PANEL,True);rigid(cuff,'ForeArm'+side)
    for q in [.535,.77]:
        t=tube('CuffTrim',ring(q,.0745 if q>.6 else .0705),.005,BOLT,True);rigid(t,'ForeArm'+side)

# The bolt on the back.
for (l0,r0,z0),(l1,r1,z1) in [((.035,.095,1.49),(-.045,.030,1.325)),((-.010,.080,1.365),(-.064,-.058,1.13))]:
    rows=[]
    for i in range(9):
        t=i/8
        rows.append([onto(V((l0+(l1-l0)*t+(r0-l0+(r1-l1-r0+l0)*t)*u,0,z0+(z1-z0)*t)),V((0,-1,0)),.008) for u in [0,.25,.5,.75,1]])
    o=grid('BackBolt',rows,BOLT);modify(o,'SOLIDIFY',thickness=.006,offset=0);weigh(o,follow(fit))
# Waistband hides the seam and gives the coat a waist.
rows=[]
for z in [1.075,1.06,1.025,1.01]:
    row=[]
    for k in range(25):
        a=radians(22+316*k/24);d=V((sin(a),-cos(a),0))
        hit=hull.ray_cast(V((0,0,max(1.012,z)))+d*.32,-d)[0]
        q=hit if hit and V((hit.x,hit.y)).length<.24 else d*.19
        row.append(V((q.x,q.y,z))+d*(.012 if z in (1.06,1.025) else .004))
    rows.append(row)
o=grid('Waistband',rows,PANEL);modify(o,'SOLIDIFY',thickness=.008,offset=0);weigh(o,follow(fit))
finish('StormCoat')

# ---------- Bulwark: heavy blue and white plating ----------
begin('ArmoredHero')
BLUE=mat('Blue_Armor','2348a8');WHITE=mat('White_Armor','e9eefb');DARK=mat('Dark_Metal','232844');GLOW=mat('Glow_Energy','9fe8ff')
bone=lambda b:arm.data.bones[b].head_local.copy()
# A faceted slab: outline in its own plane, thick, with a chamfered raised face.
def plate(bone_name,at,outline,normal,up,thick,material,cham=.35,bulge=0.0):
    n=V(normal).normalized();s=V(up).cross(n).normalized();u=n.cross(s)
    at=V(at);k=len(outline)
    cx=sum(p[0] for p in outline)/k;cy=sum(p[1] for p in outline)/k
    reach=max(hypot(p[0]-cx,p[1]-cy) for p in outline)
    inset=min(.45,thick*cham/reach*1.6)
    vs=[]
    for lift,shrink in [(-.012,0),(thick*.55,0),(thick,inset)]:
        for x,y in outline:
            x=x+(cx-x)*shrink;y=y+(cy-y)*shrink
            sag=-bulge*((x-cx)/reach)**2*reach
            vs.append(at+s*x+u*y+n*(lift+sag))
    fs=[tuple(range(k))[::-1],tuple(2*k+i for i in range(k))]
    for r in range(2):
        for i in range(k):fs.append((r*k+i,r*k+(i+1)%k,(r+1)*k+(i+1)%k,(r+1)*k+i))
    o=add('Plate',vs,fs,material,False);rigid(o,bone_name);return o
# A chunky sleeve of plates around a limb: list of (along 0..1, radius, squash)
def sleeve(bone_name,a,b,rows,material,sides=8,twist=.5,forward=0.0):
    a=V(a);b=V(b);d=(b-a).normalized();u=d.cross(V((0,1,0))).normalized();w=d.cross(u)
    out=[]
    for t,r,q in rows:
        c=a.lerp(b,t)
        out.append([c+u*cos(tau*(k+twist)/sides)*r+w*sin(tau*(k+twist)/sides)*r*q+V((0,-forward,0)) for k in range(sides)])
    o=grid('Sleeve',out,material,True)
    for p in o.data.polygons:p.use_smooth=False
    modify(o,'SOLIDIFY',thickness=.014,offset=-1);rigid(o,bone_name);return o
mirror=lambda pts,s:[(x*s,y) for x,y in (pts if s>0 else pts[::-1])]

for s,side in [(1,'.L'),(-1,'.R')]:
    # chest: two big pecs meeting at the core, ribs under them, collar rising behind the jaw
    plate('Spine2',(s*.012,-.124,1.40),mirror([(.004,-.085),(.095,-.105),(.170,-.045),(.185,.055),(.105,.110),(.004,.080)],-s),(s*.22,-1,.12),(0,0,1),.058,BLUE,.5)
    plate('Spine2',(s*.06,-.170,1.375),mirror([(.02,-.045),(.075,-.045),(.095,.01),(.075,.03),(.03,.0)],-s),(s*.22,-1,.12),(0,0,1),.020,WHITE)
    plate('Spine1',(s*.012,-.118,1.265),mirror([(.012,-.035),(.095,-.022),(.135,.035),(.018,.042)],-s),(s*.35,-1,-.05),(0,0,1),.034,WHITE)
    plate('Spine',(s*.012,-.112,1.17),mirror([(.012,-.032),(.075,-.022),(.115,.03),(.014,.04)],-s),(s*.35,-1,-.1),(0,0,1),.03,BLUE)
    plate('Spine2',(s*.115,-.03,1.555),mirror([(-.085,-.035),(.075,-.04),(.06,.045),(-.05,.075)],1),(s*1,-.25,.25),(0,0,1),.022,WHITE)
    plate('Spine2',(s*.10,-.075,1.545),mirror([(-.055,-.03),(.05,-.03),(.045,.03),(-.05,.045)],s),(s*.7,-1,.35),(0,0,1),.02,BLUE)
    # sides of the body, upper arms, helmet cheeks
    plate('Spine1',(s*.135,-.02,1.27),mirror([(-.075,-.075),(.07,-.06),(.085,.07),(-.07,.085)],1),(s,-.35,0),(0,0,1),.03,BLUE)
    plate('Spine',(s*.125,-.015,1.145),[(-.07,-.04),(.07,-.04),(.08,.04),(-.08,.04)],(s,-.3,0),(0,0,1),.026,WHITE)
    sleeve('UpperArm'+side,bone('UpperArm'+side),bone('ForeArm'+side),[(.44,.066,1),(.48,.078,1),(.82,.072,1),(.88,.062,1)],WHITE)
    plate('Helmet',(s*.098,-.055,1.645),mirror([(-.045,-.055),(.03,-.035),(.045,.035),(-.03,.05)],s),(s,-.45,-.1),(0,0,1),.022,BLUE)
    plate('Helmet',(s*.112,.03,1.72),mirror([(-.04,-.035),(.05,-.03),(.085,.045),(-.02,.03)],-s),(s,.05,.1),(0,0,1),.022,WHITE)
    # back: twin exhausts below the wings
    plate('Spine1',(s*.075,.13,1.24),mirror([(-.05,-.10),(.045,-.085),(.055,.06),(-.045,.075)],1),(s*.2,1,0),(0,0,1),.055,BLUE)
    for j in range(3):plate('Spine1',(s*.082,.193,1.19+j*.036),[(-.028,-.008),(.028,-.008),(.028,.008),(-.028,.008)],(s*.2,1,0),(0,0,1),.006,GLOW)
    plate('Spine2',(s*.14,.10,1.42),mirror([(-.04,-.07),(.05,-.05),(.055,.07),(-.02,.085)],1),(s*.75,1,.1),(0,0,1),.03,BLUE)
    # shoulders: three stacked shells that move with the arm
    up=bone('UpperArm'+side);fo=bone('ForeArm'+side);ha=bone('Hand'+side)
    out=V((s,0,.42)).normalized()
    for j,(drop,r,c) in enumerate([(0,.128,BLUE),(.052,.118,WHITE),(.098,.106,BLUE)]):
        rows=[]
        for q in range(5):
            e=q/4*radians(74)
            row=[]
            for k in range(13):
                a=radians(-100+200*k/12)
                n=V((s*cos(a)*sin(e+.02)*1.0,sin(a)*sin(e+.02)*1.08,cos(e)*.92))
                row.append(up+V((s*(.03+drop*.42),0,-.012-drop))+n*r)
            rows.append(row)
        o=grid('Pauldron',rows,c)
        for p in o.data.polygons:p.use_smooth=False
        modify(o,'SOLIDIFY',thickness=.02,offset=1);rigid(o,'UpperArm'+side)
    plate('UpperArm'+side,up+V((s*.098,0,.088)),[(-.045,-.007),(.045,-.007),(.045,.007),(-.045,.007)],(s*.75,0,.75),(-s*.7,0,.7),.012,GLOW)
    # gauntlets
    sleeve('ForeArm'+side,fo,ha,[(.10,.060,1),(.16,.080,1),(.62,.096,1),(.86,.090,1),(.92,.07,1)],BLUE)
    sleeve('ForeArm'+side,fo,ha,[(.70,.1,1),(.74,.108,1),(.88,.104,1),(.9,.095,1)],WHITE)
    mid=fo.lerp(ha,.46);d=(fo-ha).normalized()
    plate('ForeArm'+side,mid+V((s*.082,0,0)),[(-.012,-.06),(.012,-.06),(.012,.05),(-.012,.05)],(s,0,0),d,.014,GLOW)
    plate('Hand'+side,ha+V((s*.035,-.005,-.045)),[(-.045,-.035),(.045,-.035),(.05,.03),(-.05,.03)],(s,0,.1),(0,0,1),.03,BLUE)
    # hips and legs
    hip=bone('UpLeg'+side);kn=bone('Leg'+side);an=bone('Foot'+side)
    plate('UpLeg'+side,(s*.165,0,.955),[(-.08,-.10),(.08,-.10),(.095,.05),(-.095,.05)],(s,0,.22),(0,0,1),.034,BLUE)
    plate('UpLeg'+side,(s*.185,0,.885),[(-.05,-.05),(.05,-.05),(.06,.02),(-.06,.02)],(s,0,.18),(0,0,1),.03,WHITE)
    sleeve('UpLeg'+side,hip,kn,[(.40,.098,.98),(.45,.112,.98),(.78,.106,1),(.86,.09,1)],BLUE,forward=.004)
    plate('UpLeg'+side,hip.lerp(kn,.6)+V((0,-.10,0)),[(-.045,-.06),(.045,-.06),(.055,.05),(-.055,.05)],(0,-1,.06),(0,0,1),.022,WHITE)
    plate('Leg'+side,kn+V((0,-.085,.0)),[(-.042,-.06),(0,-.085),(.042,-.06),(.058,.01),(.035,.07),(-.035,.07),(-.058,.01)],(0,-1,.05),(0,0,1),.045,WHITE)
    plate('Leg'+side,kn+V((0,-.132,.0)),[(-.012,-.035),(.012,-.035),(.012,.03),(-.012,.03)],(0,-1,.05),(0,0,1),.008,GLOW)
    sleeve('Leg'+side,kn,an,[(.20,.082,1),(.26,.102,1.02),(.60,.112,1.04),(.92,.122,1.08),(.98,.10,1.04)],BLUE)
    plate('Leg'+side,kn.lerp(an,.62)+V((0,-.112,0)),[(-.03,-.12),(.03,-.12),(.05,.10),(-.05,.10)],(0,-1,.03),(0,0,1),.02,WHITE)
    plate('Leg'+side,kn.lerp(an,.62)+V((s*.108,0,0)),[(-.012,-.08),(.012,-.08),(.012,.07),(-.012,.07)],(s,0,0),(0,0,1),.012,GLOW)
    # boots
    toe=bone('Toes'+side)
    for b,p,ol,h,c in [('Foot'+side,V((an.x,an.y-.035,.012)),[(-.075,-.10),(.075,-.10),(.075,.085),(-.075,.085)],.10,BLUE),('Toes'+side,V((toe.x,toe.y-.045,.010)),[(-.072,-.055),(-.045,-.085),(.045,-.085),(.072,-.055),(.074,.05),(-.074,.05)],.075,WHITE)]:
        plate(b,p,ol,(0,0,1),(0,1,0),h,c)
# reactor core, gorget, belt block, backpack spine
for i,(y,z,h,w) in enumerate([(-.09,1.815,.035,.030),(-.02,1.845,.045,.034),(.06,1.825,.045,.028)]): # crest runs back over the skull
    plate('Helmet',(0,y,z-.02),[(-w,-.045),(w,-.045),(w*.7,.05),(-w*.7,.05)],(0,(-.55,0,.6)[i],1),(0,1,0),h,(WHITE,BLUE,WHITE)[i])
hexagon=lambda r:[(cos(tau*k/6)*r,sin(tau*k/6)*r) for k in range(6)]
plate('Spine2',(0,-.165,1.395),hexagon(.058),(0,-1,.1),(0,0,1),.03,DARK)
plate('Spine2',(0,-.196,1.398),hexagon(.036),(0,-1,.1),(0,0,1),.010,GLOW)
plate('Hips',(0,-.125,1.035),[(-.05,-.055),(.05,-.055),(.085,.03),(-.085,.03)],(0,-1,0),(0,0,1),.035,WHITE)
plate('Hips',(0,-.158,1.03),[(-.018,-.015),(.018,-.015),(.028,.012),(-.028,.012)],(0,-1,0),(0,0,1),.008,GLOW)
plate('Hips',(0,.125,1.02),[(-.11,-.075),(.11,-.075),(.13,.045),(-.13,.045)],(0,1,.1),(0,0,1),.03,BLUE)
plate('Spine2',(0,.115,1.535),[(-.085,-.045),(.085,-.045),(.065,.05),(-.065,.05)],(0,1,.15),(0,0,1),.022,WHITE)
finish('Bulwark')
