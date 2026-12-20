"""Build original supporting heroes using the locked pair generator's shared rig.
From repository root:
  blender -b -t 4 --python blender/supporting/build.py -- Daybreak export front three side back face
  blender -b -t 4 --python blender/supporting/build.py -- Flashpoint export front three side back face
Requires Blender 4.3 and the original blender/pair/build.py. Does not edit the original.
"""
from pathlib import Path
import sys

root = Path.cwd()
args = sys.argv[sys.argv.index("--")+1:]
if not args or args[0] not in ("Daybreak", "Flashpoint"):
    raise SystemExit("Choose Daybreak or Flashpoint.")
name = args[0]
solar = name == "Daybreak"
base = (root / "blender/pair/build.py").read_text()
for directory in ("blender/supporting", "game/assets/supporting", "docs/art/supporting"):
    (root / directory).mkdir(parents=True, exist_ok=True)

# Use the proven mesh, weighting, UV, animation, rendering and GLB code, but not
# any of the protagonist-specific geometry. Material aliases retain the comic shader suffixes.
prefix = base.split("# mask, curls and face", 1)[0]
prefix = prefix.replace("P=not A and not C", "P=False")
palette = {
    "ink": ("342519" if solar else "251825", "Suit"),
    "seal": ("c8bda6" if solar else "651626", "Suit"),
    "dark": ("e7e2d8" if solar else "a52538", "Suit"),
    "body": ("f6f3e9" if solar else "d63a47", "Suit"),
    "blade": ("dab153" if solar else "f0efef", "Armor"),
    "iron": ("9c702c" if solar else "adadb7", "Metal"),
    "steel": ("edc56d" if solar else "efedef", "Metal"),
    "silver": ("fff0b6" if solar else "f8f5f4", "Metal"),
    "blue": ("dc921b" if solar else "b51232", "Energy"),
    "arc": ("ffcc4b" if solar else "ff465a", "Energy"),
    "ice": ("ffeca2" if solar else "ffa6a7", "Energy"),
    "core": ("fff9dc" if solar else "fff1ef", "Energy"),
    "hair": ("35251e" if solar else "29202b", "Fabric"),
    "skin": ("bd875e" if solar else "a87757", "Skin"),
    "skin2": ("956145" if solar else "80513a", "Skin"),
    "lip": ("8e5045" if solar else "7e4540", "Skin"),
    "milk": ("fff5e8" if solar else "f7f5f6", "Paint"),
}
prefix = prefix.replace("mats={}", "colors.update(" + repr(palette) + ")\nmats={}", 1)
g = {"__name__": "__supporting_hero__", "solar": solar, "base": base}
g["g"] = g
exec(compile(prefix, "pair_helpers", "exec"), g)

# All geometry below is new. Share bone names only; create a separate costume and head.
def geometry():
    assign("Head base", "Head")
    if solar:
        # Existing facial construction technique with a new swept hairstyle and altered face proportions.
        def swept(_small=False):
            assign("Swept hair", "Head")
            loft("hair", [(170.8,0,1,9.2,9.8),(175.4,0,1,10.3,10.5),
                          (180.8,-.6,.9,10.1,9.4),(184.1,-1,1,7.3,6.6),
                          (185.0,-2,1,2.2,3.2)],24,.88,2)
            for j in range(7):
                x=-7.7+j*2.2
                pipe("hair",[(x,-8.8,177.2,.95),(x-1.3,-7.6,181.8,1.85),
                             (x-2.4,-2,185.3,1.6),(x-1.2,4.5,182.5,.58)],steps=3,n=10)
            for s in (-1,1):
                pipe("hair",[(s*8.5,-4,174,.9),(s*9.7,1,176,1.25),(s*7.9,7,179,.9)],steps=3)
        g["curls"]=swept
        face_source=base.split("def face():",1)[1].split("if not P:face()",1)[0]
        face_source="def face():"+face_source
        face_source=face_source.replace("  orb('silver',(s*9.7,-1.75,164.9),(.53,.52,.55))","")
        exec(compile(face_source,"supporting_face","exec"),g)
        g["face"]()
        # Daybreak's mature, wider jaw and brow. Do not modify the source protagonist.
        verts=batch["02 • Face"][0]
        for i,(x,y,z) in enumerate(verts):
            width=1.065 if z<1.70 else 1.025
            verts[i]=(x*width,y,z)
    else:
        loft("body",[(158.4,0,-3,4,5),(162,0,-1,8.1,9.3),(170,0,0,10,10.7),
                     (178,0,0,10,10),(183,0,1,6,7)],24,.92,2)
        for s in (-1,1):
            L,F,T,E=local(s)
            F("milk",[(1,-10.8,173.9),(5,-10.2,174.8),(9,-6.8,176),
                      (9.4,-6.2,169),(5,-10,168.3),(1,-10.8,169.5)],(0,2.2,0),.12)
            F("ink",[(1.4,-11,172.7),(5.3,-10.7,173.9),(8.3,-7.7,174.9),
                     (7.7,-8.2,170.5),(4.8,-10.7,169.8),(1.4,-11,170.4)],(0,1.1,0))
            F("arc",[(2,-11.2,172.3),(5.3,-10.9,173.2),(7.7,-8.4,174),
                     (7.2,-8.9,171.3),(4.8,-10.9,170.7),(2,-11.2,171)],(0,.45,0))
            T("milk",[(9,-5.5,176,.36),(10,1,177,.48),(7,7,178,.18)],steps=3)
        # Sleek full helmet, white temporal fins; no protagonist hair or visor shape.
        for s in (-1,1):
            plate("blade",mir([(8,2,176),(10.8,3,178),(11,7,184),(8,7,179)],s),(0,-1.2,0),.10)
    assign("Neck", "Neck")
    loft("seal",[(147,0,.8,8,7),(152,0,0,6.9,7),(158,0,0,6,6.9),(166,0,-.5,6.5,6.6)],20,.92,2)
    assign("Torso", soft("Spine","Spine1",126,16))
    loft("body",[(104,0,0,14,9.7),(113,0,0,14,10),(124,0,0,14.5,10),
                 (134,0,0,18,11.4),(141,0,0,20,12)],24,.86,3)
    assign("Chest", "Spine2")
    loft("body",[(132,0,0,17.5,11.5),(141,0,0,21.1,12.4),
                 (148,0,.4,21,10.7),(154,0,.3,10.2,8.5)],28,.9,3)
    for s in (-1,1):
        L,F,T,E=local(s)
        if solar:
            L("body",[(137,8,-8.1,7,4),(143,9,-8,9,4.9),
                      (149,9,-6,8,4),(152,8,-4,4.7,2.8)],20,.85,2)
            F("blade",[(2,-12.8,148),(11,-12,150),(20,-9,151),
                       (19,-10,146),(8,-13.6,143),(4,-13,139)],(0,2,0),.1)
            F("blade",[(13,-10.5,139),(18,-8.7,138),(16,-9.4,129),
                       (12,-10.8,119),(10,-10.8,124)],(0,2.2,0))
            F("blade",[(3,12.5,145),(12,11,151),(20,8,148),
                       (13,10,134),(4,12.2,129)],(0,-2.8,0))
            T("arc",[(1,-13.5,143,.18),(7,-13.8,147,.36),(15,-11,149,.25)],steps=3)
        else:
            F("milk",[(0,-12.7,147),(10,-12,150),(20,-8.5,149),
                      (18,-9.8,141),(7,-13.2,138),(0,-13,141)],(0,2.8,0),.07)
            F("milk",[(11,11.2,148),(20,8,146),(17,10,139),(4,12.2,134)],(0,-2.8,0))
            T("arc",[(3,-13.5,137,.18),(10,-12.4,140,.36),(17,-10.6,144,.13)],steps=3)
    assign("Chest accent","Spine2")
    if solar:
        plate("core",[(0,-13.3,146),(2.2,-13.6,142),(0,-13.9,137),(-2.2,-13.6,142)],(0,.8,0),.05)
    else:
        plate("arc",[(-3,-13.9,144),(1,-14,145),(4,-13.9,142),(0,-14,139),(-2,-14,141)],(0,.8,0),.05)
    assign("Collar","Spine2")
    loft("blade" if solar else "milk",[(150,0,0,8.1,8.2),(155,0,0,7.8,7.8),
         (159,0,.3,7.1,7.2)],24,.93,2)
    assign("Waist","Hips")
    loft("body",[(94,0,0,16.9,10.6),(100,0,0,17.3,11),(109,0,0,14.1,10)],24,.87,2)
    loft("blade" if solar else "milk",[(103,0,0,15.3,10.4),(106,0,0,15.7,10.7),(109,0,0,14.8,10.2)],24,.83,1)
    plate("steel" if solar else "iron",[(-4.8,-10.9,108),(4.8,-10.9,108),
          (3,-11.4,104),(0,-11.9,102.4),(-3,-11.4,104)],(0,1.2,0),.08)
    for s in (-1,1):
        L,F,T,E=local(s)
        ss=side(s)
        assign("Upper arm"+ss,"UpperArm"+ss)
        L("body",[(118,31,1,4.7,5),(125,30,1,5.8,6.7),(134,27,0,7,7.8),
                  (144,23,0,7,8),(151,20,0,5.5,6)],20,.93,3)
        if solar:
            L("blade",[(137,25,0,7.8,8.8),(142,24,0,9.4,10),
                       (148,22,0,9,9.8),(154,19,0,4,5)],20,.81,2)
            F("steel",[(17,-8.5,150),(24,-10.1,150),(31,-7.3,143),
                       (27,-10,139),(20,-10,144)],(0,2.2,0),.13)
        else:
            L("milk",[(140,24,0,7,8.4),(145,23,0,7.7,8.7),(150,21,0,6.8,7.5)],20,.89,2)
            T("arc",[(26,-8,139,.15),(29,-7.4,135,.3),(31,-5,130,.15)],steps=2)
        assign("Elbow"+ss,soft("ForeArm"+ss,"UpperArm"+ss,120,9))
        L("seal",[(114,32,0,4.8,5),(119,31,1,5.5,5.8),(124,30.8,1,5,5.9)],18,.95,2)
        assign("Forearm"+ss,"ForeArm"+ss)
        L("body",[(96,35,-4,3.5,4),(104,34,-2,5.1,5.6),(112,33,-.1,6.8,6.7),
                  (120,31,.4,4.8,5.4)],20,.91,2)
        L("blade" if solar else "milk",[(98,35,-4,4.1,4.6),(108,34,-2,6.1,6.5),
                 (115,32.5,0,7.2,7.3),(119,31.5,0,4.9,5.3)],18,.85,2)
        T("arc",[(34,-8.9,101,.15),(35,-8.5,109,.43),(34,-7.3,116,.12)],steps=3)
        assign("Palm"+ss,"Hand"+ss)
        L("body",[(87.4,35,-4.6,4,3.3),(89,35,-5,4.8,3.6),(94,35,-4.8,4.2,4),
                  (97,35,-4,3.4,3.7)],18,.84,2)
        # Articulated fingers compatible with the existing skeleton.
        for i,label in enumerate(("Index","Middle","Ring","Little","Thumb")):
            x=34.6+(i-1.5)*2.12 if i<4 else 31.5
            for j in range(3):
                z=(89 if i<4 else 93)-j*2
                assign(label+str(j+1)+ss,label+str(j+1)+ss)
                orb("body",(s*x,-6.5+j,z-1),(.99,.96,1.32),10,6)
        assign("Thigh"+ss,"UpLeg"+ss)
        L("body",[(61,15,-1,5.9,6.7),(70,14,-.8,7.5,8.3),(85,11,0,9.5,10),
                  (99,9,0,9.2,10.3),(104,8,0,7.8,9.2)],20,.88,3)
        F("blade" if solar else "milk",[(12,-10,99),(18,-8.2,97),(21,-7.5,84),
                    (16,-10,73),(12,-11,85)],(0,2.2,0))
        assign("Knee"+ss,soft("Leg"+ss,"UpLeg"+ss,62,8))
        orb("seal",(s*15,-1,62),(6.9,7.6,7.5),18,10)
        assign("Shin"+ss,"Leg"+ss)
        L("body",[(15,21,1,5.5,6.2),(26,20.5,1.25,6.9,7.3),
                  (44,18,1,9,10),(54,16.7,0,8.6,9.1),(62,15,-1,6,6.8)],20,.87,3)
        F("blade" if solar else "milk",[(10,-8,56),(15.5,-11,60),(23,-7,55),
                   (23,-8,34),(22,-8.2,20),(17,-8,22),(16,-10,43)],(0,3.1,0),.10)
        T("arc",[(17,-10.8,52,.18),(20,-10,40,.34),(21,-8.8,27,.13)],steps=3)
        assign("Boot"+ss,"Foot"+ss)
        L("iron" if solar else "seal",[(.1,21,-6,8.6,14.8),(1.8,21,-6,9,15),(3.4,21,-6,8.9,14.9)],22,.72,1)
        L("body",[(3.1,21,-6,8.9,14.9),(6.8,21,-5,8.6,14.2),
                  (11,21,-2,8,11),(17,21,0,7,9),(22,21,1,6.7,7.8)],22,.84,3)
        F("blade" if solar else "milk",[(14,-17.5,5),(18,-19.4,8),(26,-19.4,8),
                   (29,-16,5),(24,-18,4),(18,-18,4)],(0,4,0),.1)

# The geometry functions use the helpers' shared namespace, including their binding globals.
exec(compile("import inspect\n", "supporting_setup", "exec"),g)
import types
types.FunctionType(geometry.__code__,g,"geometry",geometry.__defaults__,geometry.__closure__)()
tail=base.split("# Construct, preserve named parts in source and bind",1)[1]
tail="# Construct, preserve named parts in source and bind"+tail
tail=tail.replace("game/assets/heroes","game/assets/supporting").replace("docs/art/turns","docs/art/supporting")
tail=tail.replace("out/'blender/pair'/f'{model}.blend'","out/'blender/supporting'/f'{model}.blend'")
exec(compile(tail,"supporting_export","exec"),g)
