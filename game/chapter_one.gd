extends Node3D
## Playable civilian opening; hands off to the original origin cinematics.
const GOALS=["Talk to Jordan","Get to the lab"]
var game
var active=false
var stage=0
var origin=0
var roommate
var lab_active=false
const BENCH=Vector3(2.0,0,1.9)
var cold=false # the fight a new game opens on, before the story backs up
var clock=0.0
var air=0.0

func setup(g):
 game=g

# A new game starts mid-punch: one crew, then up into the sky, then "hold on, back up".
func cold_open(which):
 cold=true
 clock=0.0
 air=0.0
 origin=which
 game.start(which)
 var h=game.hero
 h.change_outfit(false)
 game.incident.info.merge({"hp":[0,0],"closed":true,"rescued":true,"reported":true},true)
 game.incident.visible=false
 var ev=game.city.events
 ev.open("ambush")
 ev.gang.wake()
 h.position=ev.gang.center+Vector3(0,.05,6)
 h.reset_physics_interpolation()
 game.tutorial.begin()
 game.bookmark("fight")

func down():return game.city.events.active=="ambush" and game.city.events.stage==1

func cold_tick(dt):
 var ev=game.city.events
 clock+=dt
 ev.cool=9999.0
 ev.time=0.0
 ev.report_time=0.0
 game.hero.hp=maxi(int(game.hero.hp),40) # nobody loses the first page
 if down() and game.hero.flying:air+=dt
 if air>1.8 or clock>150:rewind()

func rewind():
 game.tutorial.skip_all()
 if game.city.data.name=="":game.name_menu(back_up)
 else:back_up()

func back_up():
 cold=false
 game.bookmark("home")
 game.play_origin(origin,"morning")

func begin(which):
 cleanup()
 origin=which
 stage=0
 active=true
 var h=game.hero
 game.city.events.clear()
 game.city.hero_network.reset_dispatch()
 game.story.ink.hide()
 h.origin=which
 h.change_outfit(true)
 h.reset()
 game.city.inside.open("apartment",h)
 game.city.street(false)
 h.visual.rotation.y=0
 roommate=game.city.inside.person(7,"Jordan",Vector3(-.5,0,3.8),"wait",Vector3(0,0,5.6),0)
 h.camera.make_current()
 game.refresh_touch()
 game.menu("")
 game.notify("CHAPTER 1 / JUST A REGULAR TUESDAY")

func target():
 if lab_active:return game.cutscene.LAB+BENCH
 if stage==0 and is_instance_valid(roommate):return roommate.global_position
 return game.city.inside.ORIGIN+(Vector3(-.5,0,3.8) if stage==0 else Vector3(0,0,6.4))

func objective():
 if lab_active:return "UNIVERSITY LAB / "+("Run one last test" if origin==0 else "Test the prototype")
 return "CHAPTER 1 / "+GOALS[stage]

func prompt():
 if not active or game.hero.position.distance_to(target())>2.5:return ""
 if lab_active:return "Run the test"
 return ["Talk to Jordan","Head to the lab"][stage]

func use():
 if prompt()=="":return false
 if lab_active:finish()
 elif stage==0:
  game.dialog("JORDAN",["You: Morning. How late am I?","Jordan: Depends. Is it still yesterday in your head?","Jordan: Grab your stuff. Your professor already emailed twice."],["Head to class"],func(_i,_a):
   stage=1
   game.menu(""))
 else:open_lab()
 return true

func tick(dt):
 var h=game.hero
 # The normal city's mission timers are suspended during the civilian opening.
 if lab_active:
  if h.position.distance_to(game.cutscene.LAB)>9.0 or h.position.y<-.5:
   h.position=game.cutscene.LAB+Vector3(0,.05,3.5)
   h.velocity=Vector3.ZERO
   h.reset_physics_interpolation()
  game.cutscene.blink(game.city.data.clock)
 else:
  if h.position.distance_to(game.city.inside.ORIGIN)>25.0:
   h.position=game.city.inside.entry()
   h.velocity=Vector3.ZERO
   h.reset_physics_interpolation()
  game.city.inside.tick(dt)
 if Input.is_action_just_pressed("use"):
  if stage==1 and not lab_active and prompt()!="":game.door.begin(Vector3(0,0,1),use) # out of the apartment on foot
  else:use()
 if not active or game.page!="":return
 game.timer-=dt
 if game.timer<=0:game.message.text=""
 game.update_hud(objective(),prompt(),target()+Vector3.UP*1.7,h.position.distance_to(target())>2) # HUD API from dev/gameplay-ui

func phone():
 var line="Jordan: Text me when you get to campus."
 if lab_active:line="Jordan: Don't forget to eat. Vending machine pretzels do not count."
 if cold:line="Jordan: You're in a FIGHT. Why are you texting me?"
 game.skin="phone"
 game.dialog("MESSAGES / JORDAN",[line],["Back"],func(_i,_a):game.menu(""))

func pause_menu():
 var skip="Skip to origin cinematic"
 game.skin="pause"
 game.dialog("CHAPTER 1 PAUSED",["Your place is saved. Continue brings you back to this scene."],["Resume",skip,"Return to title"],func(_i,a):
  if a=="Resume":game.menu("")
  elif a=="Skip to origin cinematic":finish()
  else:
   cleanup()
   game.menu("select"))

func cleanup():
 close_lab()
 active=false
 if cold:game.city.events.clear()
 cold=false
 roommate=null
 if game and game.city.inside.place!="":
  game.city.inside.leave(game.hero)
  game.city.street(true)

func finish():
 var which=origin
 cleanup()
 game.play_origin(which)

func open_lab():
 game.city.inside.leave(game.hero)
 lab_active=true
 game.bookmark("lab")
 var cinematic=game.cutscene
 cinematic.origin=origin
 cinematic.build_lab()
 cinematic.lab_walls()
 game.city.street(false)
 var h=game.hero
 h.position=cinematic.LAB+Vector3(0,.05,3.5)
 h.bounds=cinematic.LAB
 h.velocity=Vector3.ZERO
 h.pivot.rotation=Vector3(-.19,0,0)
 h.visual.rotation.y=0
 h.reset_physics_interpolation()
 game.menu("")

func close_lab():
 if not lab_active:return
 lab_active=false
 var cinematic=game.cutscene
 if is_instance_valid(cinematic.set_root):cinematic.set_root.queue_free()
 cinematic.set_root=null
 cinematic.suit=null
 cinematic.leds.clear()
 game.hero.bounds=Vector3.ZERO
 game.hero.position=game.hero.spawn
 game.hero.velocity=Vector3.ZERO
 game.hero.reset_physics_interpolation()
 game.city.street(true)
