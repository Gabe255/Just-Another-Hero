"""Shared clip set for every character on the shared hero skeleton.
Keys are rotations in the rest rig's axes (degrees): +x leans spine/head forward and swings
limbs back; -x lifts arms/legs forward and bends elbows; +x on Leg bends the knee.
y on arms: -s*a raises the arm out to the side. Clips key the whole body every keyframe so
they never inherit pose from another clip. Any exported GLB carries all of them; the locked
protagonists share the skeleton, so Godot can play these clips on them unchanged.
"""
ANCHOR = "rig.animation_data.action=idle;scene.frame_set(1)\n"

CLIPS = r'''
BODY=['Hips','Spine','Spine1','Spine2','Neck','Head']+[n+side(s) for s in (-1,1) for n in ('Shoulder','UpperArm','ForeArm','Hand','UpLeg','Leg','Foot')]
def pose(f,p,drop=0):
 for j in BODY:key(j,f,*p.get(j,(0,0,0)))
 q=rig.pose.bones['Hips']
 q.location=q.bone.matrix_local.to_3x3().inverted()@V((0,0,drop*.01))
 q.keyframe_insert('location',frame=f)
def both(p,n,fn):
 for s in (-1,1):p[n+side(s)]=fn(s)
def gait(name,period,legs,knee,arms,elbow,lean,bob):
 action(name)
 for i in range(9):
  t=i/8*2*pi;f=1+round(i*period/8);p={}
  for s in (-1,1):
   ph=t if s>0 else t+pi
   p['UpLeg'+side(s)]=(-legs*sin(ph),0,0)
   p['Leg'+side(s)]=(knee*max(0,sin(ph+1.1))+6,0,0)
   p['Foot'+side(s)]=(-8*max(0,sin(ph-.6)),0,13*s)
   p['UpperArm'+side(s)]=(arms*sin(ph),-s*4,0)
   p['ForeArm'+side(s)]=(-elbow,0,0)
  p['Spine']=(lean,0,3*sin(t));p['Spine2']=(0,0,-5*sin(t));p['Head']=(-lean*.5,0,2*sin(t))
  pose(f,p,-bob*abs(cos(t)))
gait('Walk',32,24,38,16,14,3,1.6)
gait('Run',20,42,85,42,85,14,4)
guard=lambda p:(both(p,'UpperArm',lambda s:(-35,s*12,0)),both(p,'ForeArm',lambda s:(-115,s*25,0)))
action('Punch')
for f,reach,turn in [(1,0,0),(5,-.25,-10),(9,1,22),(12,1,22),(17,0,0)]:
 p={};guard(p)
 p['UpperArm.R']=(-35-55*max(0,reach),-12,0) if reach>0 else (-35+15*reach,-12,0)
 p['ForeArm.R']=(-115+110*max(0,reach),-25+20*max(0,reach),0)
 p['Spine1']=(4,0,turn);p['Head']=(0,0,-turn*.6)
 both(p,'UpLeg',lambda s:(-10*s,0,0));both(p,'Leg',lambda s:(14,0,0))
 pose(f,p,-2)
action('Kick')
for f,k in [(1,0),(6,.4),(10,1),(14,1),(20,0)]:
 p={};guard(p)
 p['UpLeg.R']=(-85*k,0,0);p['Leg.R']=(70*(1-k)*(k>0)+5,0,0)
 p['UpLeg.L']=(6*k,0,0);p['Leg.L']=(12*k,0,0);p['Spine']=(-14*k,0,0)
 pose(f,p,-2*k)
action('Hit')
for f,a in [(1,0),(3,1),(7,.7),(13,0)]:
 p={'Spine':(-12*a,0,6*a),'Spine2':(-8*a,0,0),'Head':(-22*a,0,-8*a)}
 both(p,'UpperArm',lambda s:(10*a,-s*22*a,0));both(p,'ForeArm',lambda s:(-30*a,0,0))
 both(p,'Leg',lambda s:(10*a,0,0))
 pose(f,p,-2*a)
action('Cheer')
for i in range(5):
 f=1+i*6;v=abs(sin(i*pi/2))
 p={'Spine2':(-4,0,0),'Head':(-8,0,0)}
 both(p,'UpperArm',lambda s:(-10,-s*(150+12*v),0));both(p,'ForeArm',lambda s:(-15-20*v,0,0))
 both(p,'Leg',lambda s:(8*v,0,0));both(p,'UpLeg',lambda s:(-4*v,0,0))
 pose(f,p,-2*v)
action('Cower')
for f,a in [(1,0),(6,1),(14,.92),(20,1),(26,.94)]:
 p={'Spine':(18*a,0,0),'Spine1':(12*a,0,0),'Head':(18*a,0,0)}
 both(p,'UpperArm',lambda s:(-70*a,s*28*a,0));both(p,'ForeArm',lambda s:(-125*a,s*20*a,0))
 both(p,'UpLeg',lambda s:(-38*a,0,0));both(p,'Leg',lambda s:(62*a,0,0));both(p,'Foot',lambda s:(-22*a,0,13*s))
 pose(f,p,-12*a)
action('Talk')
for i in range(5):
 f=1+i*12;v=sin(i*pi/2)
 p={'Head':(3*v,0,-5*v),'Spine2':(0,0,3*v)}
 both(p,'UpperArm',lambda s:(-8-6*(v*s>0),s*4,0));both(p,'ForeArm',lambda s:(-55-25*max(0,v*s),s*30,0))
 both(p,'Hand',lambda s:(0,0,-20*s))
 pose(f,p)
action('Fly')
for i in range(5):
 f=1+i*12;v=sin(i*pi/2)
 p={'Spine':(28,0,0),'Spine1':(8,0,0),'Head':(-30,0,0)}
 both(p,'UpperArm',lambda s:(32+3*v,s*8,0));both(p,'ForeArm',lambda s:(-8,0,0))
 both(p,'UpLeg',lambda s:(14+4*v*s,0,0));both(p,'Leg',lambda s:(16-4*v*s,0,0));both(p,'Foot',lambda s:(35,0,0))
 pose(f,p,2*v)
'''

DIRECTOR = r'''
# The Director's performance set. Idle: composed, hands clasped behind the back.
def behind(p):
 both(p,'UpperArm',lambda s:(26,s*10,0));both(p,'ForeArm',lambda s:(30,s*62,0));both(p,'Hand',lambda s:(0,0,s*30))
idle.fcurves.clear();rig.animation_data.action=idle
for i in range(5):
 f=1+i*18;v=sin(i*pi/2);p={'Spine2':(-1.5*v,0,0),'Head':(-2-1*v,0,1.5*v)};behind(p)
 both(p,'Foot',lambda s:(0,0,11*s));pose(f,p)
action('Stroll')
for i in range(9):
 t=i/8*2*pi;f=1+i*5;p={'Head':(-2,0,0)};behind(p)
 for s in (-1,1):
  ph=t if s>0 else t+pi
  p['UpLeg'+side(s)]=(-20*sin(ph),0,0);p['Leg'+side(s)]=(30*max(0,sin(ph+1.1))+4,0,0);p['Foot'+side(s)]=(-6*max(0,sin(ph-.6)),0,11*s)
 p['Spine']=(-2,0,2*sin(t));pose(f,p,-1*abs(cos(t)))
action('Bow')
for f,a in [(1,0),(12,1),(26,1),(38,0)]:
 p={'Spine':(22*a,0,0),'Spine1':(16*a,0,0),'Spine2':(10*a,0,0),'Head':(8*a,0,0)}
 p['UpperArm.L']=(26,10,0);p['ForeArm.L']=(30,62,0);p['Hand.L']=(0,0,30)
 p['UpperArm.R']=(-38*a,14*a,0);p['ForeArm.R']=(-100*a,-55*a,0)
 both(p,'UpLeg',lambda s:(-6*a,0,0))
 pose(f,p)
action('HatTip')
for f,a,n in [(1,0,0),(10,1,0),(16,1,1),(24,1,0),(34,0,0)]:
 p={'Head':(10*n-2,0,0)}
 p['UpperArm.L']=(26,10,0);p['ForeArm.L']=(30,62,0);p['Hand.L']=(0,0,30)
 p['UpperArm.R']=(-82*a,-24*a,0);p['ForeArm.R']=(-118*a,-30*a,0);p['Hand.R']=(0,0,20*a)
 pose(f,p)
action('Applause')
for i in range(9):
 f=1+i*5;c=i%2
 p={'Head':(4,0,0)}
 both(p,'UpperArm',lambda s:(-40,s*14,0));both(p,'ForeArm',lambda s:(-75,s*(44+10*c),0));both(p,'Hand',lambda s:(0,0,-s*40))
 pose(f,p)
action('Summon')
for f,a in [(1,0),(14,.6),(24,1),(40,1),(52,0)]:
 p={'Spine':(-6*a,0,0),'Head':(-10*a,0,0)}
 both(p,'UpperArm',lambda s:(-75*a,-s*45*a,0));both(p,'ForeArm',lambda s:(-20*a,0,0));both(p,'Hand',lambda s:(-30*a,0,0))
 pose(f,p)
'''

HERO = r'''
# Powered heroes: energy blast, superhero landing, hover, teleport.
action('Blast')
for f,a in [(1,0),(6,.4),(10,1),(18,1),(26,0)]:
 p={'Spine':(-6*a,0,0),'Head':(-4*a,0,0)}
 both(p,'UpperArm',lambda s:(-82*a,s*10*a,0));both(p,'ForeArm',lambda s:(-12*a,0,0));both(p,'Hand',lambda s:(72*a,0,0))
 p['UpLeg.L']=(-18*a,0,0);p['Leg.L']=(18*a,0,0);p['UpLeg.R']=(14*a,0,0);p['Leg.R']=(8*a,0,0)
 pose(f,p,-3*a)
action('Land')
for f,a in [(1,0),(4,1),(16,1),(28,0)]:
 p={'Spine':(30*a,0,0),'Spine1':(12*a,0,0),'Head':(-28*a,0,0)}
 p['UpLeg.L']=(-85*a,0,0);p['Leg.L']=(100*a,0,0);p['Foot.L']=(-15*a,0,13)
 p['UpLeg.R']=(-5*a,0,0);p['Leg.R']=(112*a,0,0);p['Foot.R']=(30*a,0,-13)
 p['UpperArm.R']=(-25*a,4*a,0);p['ForeArm.R']=(-8*a,0,0)
 p['UpperArm.L']=(20*a,-30*a,0);p['ForeArm.L']=(-20*a,0,0)
 pose(f,p,-42*a)
action('Hover')
for i in range(5):
 f=1+i*12;v=sin(i*pi/2)
 p={'Spine':(4,0,0),'Head':(-3,0,0)}
 both(p,'UpperArm',lambda s:(-6,-s*(24+3*v),0));both(p,'ForeArm',lambda s:(-18,0,0))
 both(p,'UpLeg',lambda s:(-6-4*v*s,0,0));both(p,'Leg',lambda s:(18+6*v*s,0,0));both(p,'Foot',lambda s:(30,0,0))
 pose(f,p,3*v)
action('Teleport')
for f,a,b_ in [(1,0,0),(8,1,0),(12,1,.2),(16,0,1),(24,0,0)]:
 p={'Spine':(26*a-8*b_,0,0),'Head':(-14*a,0,0)}
 both(p,'UpperArm',lambda s:(-60*a+20*b_,s*30*a-s*70*b_,0));both(p,'ForeArm',lambda s:(-110*a,s*20*a,0))
 both(p,'UpLeg',lambda s:(-50*a,0,0));both(p,'Leg',lambda s:(85*a,0,0))
 pose(f,p,-22*a+4*b_)
'''

PEDESTRIAN = r'''
action('Wave')
for i in range(7):
 f=1+i*5;w=(1 if i%2 else -1)*(i not in(0,6))
 p={'Head':(-4,0,-6)}
 p['UpperArm.R']=(-25,95*(i not in(0,6)),0);p['ForeArm.R']=(-75,25*w,0)
 pose(f,p)
action('Phone')
for f,a in [(1,0),(10,1),(40,1)]:
 p={'Head':(4*a,8*a,-6*a),'Spine2':(2*a,0,0)}
 p['UpperArm.R']=(-35*a,50*a,0);p['ForeArm.R']=(-150*a,0,0);p['Hand.R']=(0,0,-20*a)
 p['UpperArm.L']=(0,0,0)
 pose(f,p)
'''

FLIGHT = r'''
# True flyers (Daybreak): the Hips key tilts the whole body horizontal, so the game needs no extra tilt.
action('TakeOff')
for f,c,u in [(1,0,0),(8,1,0),(12,0,1),(20,0,1.3)]:
 p={'Spine':(24*c-6*u,0,0),'Head':(-14*c-8*u,0,0)}
 both(p,'UpperArm',lambda s:(30*c-150*u,-s*(10*c+12*u),0));both(p,'ForeArm',lambda s:(-30*c-10*u,0,0))
 both(p,'UpLeg',lambda s:(-50*c+6*u,0,0));both(p,'Leg',lambda s:(90*c+10*u,0,0));both(p,'Foot',lambda s:(-20*c+40*u,0,13*s*(1-u)))
 pose(f,p,-26*c+30*u)
def cruise(name,period,tilt,fist):
 action(name)
 for i in range(5):
  f=1+i*period//4;v=sin(i*pi/2)
  p={'Hips':(tilt,0,2*v),'Spine':(4,0,0),'Head':(-tilt*.7,0,0)}
  p['UpperArm.R']=(-160*fist+8*(1-fist),-6*fist,0);p['ForeArm.R']=(-6,0,0);p['Hand.R']=(10*fist,0,0)
  p['UpperArm.L']=(-160*fist if fist>1.5 else 12,6,0);p['ForeArm.L']=(-10,0,0)
  both(p,'UpLeg',lambda s:(6+3*v*s,0,0));both(p,'Leg',lambda s:(14-6*v*s,0,0));both(p,'Foot',lambda s:(45,0,0))
  pose(f,p,4*v)
cruise('FlyForward',48,72,1)
cruise('FlyFast',24,84,2)
'''

ROBBER = r'''
# Armed robbers: pistol in the right hand (welded to Hand.R). Hand.R x cancels the arm so the barrel stays level.
def low(p):p['UpperArm.R']=(-10,0,0);p['ForeArm.R']=(-40,0,0);p['Hand.R']=(85,0,0)
def grab(p):p['UpperArm.R']=(24,-8,0);p['ForeArm.R']=(-4,-34,0);p['Hand.R']=(10,0,-30)
action('GunIdle')
for i in range(5):
 f=1+i*18;v=sin(i*pi/2)
 p={'Head':(1*v,0,-2*v),'Spine2':(-1*v,0,0)}
 low(p)
 p['UpperArm.L']=(-2*v,-1,0);p['ForeArm.L']=(-6,0,0)
 both(p,'Foot',lambda s:(0,0,13*s));pose(f,p)
def aim(p,kick=0):
 p['Spine1']=(0,0,-8);p['Head']=(0,0,8)
 p['UpperArm.R']=(-84,-4,0);p['ForeArm.R']=(-6-14*kick,0,0);p['Hand.R']=(90-12*kick,0,0)
 p['UpperArm.L']=(-72,-26,0);p['ForeArm.L']=(-38,-40,0);p['Hand.L']=(60,0,0)
 p['UpLeg.L']=(-12,0,0);p['Leg.L']=(14,0,0);p['UpLeg.R']=(10,0,0);p['Leg.R']=(6,0,0)
action('Aim')
for f,d in [(1,0),(24,.6),(48,0)]:
 p={};aim(p);p['Spine']=(d,0,0);pose(f,p,-2)
action('Shoot')
for f,k in [(1,0),(2,1),(5,.3),(9,0)]:
 p={};aim(p,k);p['Spine2']=(-4*k,0,0);pose(f,p,-2)
# Draw: hand reaches the holster by frame 7 (game moves the prop GunHolster -> GunHand there), ends in GunIdle.
action('Draw')
for f,st in [(1,0),(7,1),(10,2),(16,3)]:
 p={}
 if st==1:grab(p)
 elif st==2:p['UpperArm.R']=(-4,-6,0);p['ForeArm.R']=(-60,-10,0);p['Hand.R']=(70,0,-10)
 elif st==3:low(p)
 pose(f,p)
# Holster: reverse; prop goes GunHand -> GunHolster at frame 10.
action('Holster')
for f,st in [(1,3),(6,2),(10,1),(16,0)]:
 p={}
 if st==1:grab(p)
 elif st==2:p['UpperArm.R']=(-4,-6,0);p['ForeArm.R']=(-60,-10,0);p['Hand.R']=(70,0,-10)
 elif st==3:low(p)
 pose(f,p)
action('Surrender')
for f,a in [(1,0),(8,1),(20,.95),(32,1)]:
 p={'Head':(6*a,0,0),'Spine':(3*a,0,0)}
 both(p,'UpperArm',lambda s:(-10*a,-s*100*a,0));both(p,'ForeArm',lambda s:(0,-s*72*a,0));both(p,'Hand',lambda s:(0,0,-s*20*a))
 pose(f,p)
'''

POSES = r'''
if 'poses' in args:
 import os
 d=os.environ['POSE_DIR'];view(float(os.environ.get('POSE_VIEW','.5')));res(330,600)
 only=os.environ.get('POSE_ONLY','').split(',')
 for a in b.data.actions:
  if only!=[''] and a.name not in only:continue
  rig.animation_data.action=a
  lo,hi=a.frame_range
  for k,fr in enumerate((lo,(lo+hi)/2) if a.name not in('Idle',) else (lo,)):
   scene.frame_set(int(fr));scene.render.filepath=f"{d}/{model}_{a.name}_{k}.png";O.render.render(write_still=True)
'''

def add(job, extra=""):
    # Idle keys no Hips tilt, so clear whatever pose the last clip left behind.
    job.before(ANCHOR, CLIPS + extra + "for q in rig.pose.bones:q.matrix_basis.identity()\n")
    job.src += POSES
