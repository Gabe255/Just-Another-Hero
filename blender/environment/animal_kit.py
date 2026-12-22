"""Pigeons and dogs. Run blender -b -t 3 -P blender/environment/animal_kit.py. Shares the drawing helpers of build_kit.py.
Every part faces +Z. Dog parts sit on their joints: leg hangs from the hip, head turns at the neck, tail at the root.
"""
from pathlib import Path
src=(Path(__file__).resolve().parent/'build_kit.py').read_text()
exec(src[:src.index('# Compact cab and long-roof')])
def tube(rows,c,n=10):
    """Rows of z, centre y, half width, half height."""
    loft([[(w*cos(tau*j/n),y+h*sin(tau*j/n),z) for j in range(n)] for z,y,w,h in rows],c)
GREY="8f9bb8";DARK="4a5273";NECK="2f8f86";PINK="ff8f6a"
def bird(fly):
    tube([(-.2,.15,.03,.012),(-.12,.155,.055,.03),(-.02,.165,.085,.075),(.07,.185,.08,.08),(.12,.21,.05,.06)],GREY)
    tube([(-.3,.142,.055,.008),(-.24,.146,.05,.012),(-.16,.15,.045,.02)],DARK,8)
    bar((0,.19,.09),(0,.27,.135),.052,NECK,9,.04);bar((0,.235,.112),(0,.262,.13),.0475,"8a4fa8",9,.043)
    oval(0,.295,.15,.042,.042,.048,GREY,9)
    bar((0,.288,.19),(0,.279,.232),.014,I,6,.003);oval(0,.298,.194,.014,.01,.012,C,6)
    for s in [-1,1]:oval(s*.037,.304,.166,.009,.011,.011,"ff7a35",6)
    for s in [-1,1]:
        if fly:
            rows=[(.05,.09,.1,.02),(.2,.11,-.02,.016),(.34,.09,-.07,.01),(.46,.0,-.1,.005)]
            loft([[(s*x,.2+t,a),(s*x,.2+t,b),(s*x,.2-t,b),(s*x,.2-t,a)] for x,a,b,t in rows],"cdd6e8")
            loft([[(s*x,.2+t*1.5,a),(s*x,.2+t*1.5,b),(s*x,.2-t*1.5,b),(s*x,.2-t*1.5,a)] for x,a,b,t in [(.2,-.0,-.035,.016),(.34,-.04,-.085,.01),(.47,-.06,-.11,.006)]],DARK)
        else:
            loft([[(s*.075,.21,.06),(s*.09,.17,.06),(s*.083,.13,.05)],[(s*.088,.215,-.05),(s*.1,.17,-.05),(s*.09,.13,-.05)],[(s*.03,.18,-.21),(s*.045,.165,-.21),(s*.035,.15,-.2)]],"a9b4cc")
            for z in [-.04,-.1]:box(s*.093,.17,z,.02,.07,.022,DARK)
            bar((s*.03,.1,.02),(s*.03,.012,.03),.008,PINK,5)
            for a in [-.5,0,.5]:bar((s*.03,.008,.03),(s*.03+.04*sin(a),.006,.03+.045*cos(a)),.006,PINK,4)
start();bird(False);finish("Pigeon")
start();bird(True);finish("PigeonFly")

F="*ffffff";L="fff1cf"
start()
tube([(-.33,.45,.06,.07),(-.28,.45,.115,.12),(-.1,.46,.12,.125),(.12,.46,.14,.15),(.27,.48,.125,.15),(.33,.5,.08,.1)],F,12)
tube([(.1,.4,.1,.09),(.22,.4,.115,.12),(.335,.45,.075,.09),(.36,.47,.03,.04)],L,12)
finish("DogBody")
start()
bar((0,-.06,-.05),(0,.05,.04),.105,F,12,.1)
bar((0,-.035,-.03),(0,-.005,-.005),.116,"e94451",14,.114)                      # collar
bar((0,-.1,.085),(0,-.115,.09),.03,"+ffd23c",10)
oval(0,.13,.08,.135,.125,.13,F,12)
tube([(.1,.095,.085,.075),(.2,.085,.068,.056),(.265,.085,.05,.042),(.28,.09,.02,.02)],L,10)
oval(0,.118,.272,.034,.024,.022,I,8)
box(0,.052,.225,.07,.012,.09,I);oval(0,.046,.235,.026,.012,.045,"ff7d8c",8)
for s in [-1,1]:
    oval(s*.066,.158,.188,.02,.026,.015,I,8);oval(s*.06,.168,.202,.007,.008,.005,"ffffff",6)
    oval(s*.056,.2,.178,.02,.01,.012,L,6)
    loft([[(s*.05,.21,.09),(s*.13,.19,.08),(s*.13,.19,.03),(s*.05,.21,.04)],[(s*.085,.27,.075),(s*.13,.265,.07),(s*.13,.265,.05),(s*.085,.27,.05)],[(s*.112,.325,.07),(s*.12,.32,.068),(s*.12,.32,.06),(s*.112,.325,.06)]],F)
    loft([[(s*.07,.215,.092),(s*.115,.2,.085),(s*.115,.2,.08),(s*.07,.215,.084)],[(s*.108,.29,.077),(s*.114,.288,.075),(s*.114,.288,.07),(s*.108,.29,.07)]],"ff9f8c")
finish("DogHead")
start()
bar((0,.04,0),(0,-.17,.012),.06,F,9,.04);bar((0,-.16,.012),(0,-.33,0),.041,L,9,.036)
tube([(-.045,-.375,.03,.02),(-.02,-.36,.045,.04),(.04,-.362,.047,.036),(.075,-.372,.03,.022)],L,8)
finish("DogLeg")
start()
pts=[(0,0,0,.034),(0,.1,-.07,.05),(0,.2,-.05,.052),(0,.24,.03,.04),(0,.21,.075,.018)]
for a,b in zip(pts,pts[1:]):bar(a[:3],b[:3],a[3],F,9,b[3])
finish("DogTail")
bpy.ops.export_scene.gltf(filepath=str(root/'game/assets/city/Animals.glb'),export_format='GLB',export_yup=True,export_animations=False,**({'export_vertex_color':'ACTIVE'} if bpy.app.version>=(4,2,0) else {'export_colors':True}))
