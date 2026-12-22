"""Run in a scratch copy of art/roster-claude ca5f0e7.
blender -b -t 2 -P /path/to/jordan_wardrobe.py -- Jordan export Hoodie
Keep the original varsity GLB. Only substitute wardrobe geometry and colours.
"""
import sys
from pathlib import Path

style = sys.argv.pop()
source = Path("blender/supporting/outfits.py")
src = source.read_text()
palette = {
    "Hoodie": "17847a 103f4a fff3cd fbd571 283148 171932 fbf4e2",
    "Flannel": "b93242 491f33 fbf4e2 f59055 374564 182134 202031",
    "Puffer": "5352bd 1b193b 171834 97baff 222133 121028 a46539",
    "Sweats": "31324a fbf4e2 242237 f46345 31324a 202136 fbf4e2",
}
line = next(s for s in src.splitlines() if '"Jordan": dict(denim' in s)
new = line
for old, color in zip("1d2747 e8742f f7f4ec f4ead2 93abc9 748cab f7f7fa".split(), palette[style].split()):
    new = new.replace(old, color)
src = src.replace(line, new).replace('F("e8742f" if v', 'F("ece1ce" if v')
hoodie = """
trunk('04 Pullover','denim',grow(BODY,1.21,1.24))
trunk('05 Rib','navy',[(97,0,0,18,12.5),(101,0,0,20,14)])
arms('denim',1.52,cuff='navy')
assign('07 Hood','Spine2')
loft('denim',[(132,0,13,6,4),(142,0,12,15,9),(151,0,10,17,9),(158,0,8,13,8),(161,0,6,10,5)],22,.9,2)
loft('denim',[(147,0,1,13,12),(153,0,2,16,14),(158,0,2,12,11)],22,.9,2)
assign('07 Pocket',TRUNK)
plate('denim',[(-13,-14,105),(13,-14,105),(13,-14,110),(8,-14.5,121),(-8,-14.5,121),(-13,-14,110)],(0,6,0),.2)
for s in(-1,1):
 L,F,T,E=local(s)
 T('navy',[(13,-14.3,110,.54),(8,-14.8,121,.54)])
 T('indigo',[(4,-12,153,.45),(4,-15.6,141,.43),(5,-15,134+s*2,.42)],steps=3)
 T('patch',[(5,-15,134+s*2,.55),(5,-15,131+s*2,.55)])
hips('cloth')
legs('cloth',grow(LEG,1.24),crease='fold')
shoes('sneaker')
"""
flannel = """
rows=[(87,0,22,15,18,342),(101,0,21,15,16,344),(119,0,19,14,18,342),(139,0,23,14.6,21,339),(148,.4,22,13,30,330),(155,.6,11,9,44,316)]
open_coat('07 Overshirt','denim',rows)
arms('denim',1.34,cuff='navy')
assign('07 Check',TRUNK)
# Follow the open cloth surface in both directions.
for a in range(30,340,20):
 line=[]
 for z,y,w,d,lo,hi in curve(rows,2):
  if lo<=a<=hi:line.append((w*powr(sin(radians(a)),.88),y-d*powr(cos(radians(a)),.88),z,.82))
 pipe('navy',line,n=5)
for z,y,w,d,lo,hi in curve(rows,2)[:-1]:
 cloth('navy',[(z+k,y,w+.25,d+.25,lo,hi) for k in (0,2)],.38,34,.88)
for s in(-1,1):
 L,F,T,E=local(s)
 F('navy',[(7,-12,152),(10,-15,143),(16,-11,151),(8,-6,157)],(0,2,0),.1)
 assign('08 Checks'+side(s),armw(s))
 for z,x,y,w,d in ARM[1:-1]:
  L('navy',[(z+k,x-k*.24,y,w*1.39,d*1.39) for k in (-1,1)],18,.93)
 for a in (0,55,100,160,220,295):
  T('navy',[(x+w*1.34*sin(radians(a)),y-d*1.34*cos(radians(a)),z,.79) for z,x,y,w,d in ARM],steps=2)
hips('cloth')
legs('cloth',grow(LEG,1.14),crease='fold')
shoes('sneaker')
"""
sweats = """
trunk('04 Track','denim',grow(BODY,1.11,1.13))
trunk('05 Collar','denim',[(150,0,0,11,10),(159,0,0,9,9)])
arms('denim',1.24,cuff='crew')
hips('cloth')
jog=grow(LEG,1.12)
legs('cloth',jog)
assign('07 Zip',TRUNK)
pipe('navy',[(0,y-d-.2,z,.42) for z,x,y,w,d in grow(BODY,1.11,1.13)],steps=2)
for s in(-1,1):
 L,F,T,E=local(s)
 assign('07 Chevron'+side(s),TRUNK)
 for h,m in ((0,'crew'),(4,'navy')):
  T(m,[(0,-13.5,130+h,1.7),(10,-13,135+h,1.7),(21,-7,141+h,1.7)],steps=2)
 assign('08 Racing'+side(s),armw(s))
 T('navy',[(x+w*1.22,y-1,z,1.2) for z,x,y,w,d in ARM],steps=2)
 assign('14 Trim'+side(s),legw(s))
 T('crew',[(x+w*.94,y-d*.46,z,1.1) for z,x,y,w,d in jog],steps=2)
 L('fold',[(11,21,.7,5,6),(16,21,.7,6,7)],18,.9)
shoes('sneaker')
"""
recipe = {"Hoodie": repr(hoodie), "Flannel": 'BUILD[v].split("# boxy varsity")[0]+'+repr(flannel),
          "Puffer": 'BUILD["Puffer"]', "Sweats": repr(sweats)}
assert src.count("BUILD = BUILD[v]") == 1
exec(compile(src.replace("BUILD = BUILD[v]", "BUILD = "+recipe[style]), str(source), "exec"))
