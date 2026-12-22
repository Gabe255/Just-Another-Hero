extends "res://job.gd"
## Four drums of slime on one clock. Grab one, fly it high, let it go, enjoy the fireworks, do it again.
const TITLE="Slime bombs"
const ALERT="COUNTDOWN   /   The Neon Rats hid four slime bombs around Westbrook."
const SHORT="slime bombs"
const DONE="CITY STILL CLEAN!"
const PAGE="FOUR FOR FOUR"
const SPOTS=[Vector3(-10.6,0,26),Vector3(10.8,0,-26),Vector3(-34,0,10),Vector3(33.5,0,-8)]
const HIGH=34.0
var bombs=[] # {n, state: set, held, up, gone, v}
var left=120.0
var beep=0.0

func begin():
 left=[150,120,95][int(game.profile.data.get("difficulty",1))]
 for p in SPOTS:
  var at=hero.ray(p+Vector3.UP*2.4,p-Vector3.UP*2)
  var n=part("PaintBomb")
  n.position=at.position if at else p
  n.scale=Vector3.ONE*1.25
  bombs.append({"n":n,"state":"set","v":Vector3.ZERO})

func todo():return bombs.filter(func(b):return b.state in ["set","held"])
func held():
 for b in bombs:if b.state=="held":return b
 return null
func near():
 var out=null
 for b in bombs:
  if b.state=="set" and b.n.position.distance_to(hero.position)<2.3:out=b
 return out

func work(dt):
 left-=dt
 beep-=dt
 if beep<=0 and not todo().is_empty():
  beep=clampf(left/60.0,.25,1.2)
  game.sfx.play("alert",1.9,-14)
  for b in todo():b.n.scale=Vector3.ONE*1.42
 for b in bombs:
  b.n.scale=b.n.scale.lerp(Vector3.ONE*1.25,1-exp(-dt*7))
  if b.state=="held":
   b.n.position=hero.position+Vector3(0,1.25,0)-hero.visual.global_basis.z*-.5
   b.n.rotation.y=hero.visual.rotation.y
  elif b.state=="up":
   b.v.y-=9*dt
   b.n.position+=b.v*dt
   b.n.rotation+=Vector3(3,1,2)*dt
   if b.v.y<3:pop(b)
 if left<=0 and not todo().is_empty():
  for b in todo():pop(b)
  events.finish("fail","SPLAT. Half of Westbrook is lime green. The Rats are calling it art.")

func pop(b):
 b.state="gone"
 var p=b.n.position
 b.n.hide()
 game.sfx.play("boom",1.4)
 hero.fx.impact(p,5.0)
 hero.shake=maxf(hero.shake,.5)
 for i in 34:game.smash.chip(p,Vector3.ONE*randf_range(.14,.34),["b8ff3c","ff4fa0","3cf0ff","ffd23c"][i%4],Vector3(randf_range(-1,1),randf_range(-.6,1),randf_range(-1,1)).normalized()*randf_range(6,15),true,2.6)
 if left>0 and todo().is_empty():
  done=2.6
  game.sfx.play("success")

func use_prompt(h):
 if done>0:return ""
 if held():return "Let it fly!" if h.position.y>HIGH else ""
 return "Grab the bomb" if near() and not h.civilian else ""

func use(h):
 var b=held()
 if b:
  b.state="up"
  b.v=Vector3.UP*17+h.velocity*.3
  h.carrying=false
  game.sfx.play("swing",.8)
  return
 b=near()
 if b==null:return
 b.state="held"
 game.sfx.play("land",1.4)
 if todo().size()==SPOTS.size():game.notify("Fly it above the rooftops and let go!")

func busy():return held()!=null
func win():return "Four bombs, zero slime. People thought it was a holiday."
func marker():
 if held():return hero.position+Vector3.UP*12
 var best=null
 for b in bombs:
  if b.state=="set" and (best==null or b.n.position.distance_to(hero.position)<best.distance_to(hero.position)):best=b.n.position
 return best+Vector3.UP*1.6 if best!=null else hero.position+Vector3.UP*8
func objective():
 if hero.civilian:return "Suit up at the booth"
 if done>0:return "All clear"
 return "%s   /   %d left   /   %d:%02d"%["Higher! %d of %d m"%[int(hero.position.y),int(HIGH)] if held() and hero.position.y<=HIGH else ("Let it go!" if held() else "Find the slime bombs"),todo().size(),int(left)/60,int(left)%60]
