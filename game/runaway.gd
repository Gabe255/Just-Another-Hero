extends "res://job.gd"
## The elevated train has no brakes. Stand on the track and stop it before the end of the line.
const TITLE="Runaway elevated train"
const ALERT="RUNAWAY   /   Westbrook elevated has no brakes and a full car."
const SHORT="runaway train"
const DONE="TRAIN STOPPED!"
const PAGE="END OF THE LINE"
var top=24.0 # police can get dispatch to cut some of the power
const NOSE=15.1 # centre of the train to its front
const END=112.0
var street
var pace=9.0
var x=-60.0
var held=false
var riders=[]

func begin():
 street=events.city.block.district
 x=minf(street.train.position.x,-60.0) # always room for a first try
 for i in 3:
  var n=person(970+i,["Commuter","Conductor","Tourist"][i],Vector3.ZERO)
  n.visible=false
  riders.append(n)

func nose():return Vector3(x+NOSE,street.RAIL,-42)

func work(dt):
 pace=move_toward(pace,top,dt*4) if not held else pace
 var p=hero.position
 if not held and hero.act.is_empty() and not hero.civilian and p.x-nose().x>-1.0 and p.x-nose().x<2.6 and absf(p.z+42)<2.3 and p.y>9 and p.y<13.6:
  held=true
  hero.brace(nose()+Vector3(.75,0,0),Vector3.LEFT)
  game.sfx.play("boom",.7)
  hero.shake=1.3
  game.notify("Hold %s and push back!"%("BOOST" if game.touch_ui.visible else game.controls.hint("boost")))
  game.moments.moment(hero.position+Vector3.UP,10.0,"side")
 if held:
  pace-=dt*(8.5 if hero.straining() else 1.6)
  hero.shake=.55
  if fmod(clock,.05)<dt:
   for k in 3:game.smash.chip(nose()+Vector3(randf_range(-9,.4),.1,[-1.1,1.1][k%2]),Vector3(.04,.04,.36),["ffd45c","fff4c0","ff8a3a"][k],Vector3(randf_range(2,9),randf_range(1,5),randf_range(-3,3)),true,.5)
 x+=pace*dt
 if held:
  hero.act.at=nose()+Vector3(.75,0,0)
  if pace<=0:
   stopped()
   return
 if x>140 or (held and x+NOSE>END):
  if held: # out of track: shoved off the end, and it comes round again a bit slower
   held=false
   hero.release()
   hero.velocity=Vector3(9,8,6)
   hero.flying=true
   hero.hit(8)
   pace*=.7
   game.notify("Almost! It's coming around again. Get on the track earlier")
  x=-125.0
 street.train_x=x
 if clock>95:
  events.finish("fail","Dispatch finally cut the power. It coasted to a stop.")

func stopped():
 street.train_x=x
 held=false
 hero.flying=false
 done=3.4
 game.sfx.play("slam",.8)
 game.charge(25)
 game.moments.finisher(nose()+Vector3(-.4,1.2,0))
 for i in riders.size():
  riders[i].visible=true
  riders[i].position=nose()+Vector3(4.0+i*.8,0,1.3-i*1.3)
  riders[i].focus=hero.position
 riders[1].say("Sir. Or ma'am. You are not supposed to be on the tracks. ...Thank you.",3.4)

func _exit_tree():
 if street:street.train_x=null

func tick(dt):
 super(dt)
 for n in riders:if n.visible:n.tick(dt)

func win():return "Train stopped with forty people and one birthday cake aboard. All intact."
func marker():return nose()+Vector3(0,3.4,0)
func objective():
 if hero.civilian:return "Suit up at the booth"
 if done>0:return "Everyone's okay"
 return "Push!" if held else "Get on the track in front of the train"
