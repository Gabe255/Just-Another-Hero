"""Original supporting cast drafts using the approved humanoid rig helpers."""
from pathlib import Path
import sys
import types

root=Path.cwd()
args=sys.argv[sys.argv.index("--")+1:]
# base cloth, secondary panels, trim, glow, head style, silhouette
RECIPES={
 "TheDirector":("181820","08080e","f4f2ed","fafafa","blank","formal"),
 "CastHenchman":("171524","08080f","555365","c8b7de","blank","ink"),
 "Nocturnal":("202037","10101c","514c76","9989ff","visor","hood"),
 "Blackout":("13131e","292438","594774","d2b1ff","shadow","ink"),
 "Crashout":("802e27","35242b","d98242","ffac52","face","heavy"),
 "Glitch":("24253c","47365f","71d2df","f764d7","visor","tech"),
 "Mirage":("ddd3e8","665282","a6d9dc","d7b1ff","visor","slim"),
 "Heavyweight":("494858","252634","ba985d","f0d28b","face","heavy"),
 "DeadChannel":("352e38","191921","b5ad99","a5f4bd","screen","formal"),
 "Copycat":("42424e","777987","e1e3eb","d6f8ff","visor","tech"),
 "Echo":("392955","20293b","48cfcc","b99cff","face","audio"),
 "Overkill":("be6a32","31323b","e7ab55","ffba63","visor","heavy"),
 "Frostbite":("e6f0f4","617d9e","b0dbe7","b4f8ff","visor","slim"),
 "Astra":("37284e","1b1b31","987ecb","c9b4ff","visor","gravity"),
 "GoldStandard":("32604d","244034","d5aa4e","ffeab0","face","formalhero"),
 "Rubberband":("719c37","283b35","d6e66d","c4ff76","face","slim"),
}
if not args or args[0] not in RECIPES:
 raise SystemExit("Choose: "+", ".join(RECIPES))
name=args[0]
recipe=RECIPES[name]
for folder in ("blender/roster","game/assets/roster","docs/art/roster"):
 (root/folder).mkdir(parents=True,exist_ok=True)
source=(root/"blender/pair/build.py").read_text()
prefix=source.split("# mask, curls and face",1)[0]
tail="# Construct, preserve named parts in source and bind"+source.split("# Construct, preserve named parts in source and bind",1)[1]
prefix=prefix.replace("P=not A and not C","P=False")
palette={k:(hx,kind) for k,hx,kind in [
 ("body",recipe[0],"Suit"),("dark",recipe[1],"Suit"),("seal",recipe[1],"Suit"),
 ("blade",recipe[2],"Armor"),("steel",recipe[2],"Metal"),("arc",recipe[3],"Energy"),
 ("core",recipe[3],"Energy"),("milk","f1efeb","Paint"),("ink","12121a","Suit")]}
prefix=prefix.replace("mats={}","colors.update("+repr(palette)+")\nmats={}",1)
g={"__name__":"__roster__","recipe":recipe,"name":name,"source":source}
g["g"]=g
exec(compile(prefix,"roster_helpers","exec"),g)

def geometry():
 head,style=recipe[4:]
 wide=1.19 if style=="heavy" else (.92 if style=="slim" else 1.0)
 assign("Head","Head")
 if head=="face":
  def curls(small=False):
   assign("Hair","Head")
   loft("hair",[(173,0,1,9,9.5),(178,0,1,9.8,10),(182,0,1,7,8),(184,0,1,3,4)],24,.9,2)
   for j in range(5):
    x=-5.5+j*2.7
    pipe("hair",[(x,-8.2,177,.8),(x-1,-5,182,1.1),(x-1,3,183,.7)],steps=3)
  g["curls"]=curls
  fs="def face():"+source.split("def face():",1)[1].split("if not P:face()",1)[0]
  exec(compile(fs,"roster_face","exec"),g)
  g["face"]()
  for i,(x,y,z) in enumerate(batch["02 • Face"][0]):
   batch["02 • Face"][0][i]=(x*wide,y,z)
 elif head=="screen":
  loft("dark",[(160,0,0,9,9),(162,0,0,12,11),(183,0,0,12,11),(185,0,0,9,9)],20,.38,1)
  plate("blade",[(-10,-11.2,181),(10,-11.2,181),(10,-11.2,164),(-10,-11.2,164)],(0,1,0),.08)
  plate("dark",[(-8.5,-12.1,179),(8.5,-12.1,179),(8.5,-12.1,166),(-8.5,-12.1,166)],(0,.8,0),.08)
  for z in (168,171,174,177):pipe("arc",[(-6,-13,z,.12),(6,-13,z,.12)])
 else:
  col="milk" if head=="blank" and name=="TheDirector" else ("dark" if head=="shadow" else "body")
  loft(col,[(158,0,-2,4.4,5.2),(163,0,-1,8.2,9.6),(171,0,0,10,10.7),
            (179,0,0,9.8,10.1),(184,0,0,5.5,6)],28,.95,3)
  if head in ("visor","shadow"):
   for s in (-1,1):
    L,F,T,E=local(s)
    F("arc",[(1.2,-10.8,172),(5,-10.6,173),(8,-7.5,175),
       (7.4,-8.2,171),(4,-10.5,169.8),(1.2,-10.8,170.4)],(0,.7,0),.06)
 if name=="TheDirector":
  loft("ink",[(181,0,0,15,13),(182,0,0,15.5,13.5),(183,0,0,15,13)],32,.95,1)
  loft("ink",[(182,0,0,9.1,10),(186,0,0,9.4,10.1),(204,0,0,10,10.4),(205,0,0,9.4,10)],32,.94,2)
  loft("blade",[(184,0,0,9.5,10.4),(187,0,0,9.6,10.5)],32,.94)
 elif style=="hood":
  # Raised fabric hood with an open face; independent from the head mesh.
  for s in (-1,1):
   L,F,T,E=local(s)
   T("dark",[(5,-8,159,3.1),(10,-7,168,3.6),(11,-4,180,3.8),(6,1,186,3.4),(0,3,187,3.1)],n=12,steps=3)
  loft("dark",[(162,0,5,7.8,5),(171,0,6,10.6,6),(180,0,5,10.5,6),(187,0,4,4,3.4)],24,.9,2)
 elif style=="audio":
  for s in (-1,1):orb("blade",(s*10.1,0,172),(1.9,3.9,4.6),16,10)
  pipe("dark",[(-10,0,174,1),(-7,0,183,1),(0,0,186,1),(7,0,183,1),(10,0,174,1)],steps=4)
 assign("Neck","Neck")
 loft("dark",[(149,0,0,7.7,7),(157,0,0,6.7,6.7),(166,0,-.5,6.2,6.3)],20,.92,2)
 assign("Torso",soft("Spine","Spine1",126,16))
 loft("body",[(105,0,0,15*wide,10),(118,0,0,14.5*wide,10.3),(130,0,0,17*wide,11.2),(141,0,0,20*wide,12.2)],24,.9,3)
 assign("Chest","Spine2")
 loft("body",[(132,0,0,17*wide,11.4),(143,0,0,21.2*wide,12.4),
              (150,0,0,19*wide,10.3),(154,0,0,10.5,8.4)],24,.9,3)
 for s in (-1,1):
  L,F,T,E=local(s)
  if style in ("formal","formalhero"):
   F("blade" if style=="formalhero" else "milk",[(2,-12.5,151),(8,-12,152),(5,-13.3,137),(0,-13.6,129)],(0,1.8,0),.08)
   F("dark",[(7,-12.7,153),(14,-10,149),(10,-12.8,139),(13,-12,137),(3,-13.7,118)],(0,2.1,0),.09)
  else:
   F("blade",[(3,-13.1,149),(14*wide,-11.3,150),(20*wide,-9,145),
      (15*wide,-11.7,140),(7,-13.6,137)],(0,2.6,0),.1)
   if style in ("tech","gravity","audio"):
    T("arc",[(4,-13.9,139,.2),(10,-13,143,.4),(17*wide,-10,147,.2)],steps=3)
 assign("Waist","Hips")
 loft("dark",[(94,0,0,16.7,10.6),(102,0,0,17.2,11),(110,0,0,14.9,10.3)],24,.87,2)
 if style not in ("formal","ink"):
  loft("blade",[(103,0,0,15.4,10.5),(108,0,0,15.3,10.5)],24,.88)
 for s in (-1,1):
  L,F,T,E=local(s);ss=side(s)
  assign("Upper arm"+ss,"UpperArm"+ss)
  L("body",[(118,31,1,4.8,5.4),(130,28,0,6.8*wide,7.8),(143,23,0,7.8*wide,8.7),(151,20,0,5.5,6)],20,.94,3)
  if style in ("heavy","tech","gravity"):
   L("blade",[(137,25,0,8.2*wide,9),(144,23,0,9.5*wide,10),(151,21,0,6.2,7)],20,.85,2)
  assign("Elbow"+ss,soft("ForeArm"+ss,"UpperArm"+ss,120,9))
  L("dark",[(114,32,0,4.8,5),(119,31,1,5.5,5.8),(124,30,1,5.2,5.6)],18,.95,2)
  assign("Forearm"+ss,"ForeArm"+ss)
  L("body",[(96,35,-4,4.1,4.6),(108,34,-2,6.3*wide,6.8),(118,31.5,0,5.3,5.8)],20,.93,3)
  if style not in ("formal","ink"):
   L("blade",[(98,35,-4,4.6,5.2),(110,33.5,-1,6.8*wide,7.3),(116,32,0,5.8,6.3)],18,.86,2)
  else:
   L("milk" if name=="TheDirector" else "dark",[(95,35,-4,4.5,5),(100,35,-3.5,5,5.3)],18,.88)
  glove="milk" if name=="TheDirector" else "dark"
  assign("Hand"+ss,"Hand"+ss)
  L(glove,[(87.4,35,-4.6,4,3.3),(89,35,-5,4.8,3.6),(94,35,-4.8,4.2,4),(97,35,-4,3.4,3.7)],18,.84,2)
  for i,label in enumerate(("Index","Middle","Ring","Little","Thumb")):
   x=34.6+(i-1.5)*2.12 if i<4 else 31.5
   for j in range(3):
    z=(89 if i<4 else 93)-j*2
    assign(label+str(j+1)+ss,label+str(j+1)+ss)
    orb(glove,(s*x,-6.5+j,z-1),(.99,.96,1.3),10,6)
  assign("Thigh"+ss,"UpLeg"+ss)
  L("dark" if style=="formal" else "body",[(61,15,-1,6,6.7),(80,12,0,9*wide,10),(99,9,0,9.4*wide,10.2),(105,8,0,7.8,9.3)],20,.89,3)
  assign("Knee"+ss,soft("Leg"+ss,"UpLeg"+ss,62,8))
  orb("dark",(s*15,-1,62),(7,7.6,7.5),18,10)
  assign("Shin"+ss,"Leg"+ss)
  L("dark" if style=="formal" else "body",[(15,21,1,5.6,6.6),(32,19,1,7.9*wide,8.9),(49,17,0,8.9*wide,9.8),(62,15,-1,6.1,6.8)],20,.89,3)
  if style not in ("formal","ink"):
   F("blade",[(12,-9,55),(18,-10.8,58),(24,-7,52),(23,-8,23),(17,-8,21)],(0,3,0),.1)
  assign("Boot"+ss,"Foot"+ss)
  L("ink",[(.1,21,-6,8.5,14.6),(2.5,21,-6,9,15),(4,21,-6,8.9,14.8)],22,.74)
  L("dark",[(4,21,-6,8.8,14.6),(8,21,-4,8.2,12.4),(14,21,0,7.4,9.5),(22,21,1,6.7,7.8)],22,.84,3)

types.FunctionType(geometry.__code__,g,"geometry")()
tail=tail.replace("game/assets/heroes","game/assets/roster").replace("docs/art/turns","docs/art/roster")
tail=tail.replace("out/'blender/pair'/f'{model}.blend'","out/'blender/roster'/f'{model}.blend'")
# Fit the Director's hat fully within the turnaround.
if name=="TheDirector":
 tail=tail.replace("view(angle);res(int(sz*.55),sz)","view(angle,2.34,1.04);res(int(sz*.55),sz)")
exec(compile(tail,"roster_export","exec"),g)
