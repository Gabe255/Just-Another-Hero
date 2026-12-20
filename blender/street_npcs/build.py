"""Three fictional street NPC costume variants for JUST ANOTHER HERO.
Run from repository root with Blender 4.3.x; see docs/STREET_NPC_ASSETS.md.
Reuses the civilian rig and mesh construction without changing approved files.
"""
from pathlib import Path
import sys

root = Path.cwd()
args = sys.argv[sys.argv.index("--")+1:]
variants = {
    "RobberStreet": {"navy":"4e5848","indigo":"30352e","denim":"363844","milk":"c6b99b","tape":"2c302c","skin":"a87855","skin2":"815438","lip":"74443c","hair":"30241e"},
    "RobberBomber": {"navy":"743d40","indigo":"e5d5b5","denim":"343a48","milk":"ebe1cb","tape":"432c31","skin":"75472e","skin2":"52311f","lip":"60362f","hair":"211c22"},
    "RobberTrack": {"navy":"34516c","indigo":"263b50","denim":"57535a","milk":"e0e9eb","tape":"273847","skin":"d6a27e","skin2":"ae7959","lip":"9a635c","hair":"533c2a"},
}
if not args or args[0] not in variants:
    raise SystemExit("Choose RobberStreet, RobberBomber or RobberTrack.")
name=args[0]
for folder in ("blender/street_npcs", "game/assets/street_npcs", "docs/art/street_npcs"):
    (root/folder).mkdir(parents=True,exist_ok=True)

source=(root/"blender/pair/build.py").read_text()
def replace_once(old,new):
    global source
    assert source.count(old)==1, "Upstream changed: "+old
    source=source.replace(old,new,1)

replace_once("C=model=='Civilian'", "C=True")
palette=variants[name]
replace_once("mats={}", "for k,hx in "+repr(palette)+".items(): colors[k]=(hx,colors[k][1])\nmats={}")
# Keep the tested humanoid skeleton and hands/feet. Give each NPC a new head silhouette.
head=r"""
if model!='RobberBomber':
 def curls(small=False):
  assign('01 • Hair','Head')
  if model=='RobberStreet':
   loft('hair',[(173,0,1,8.9,9.5),(177,0,1,9.6,10),
                (181,0,1,8.9,9),(182.8,0,1,5,6)],24,.9,2)
   for s in [-1,1]:
    pipe('hair',[(s*8.7,-3,173,.6),(s*9.1,1,176,.8),(s*7.2,7,178,.7)],steps=2)
  else:
   loft('hair',[(173,0,1,9.2,9.7),(178,0,1,9.8,9.9),
                (181,0,1,8.5,9),(183.6,0,1,3,4)],24,.9,2)
   for j in range(6):
    x=-6.5+j*2.3
    pipe('hair',[(x,-8.2,177,.7),(x+.8,-5,181.2,1.25),(x+1,3,182,.5)],steps=3)
face()
verts=batch['02 • Face'][0]
for i,(x,y,z) in enumerate(verts):
 w=(1.10 if z<1.70 else 1.025) if model=='RobberBomber' else (.94 if model=='RobberTrack' else 1.035)
 verts[i]=(x*w,y,z)
"""
replace_once("if not P:face()", head)
# Replace the protagonist's varsity/backpack section with dedicated outfits.
start=source.index("if C:\n assign('07 • Varsity','Spine2')")
end=source.index("# shoulder shells and arms",start)
jacket=r"""
if C:
 assign('07 • Street jacket','Spine2')
 if model=='RobberStreet':
  # Folded hood rests on the upper back; front stays readable.
  loft('navy',[(143,0,7,11,7),(149,0,8,15,10),(156,0,8,13,10),
                (160,0,6,8,7)],24,.9,3)
 elif model=='RobberBomber':
  loft('tape',[(149,0,1,11,8),(154,0,1,10,8),
                (157,0,1,8,7)],24,.88,2)
 else:
  loft('navy',[(149,0,0,11,9),(154,0,0,9.8,8.7),(158,0,0,8.4,7.8)],24,.93,2)
 for s in [-1,1]:
  L,F,T,E=local(s)
  # Independent jacket panels: zipper, folded hem, seam and welt pocket.
  L('navy',[(107,10,0,7.6,11.5),(114,11,0,9,12.4),
           (134,12,0,10,13),(146,12,0,10,11),(153,10,0,6,7)],24,.8,3)
  T('tape',[(3,-11,109,.28),(3.1,-13.1,129,.28),(3,-11,151,.24)],steps=4)
  T('tape',[(8,-13.2,119,.18),(16,-11.7,124,.34)],steps=2)
  if model=='RobberTrack':
   T('milk',[(7,-10.6,150,.32),(17,-9.2,148,.48),(21,-7.1,144,.42)],steps=3)
  elif model=='RobberStreet':
   T('milk',[(5,-9.9,154,.22),(5.3,-12.7,141,.2),(5.7,-13,136,.24)],steps=3)
  else:
   F('tape',[(9,-13,136),(17,-11.8,136),(16,-12.4,130),(10,-13.2,130)],(0,1,0),.1)
 loft('tape',[(105,0,0,17.6,11.8),(108,0,0,18.4,12.3),(111,0,0,17.8,11.7)],24,.84,2)
"""
source=source[:start]+jacket+source[end:]
# Use neutral sleeve colors and remove protagonist backpack; accessories belong to event props.
source=source.replace("game/assets/heroes","game/assets/street_npcs").replace("docs/art/turns","docs/art/street_npcs")
replace_once("out/'blender/pair'/f'{model}.blend'","out/'blender/street_npcs'/f'{model}.blend'")
exec(compile(source,"street_npc_generator","exec"),{"__name__":"__main__"})
