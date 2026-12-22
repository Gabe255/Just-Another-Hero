extends Node3D
## Base for the big emergencies. events.gd owns the lifecycle and asks the job everything else.
const NPC=preload("res://npc.gd")
# Each job defines TITLE, ALERT, SHORT, DONE and PAGE.
var events
var hero
var game
var clock=0.0
var done=0.0 # counts down once the danger is over

func setup(e):
 events=e
 hero=e.city.hero
 game=e.city.game
 begin()

func begin():pass
func tick(dt):
 clock+=dt
 if done>0:
  done-=dt
  if done<2.0:hero.release()
  if done<=0:events.finish("success",win())
  return
 work(dt)
func work(_dt):pass
func win():return "Everyone is safe."
func marker():return global_position
func objective():return ""
func use_prompt(_h):return muscles.use_prompt() if muscles else ""
func use(_h):if muscles:muscles.use()
func hit(_kind):return false
func busy():return muscles!=null and muscles.held!=null # both hands taken
func danger():return [muscles.center,9.0] if muscles and not muscles.quiet and not muscles.standing().is_empty() else []

# Hired muscle: the same crews as the street fights, running inside a bigger job.
var muscles=null
func muscle(at,roster,beats=[]):
 muscles=preload("res://gang.gd").new()
 events.keep(muscles)
 events.add_child(muscles)
 events.stage=0
 muscles.setup(events,at,roster,beats)
 events.gang=muscles

func crew_marker():
 return muscles.targets()[0]+Vector3.UP*1.3 if muscles and not muscles.standing().is_empty() else null

func part(id,parent=self):
 var n=game.block.borough.prop(id)
 parent.add_child(n)
 return n

func person(seed_id,id,p,parent=self):
 var n=NPC.new()
 parent.add_child(n)
 n.setup(seed_id,id)
 n.said.connect(events.city.speak)
 n.position=p
 n.state="react"
 n.timer=1e9
 return n

func smoke(parent,p,amount=22,dark=.3,size=1.0):
 var s=CPUParticles3D.new()
 parent.add_child(s)
 s.position=p
 s.amount=amount if not game.lite() else amount/2
 s.lifetime=2.6
 s.direction=Vector3.UP
 s.spread=22
 s.initial_velocity_min=1.4
 s.initial_velocity_max=2.8
 s.gravity=Vector3(0,.7,0)
 s.scale_amount_min=.5*size
 s.scale_amount_max=1.6*size
 var ball=SphereMesh.new()
 ball.radius=.32
 ball.height=.64
 ball.radial_segments=8
 ball.rings=4
 ball.material=StandardMaterial3D.new()
 ball.material.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
 ball.material.albedo_color=Color(dark,dark*1.03,dark*1.15,.62)
 ball.material.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
 s.mesh=ball
 return s

# Where the hero is looking, for aiming blasts at things that are not enemies.
func aimed(at,reach,cone=.9):
 var gap=at-hero.position-Vector3.UP*1.4
 return gap.length()<reach and (gap.length()<3 or gap.normalized().dot(-hero.pivot.global_basis.z)>cone)
