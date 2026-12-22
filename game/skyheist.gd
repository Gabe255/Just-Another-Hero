extends "res://job.gd"
## They did not crack the vault. They took the vault. Cut it loose, catch it, bring it home, and mind the guys in suits.
const TITLE="Flying bank vault"
const ALERT="SKY HEIST   /   A helicopter just pulled the vault out of Westbrook Savings."
const SHORT="stolen vault"
const DONE="WITHDRAWAL DENIED!"
const PAGE="SAFE HANDS"
const ROUTE=[Vector3(-40,0,40),Vector3(-40,0,-42),Vector3(40,0,-42),Vector3(40,0,40)]
const HOME=Vector3(-20,0,-52)
var bird
var rotor
var tail
var vault
var rope
var clamp_
var hp=8
var stage=0 # 0 flying, 1 falling, 2 carried, 3 the owners object
var goal=3
var way=Vector3.FORWARD
var gun=3.0
var v=Vector3.ZERO
var fumes

func begin():
 hp=[6,8,10][int(game.profile.data.get("difficulty",1))]
 bird=part("Copter")
 rotor=part("Rotor",bird)
 rotor.position=Vector3(0,3.02,-.2)
 tail=part("TailRotor",bird)
 tail.position=Vector3(.12,2.86,-5.98)
 bird.position=Vector3(40,33,-34)
 vault=part("Vault")
 vault.position=bird.position-Vector3.UP*11
 rope=game.block.box(self,Vector3.ZERO,Vector3(.16,1,.16),"22273a")
 clamp_=part("MechJoint")
 clamp_.scale=Vector3.ONE*.8
 for q in [Vector3(-20,.03,-52)]:
  for r in [[3.6,"ffd23c"],[2.9,"d9cdb2"]]:
   var d=events.keep(MeshInstance3D.new())
   add_child(d)
   d.mesh=CylinderMesh.new()
   d.mesh.height=.03
   d.mesh.top_radius=r[0]
   d.mesh.bottom_radius=r[0]
   d.position=q+Vector3.UP*(ground()+.04-r[0]*.006)
   d.material_override=game.smash.paint(r[1],true)

func ground():
 var h=hero.ray(HOME+Vector3.UP*12,HOME-Vector3.UP*3)
 return h.position.y if h else 0.0
func foes():return [clamp_.position] if stage==0 and done<=0 else []

func work(dt):
 rotor.rotate_y(26*dt)
 tail.rotate_x(40*dt)
 fly_shots(dt)
 match stage:
  0:
   fly(dt,9.5)
   # The vault swings behind the helicopter like the world's worst keychain.
   var hang=bird.position-way*(3.0+sin(clock*.9))-Vector3.UP*11+way.cross(Vector3.UP)*sin(clock*1.3)*1.6
   vault.position=vault.position.lerp(hang,1-exp(-dt*3))
   vault.rotation=Vector3(.12*sin(clock*1.1),vault.rotation.y+dt*.3,.12*cos(clock*.8))
   gun-=dt
   var gap=hero.position-bird.position
   if gun<=0 and gap.length()<46 and not hero.civilian:
    gun=[3.2,2.2,1.5][int(game.profile.data.get("difficulty",1))]
    throw(orb("ff5a5f",.32),bird.position+Vector3(0,.8,0),hero.position+Vector3.UP+hero.velocity*gap.length()/34.0,34.0,8,0.0)
    game.sfx.play("blast",1.5,-6)
   if clock>150:
    events.finish("fail","The vault left town. Somebody's going to need a very big can opener.")
    return
  1:
   v.y=maxf(v.y-dt*6,-5.4)
   vault.position+=v*dt
   vault.rotation.x+=dt*.5
   fly(dt,24)
   if vault.position.y<1.5:
    events.finish("fail","The vault hit the street and burst. It is raining money. Nobody is giving it back.")
    return
  2:
   fly(dt,24)
   vault.position=vault.position.lerp(hero.position+Vector3.UP*1.95,1-exp(-dt*24))
   vault.rotation=Vector3(sin(clock*2)*.03,lerp_angle(vault.rotation.y,hero.visual.rotation.y+PI,1-exp(-dt*2)),cos(clock*1.7)*.03)
   if fmod(clock,6)<dt:
    hero.velocity.y-=6
    hero.shake=.7
   if Vector2(hero.position.x-HOME.x,hero.position.z-HOME.z).length()<4.5 and hero.position.y<ground()+1.2:land()
  3:
   muscles.tick(dt)
   if events.stage==1:done=2.2
 var top=bird.position+Vector3.UP*.3
 var bottom=vault.position+Vector3.UP*3.7
 rope.visible=stage==0
 clamp_.visible=stage==0
 clamp_.position=bottom+Vector3.UP*.8
 clamp_.rotation.y=clock
 rope.position=(top+bottom)*.5
 rope.basis=Basis(Quaternion(Vector3.UP,(top-bottom).normalized()))*Basis.from_scale(Vector3(1,top.distance_to(bottom),1))

func fly(dt,speed):
 if not bird.visible:return
 if stage>0:
  bird.position+=(way+Vector3.UP*.35)*speed*dt
  bird.visible=bird.position.distance_to(hero.position)<170
  return
 var to=ROUTE[goal]-bird.position
 to.y=0
 if to.length()<14:goal=(goal+1)%ROUTE.size()
 way=way.slerp(to.normalized(),1-exp(-dt*1.2)).normalized() if way.dot(to.normalized())>-.98 else to.normalized()
 bird.position+=way*speed*dt
 bird.position.y=33+sin(clock*.7)*1.2
 bird.rotation=Vector3(.12,lerp_angle(bird.rotation.y,atan2(way.x,way.z),1-exp(-dt*2)),sin(clock)*.05)

func hit(kind):
 if stage!=0 or done>0:return false
 var p=clamp_.position
 if kind=="blast":
  if not aimed(p,44,.94):return false
  hero.fx.bolt(hero.visual.hand("R"),p,hero.origin==0)
 elif p.distance_to(hero.position+Vector3.UP)>3.4:return false
 hp-={"blast":1,"super":5}.get(kind,2)
 game.landed(p,"Blast" if kind=="blast" else "Slam")
 hero.fx.impact(p,1.0)
 for i in 4:game.smash.chip(p,Vector3(.16,.05,.12),"ff8a2e",game.smash.scatter()*5)
 if hp<=0:
  stage=1
  v=way*4+Vector3.UP*2
  fumes=smoke(bird,Vector3(0,2.6,-1),24,.2,1.3)
  game.sfx.play("boom",1.1)
  game.moments.moment(vault.position,12.0,"side")
  game.notify("It's loose! CATCH IT!")
 return true

func use_prompt(h):
 if stage==1:return "CATCH IT" if not h.civilian and h.position.distance_to(vault.position-Vector3.UP*.4)<5.4 else ""
 return super(h) if stage==3 else ""

func use(h):
 if stage!=1:
  super(h)
  return
 stage=2
 h.position=vault.position-Vector3.UP*1.95
 h.velocity=Vector3.DOWN*4
 h.flying=true
 h.haul=4.2
 h.shake=1.2
 game.sfx.play("heavy",.55,3)
 game.notify("Got it! Take it back to the plaza")

func land():
 stage=3
 hero.haul=0.0
 hero.carrying=false
 vault.position=Vector3(hero.position.x,ground(),hero.position.z)
 vault.rotation=Vector3.ZERO
 hero.position+=Vector3(0,.1,4.4)
 game.sfx.play("slam",.6,2)
 hero.shake=1.1
 hero.fx.impact(vault.position,3.0)
 var extra=[] if int(events.city.data.done.get("skyheist",0))==0 else ["shield","jet"]
 muscle(HOME+Vector3(0,0,9),["boss","brawler","shooter","kicker"]+extra,[],["The Suits"])
 muscles.thugs[0].n.say("That vault is a PERSONAL ITEM.",3.5)

func busy():return stage==2 or super()
func win():return "Every dollar back where it was. The bank gave you a pen."
func marker():
 if stage==0:return clamp_.position
 if stage==1:return vault.position+Vector3.UP
 return HOME+Vector3.UP*5 if stage==2 or crew_marker()==null else crew_marker()
func objective():
 if hero.civilian:return "Suit up at the booth"
 match stage:
  0:return "Break the clamp holding the vault"
  1:return "CATCH THE VAULT   /   %d m"%int(vault.position.y)
  2:return "Carry it back to City Hall plaza"
 return "The Suits want it back   /   %d left"%(muscles.standing().size() if muscles else 0)
