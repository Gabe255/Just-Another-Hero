"""Shared costume pieces for roster heroes. Everything patches the approved pair generator through Patch."""
LIGHTNING = """ flash([[(8.5,-12.84,149.3,.34),(10.07,-13.45,146.92,2.4),(4.4,-14.3,139.6,.13)],
        [(4.4,-14.32,139.6,.2),(9,-14.22,142.9,2.15),(16.2,-13.29,145.33,2.1),(18.25,-12.4,145.71,.04)],
        [(17.4,-12.94,145.36,1.74),(14.65,-13.89,141.28,2.27),(9.2,-14.14,133.75,1.85),(1.18,-11.09,120.4,.12)]])
 flash([[(-.15,14.12,149,.2),(1.2,14.18,147.6,2.5),(-6.7,14.05,138,.71)],
        [(-6.7,14.14,138,.72),(-1,14.24,141.4,2.5),(7,14.35,144,.65)],
        [(6.57,14.4,144,1.66),(1.74,14.4,136,2.5),(-6.4,11.1,121.2,.06)]],(0,-1,0))"""

GRIN = (" F_grin=[(x,-10.95+abs(x)*.24,163.05+abs(x)**1.5*.17) for x in(-4.2,-2.8,-1.4,0,1.4,2.8,4.2)]\n"
        " geo('milk',[p for x,y,z in F_grin for p in((x,y-.42,z+.5),(x,y-.42,z-1.15+abs(x)*.22))],[(2*i,2*i+1,2*i+3,2*i+2) for i in range(6)],False)\n"
        " pipe('ink',[(x,y-.3,z+.62,.2) for x,y,z in F_grin],steps=2)\n pipe('ink',[(x,y-.3,z-1.25+abs(x)*.22,.17) for x,y,z in F_grin],steps=2)\n if False:")

HELPERS = """def strands(mat,n,span,start,end,off,r=2.3,taper=.8):
 cy,cz=1.0,173.6
 orb(mat,(0,cy+.8,cz+3),(9.25,10.1,7.3),18,9)
 for j in range(n):
  u=(j-(n-1)/2)/((n-1)/2);phi=math.radians(u*span);pts=[]
  for k in range(11):
   t=math.radians(start+abs(u)*42+(end-start-abs(u)*42)*k/10)
   d=V((sin(phi),cos(phi)*sin(t),cos(phi)*cos(t)));top=max(0,cos(phi))**2
   p=V((0,cy,cz))+V((9.5*d.x,10.3*d.y,10.6*d.z))+d*off(u,math.degrees(t),top)
   pts.append((p.x,p.y,p.z,(r-taper*k/10)*(.55+.45*top)))
  pipe(mat,pts,n=10,steps=2)
def band_(mat,z,h,off,a0,a1,thick=.7,n=22):
 rings=[]
 for i in range(n+1):
  a=radians(a0+(a1-a0)*i/n);p=lambda o,zz:((9.1+o)*sin(a),.1-(10.2+o)*cos(a),zz)
  rings.append([p(off+thick,z-h),p(off+thick,z+h),p(off,z+h),p(off,z-h)])
 skin(mat,rings,False)
def cloth(mat,rows,thick=.55,n=24,p=.9):
 rings=[]
 for z,cy,W,D,b0,b1 in curve(rows,2):
  outer=[];inner=[]
  for i in range(n+1):
   a=radians(b0+(b1-b0)*i/n)
   for ring,o in((outer,0),(inner,thick)):ring.append(((W-o)*powr(sin(a),p),cy-(D-o)*powr(cos(a),p),z))
  rings.append(outer+inner[::-1])
 skin(mat,rings)
"""

def head(job, hair, calls, jaw=(1, 1), grin=False, earring=False):
    """Open face with a new hairstyle. `hair` defines functions, `calls` invokes them inside face()."""
    job.swap(" curls(A)\n", "".join(f" {c}\n" for c in calls))
    job.swap("if not P:face()\nif P:\n assign('02 • Cowl','Head')",
             f"face()\nF_=batch['02 • Face'][0]\nfor i,(x,y,z) in enumerate(F_):F_[i]=(x*({jaw[0]} if z<1.66 else {jaw[1]}),y,z)\nif False:\n assign('02 • Cowl','Head')")
    job.swap("def face():", HELPERS + hair + "\ndef face():")
    if not earring:
        job.swap("  orb('silver',(s*9.7,-1.75,164.9),(.53,.52,.55))\n", "")
    if grin:
        job.swap(" for s in [-1,1]:orb('lip',", " if False:orb('lip',")
        job.swap(" pipe('ink',[(-3.2,-10.27,163.3,.07)", GRIN + "pipe('ink',[(-3.2,-10.27,163.3,.07)")

def emblem(job, code):
    job.swap(LIGHTNING, code)

def armour(job, shoulders=False, vambraces=False, legs=True, boots=True):
    if shoulders: job.swap(" if A:\n  L('seal',[(132.8,27.5", " if True:\n  L('seal',[(132.8,27.5")
    if vambraces: job.swap("  if A:\n   L('blade',[(99,34.6", "  if True:\n   L('blade',[(99,34.6")
    if legs: job.swap(" if not A:\n  # asymmetrical pleats", " if False:\n  # asymmetrical pleats")
    if boots: job.swap(" if A:\n  boot('iron',[(14,21,-.66", " if True:\n  boot('iron',[(14,21,-.66")
    job.swap("T(hand if not (P and j==2) else 'skin',", "T(hand,")
    job.swap("T('skin' if C or (P and k==2) else", "T('skin' if C else")
