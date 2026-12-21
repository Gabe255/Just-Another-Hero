"""Shared loader: the locked pair generator as text, retargeted to a new character's outputs.
Edits are asserted so a change in the locked source fails loudly instead of drifting."""
from pathlib import Path

class Patch:
    def __init__(self, name):
        self.root = Path.cwd()
        self.src = (self.root / "blender/pair/build.py").read_text()
        self.swap("model=args[0]", f"model='{name}'")
        self.swap("args=sys.argv[sys.argv.index('--')+1:]", f"args=['{name}']+sys.argv[sys.argv.index('--')+1:]")
        self.swap("out/'game/assets/heroes'/f'{model}.glb'", "out/'game/assets/supporting'/f'{model}.glb'", 2)
        self.swap("out/'blender/pair'/f'{model}.blend'", "out/'blender/supporting'/f'{model}.blend'")
        self.swap("out/'docs/art/turns'/f'{model}_{tag}.png'", "out/'docs/art/supporting'/f'{model}_{tag}.png'")
        for d in ("game/assets/supporting", "blender/supporting", "docs/art/supporting"):
            (self.root / d).mkdir(parents=True, exist_ok=True)

    def swap(self, old, new, count=1):
        found = self.src.count(old)
        assert found == count, f"expected {count}x, found {found}: {old[:70]!r}"
        self.src = self.src.replace(old, new)

    def palette(self, colors):
        self.swap("mats={}\n", "colors.update(" + repr(colors) + ")\nmats={}\n")

    def before(self, anchor, code):
        self.swap(anchor, code + anchor)

    def physique(self, torso=(1, 1), neck=1, upper=1, fore=1, hand=1, leg=1, scale=1):
        """Reshape body and skeleton together. Each vertex blends its bones' transforms by its own weights, so
        joints stay sealed; bones move by the same transforms, so the shared clips still fit. Call after all costume edits."""
        self.before("# Construct", f"""
_tx,_ty={torso};_neck,_up,_fo,_ha,_leg,_sc={neck},{upper},{fore},{hand},{leg},{scale}
_rest={{k:(h.copy(),t.copy()) for k,(h,t,_) in bones.items()}}
_fill={{'Hips':.35,'Spine':.55,'Spine1':.85,'Spine2':1,'Shoulder':1}}
def _axis(q,h,t,k):
 a=(t-h).normalized();c=h+a*(q-h).dot(a);return c+(q-c)*k
def _shape(name,q,rigid=False):
 stem=name.split('.')[0];sd=1 if name.endswith('.L') else -1
 arm=V((sd*.22*(_tx-1),0,0));hip=V((sd*.09*(_tx-1)*.35,0,0))
 if stem in _fill:
  f=_fill[stem];return V((q.x*(1+(_tx-1)*f),q.y*(1+(_ty-1)*f),q.z))
 if stem=='Neck':return V((q.x*_neck,q.y*_neck,q.z))
 if stem in('UpperArm','ForeArm'):
  return (q if rigid else _axis(q,*_rest[name],_up if stem=='UpperArm' else _fo))+arm
 if stem=='Hand' or stem[:-1] in('Index','Middle','Ring','Little','Thumb'):
  w=_rest['Hand'+name[-2:]][0];return w+(q-w)*_ha+arm
 if stem in('UpLeg','Leg'):return (q if rigid else _axis(q,*_rest[name],_leg))+hip
 if stem in('Foot','Toes'):
  w=_rest['Foot'+name[-2:]][0];return (q if rigid else V((w.x+(q.x-w.x)*_leg,w.y+(q.y-w.y)*_leg,q.z)))+hip
 return q
for _g in batch.values():
 for _i,_w in enumerate(_g[4]):
  _q=V(_g[0][_i]);_n=sum(_w.values())
  _g[0][_i]=tuple(sum((_shape(k,_q)*(f/_n) for k,f in _w.items()),V((0,0,0)))*_sc)
for _k,(_h,_t,_p) in list(bones.items()):bones[_k]=(_shape(_k,_h,True)*_sc,_shape(_k,_t,True)*_sc,_p)
""")

    def run(self, label):
        exec(compile(self.src, label, "exec"), {"__name__": "__main__"})
