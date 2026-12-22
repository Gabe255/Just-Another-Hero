extends "res://job.gd"
## The news helicopter loses its engine over downtown. Get under it, take the weight, carry it to the stadium.
const TITLE="Falling news helicopter"
const ALERT="MAYDAY   /   News helicopter losing power over Central Plaza."
const SHORT="falling helicopter"
const DONE="NICE CATCH!"
const PAGE="HEAVIER THAN IT LOOKS"
const PITCH=Vector3(-82,0,0)
var bird
var rotor
var tail
var pilot
var spin=26.0
var stage=0
var sway=Vector3.ZERO
var last=Vector3.ZERO

func begin():
 bird=part("Copter")
 rotor=part("Rotor",bird)
 rotor.position=Vector3(0,3.02,-.2)
 tail=part("TailRotor",bird)
 tail.position=Vector3(.12,2.86,-5.98)
 bird.position=Vector3(-14,47,-60)
 smoke(bird,Vector3(0,2.7,-.9),30,.2,1.4)
 pilot=person(951,"News pilot",Vector3(0,.55,.95),bird)
 pilot.state="sit"
 pilot.say("Mayday! Mayday! We are the news! We should NOT be ON the news!",5)
 # A target painted on the pitch.
 for r in [[3.4,"ffd23c"],[2.6,"3f8a55"],[1.2,"ffd23c"]]:
  var d=events.keep(MeshInstance3D.new())
  add_child(d)
  d.mesh=CylinderMesh.new()
  d.mesh.height=.03
  d.mesh.top_radius=r[0]
  d.mesh.bottom_radius=r[0]
  d.position=PITCH+Vector3.UP*(ground()+.05-r[0]*.008)
  d.material_override=game.smash.paint(r[1],true)

func ground():
 var hit=hero.ray(PITCH+Vector3.UP*20,PITCH-Vector3.UP*4)
 return hit.position.y if hit else 0.0

func grip():return bird.position+Vector3.UP*.1

func work(dt):
 pilot.tick(dt)
 rotor.rotate_y(spin*dt)
 tail.rotate_x(spin*1.6*dt)
 if stage==0:
  spin=maxf(7,spin-dt*.2)
  bird.position.y-=dt*.52
  bird.position+=Vector3(sin(clock*.7),0,cos(clock*.5))*dt*1.4
  bird.rotation=Vector3(sin(clock*1.3)*.12,bird.rotation.y+dt*.55,cos(clock*1.1)*.16)
  if fmod(clock,8)<dt:pilot.say(["Any time now, hero!","I can see my HOUSE from here! It's getting CLOSER!","I just finished paying this thing off!"][randi()%3],3)
  if bird.position.y<5:events.finish("fail","The pilot wrestled it down in the plaza. Everyone walked away. Barely.")
  return
 # Riding on the hero's hands, swinging a little behind every move.
 var accel=(hero.velocity-last)/maxf(dt,.001)
 last=hero.velocity
 sway=sway.lerp(Vector3(clampf(accel.z*.006,-.3,.3),0,clampf(-accel.x*.006,-.3,.3)),1-exp(-dt*3))
 bird.position=bird.position.lerp(hero.position+Vector3.UP*1.92,1-exp(-dt*24))
 bird.rotation.x=lerpf(bird.rotation.x,sway.x+sin(clock*2)*.03,1-exp(-dt*5))
 bird.rotation.z=lerpf(bird.rotation.z,sway.z+cos(clock*1.7)*.03,1-exp(-dt*5))
 bird.rotation.y=lerp_angle(bird.rotation.y,hero.visual.rotation.y+PI,1-exp(-dt*2))
 spin=maxf(0,spin-dt*2)
 if fmod(clock,5.5)<dt:
  hero.velocity.y-=7 # a coughing engine lets go of a little more weight
  hero.shake=.8
  game.sfx.play("thud",.7)
 if over() and hero.position.y<ground()+1.0:
  stage=2
  done=3.2
  hero.carrying=false
  hero.haul=0.0
  bird.position=Vector3(hero.position.x,ground(),hero.position.z)
  hero.position+=hero.visual.global_basis.x*3.4
  bird.rotation=Vector3(0,bird.rotation.y,0)
  game.sfx.play("slam",.9)
  hero.fx.impact(bird.position,3.0)
  game.moments.moment(bird.position+Vector3.UP*2,12.0,"side")
  pilot.say("I'm alive! Are we LIVE? Tell me we're live!",3)

func over():return Vector2(hero.position.x-PITCH.x,hero.position.z-PITCH.z).length()<17

func use_prompt(h):
 return "Take the weight" if stage==0 and not h.civilian and h.position.distance_to(grip()-Vector3.UP*1.6)<3.6 else ""

func use(h):
 stage=1
 h.position=bird.position-Vector3.UP*1.92
 h.velocity=Vector3.DOWN*5
 h.flying=true
 last=h.velocity
 game.sfx.play("heavy",.6,2)
 hero.shake=1.0
 hero.haul=4.6
 pilot.say("We stopped falling. Why did we stop falling?",3)
 game.moments.moment(bird.position,10.0,"side")

func busy():return stage==1
func win():return "Helicopter down safe on the pitch. The pilot filmed the whole thing."
func marker():return bird.position-Vector3.UP if stage==0 else PITCH+Vector3.UP*4
func objective():
 if hero.civilian:return "Suit up at the booth"
 if stage==0:return "Get under the helicopter and lift   /   %d m up"%int(bird.position.y)
 return "Carry it to the stadium" if not over() else "Set it down gently"
