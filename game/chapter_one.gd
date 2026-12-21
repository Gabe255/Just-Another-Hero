extends Node3D
## Playable civilian opening; hands off to the original origin cinematics.
const NPC=preload("res://npc.gd")
const CAMPUS=Vector3(-82,0,82)
const STATIONS=[Vector3(-82,0,96),Vector3(-82,0,67)]
const GOALS=["Talk to Jordan in the apartment","Leave apartment 4B","Meet your professor at the university","Check your lab assignment"]
var game
var active=false
var stage=0
var origin=0
var professor
var roommate
var station
var practice_pending=false
var practice_airborne=false
var practice_start=Vector3.ZERO

func setup(g):
 game=g

func begin(which):
 cleanup()
 origin=which
 stage=0
 active=true
 var h=game.hero
 game.city.events.clear()
 game.city.hero_network.reset_dispatch()
 h.origin=which
 h.change_outfit(true)
 h.reset()
 game.city.inside.open("apartment",h)
 game.city.street(false)
 roommate=game.city.inside.person(7,"Jordan",Vector3(-.5,0,3.8),"wait",Vector3(0,0,5.6),0)
 practice_pending=false
 practice_airborne=false
 h.camera.make_current()
 game.refresh_touch()
 game.menu("")
 game.notify("CHAPTER 1 / JUST A REGULAR TUESDAY")

func target():
 if stage>=4:return practice_start+Vector3(0,0,-5)
 match stage:
  0:return roommate.global_position if is_instance_valid(roommate) else game.city.inside.ORIGIN+Vector3(-.5,0,3.8)
  1:return game.city.inside.ORIGIN+Vector3(0,0,6.4)
  2:return CAMPUS
  3:return STATIONS[origin]
 return Vector3.ZERO

func objective():
 if stage==4:return "POWER DISCOVERY / Move to the practice marker"
 if stage==5:return "POWER DISCOVERY / Try flight, then land"
 if stage==6:return "POWER DISCOVERY / Ready for your first patrol"
 return "CHAPTER 1 / "+GOALS[clampi(stage,0,3)]

func prompt():
 if not active:return ""
 if stage==6:return "Begin first patrol"
 if stage>=4:return ""
 if game.hero.position.distance_to(target())>2.5:return ""
 return ["Talk to Jordan","Leave apartment","Talk to professor","Review lab assignment"][clampi(stage,0,3)]

func use():
 if prompt()=="":return false
 if stage==6:
  end_practice()
  return true
 match stage:
  0:
   game.dialog("JORDAN",["You: Morning. How late am I?","Jordan: Depends. Is it still yesterday in your head?","Jordan: Grab your stuff. Your professor already emailed twice."],["Head to class"],func(_i,_a):
    stage=1
    game.menu(""))
  1:
   game.city.inside.leave(game.hero)
   game.city.street(true)
   if game.incident:game.incident.visible=false
   stage=2
   spawn_campus()
  2:
   var line="Your physics lab notes are ready. Meet me after class." if origin==0 else "Your engineering project needs one last diagnostics review."
   game.dialog("PROFESSOR",["Professor: Nice of you to join us.", "You: I was conducting a practical study of public transit delays.",line],["Check assignment"],func(_i,_a):
    stage=3
    station.visible=true
    game.menu(""))
  3:
   var lines=["Physics lab / Experimental energy project.","You: One quiet evening in the lab. What could possibly go wrong?"] if origin==0 else ["Engineering lab / Version nine suit project.","You: Version nine. This one is definitely going to work."]
   game.dialog("LAB ASSIGNMENT",lines,["Later that evening"],func(_i,_a):finish())
 return true

func spawn_campus():
 professor=NPC.new()
 add_child(professor)
 professor.setup(711,"Professor")
 professor.position=CAMPUS
 professor.state="wait"
 professor.timer=1e9
 professor.focus=CAMPUS+Vector3(0,0,1)
 station=Label3D.new()
 add_child(station)
 station.position=STATIONS[origin]+Vector3.UP*1.8
 station.billboard=BaseMaterial3D.BILLBOARD_ENABLED
 station.font_size=40
 station.outline_size=8
 station.pixel_size=.008
 station.text="PHYSICS ASSIGNMENT" if origin==0 else "ENGINEERING ASSIGNMENT"
 station.modulate=Color("ffe14a")
 station.visible=false

func tick(dt):
 var h=game.hero
 # The normal city's mission timers are suspended during the civilian opening.
 if stage==4 and h.position.distance_to(target())<2.5:
  stage=5
  game.notify("Try "+h.controls.hint("fly")+" to fly, then land.")
 elif stage==5:
  if h.flying:practice_airborne=true
  if practice_airborne and not h.flying and h.is_on_floor():
   stage=6
   game.notify("Jordan / CityWatch just sent an alert.")
 if stage<=1:
  if h.position.distance_to(game.city.inside.ORIGIN)>25.0:
   h.position=game.city.inside.entry()
   h.velocity=Vector3.ZERO
   h.reset_physics_interpolation()
  game.city.inside.tick(dt)
 else:
  game.block.tick(dt,false)
  for n in game.city.crowd:
   var d=h.camera.global_position.distance_to(n.global_position)
   n.set_tier(0 if d<20 else (1 if d<42 else 2))
   if n.tick(dt):game.city.plan(n)
  if is_instance_valid(professor):
   professor.set_tier(0 if h.position.distance_to(professor.position)<30 else 2)
   professor.tick(dt)
 if Input.is_action_just_pressed("use"):use()
 if not active or game.page!="":return
 game.timer-=dt
 if game.timer<=0:game.message.text=""
 game.goal_time=2.0
 game.update_hud(objective(),prompt())
 var point=target()+Vector3.UP*1.7
 game.marker.visible=stage<5
 var screen=h.camera.unproject_position(point) if not h.camera.is_position_behind(point) else Vector2(522,502)
 game.marker.position=screen.clamp(Vector2(35,135),Vector2(1000,512))
 game.marker.text="V  %d m"%h.position.distance_to(target())

func phone():
 var line="Jordan: Text me when you get to campus." if stage<2 else "Jordan: Please don't bring another weird science project home."
 if stage>=4:line="Jordan: Please tell me you didn't test that inside the apartment."
 game.dialog("MESSAGES / JORDAN",[line,objective()],["Back"],func(_i,_a):game.menu(""))

func pause_menu():
 var skip="Skip practice" if stage>=4 else "Skip to origin cinematic"
 game.dialog("CHAPTER 1 PAUSED",["The opening is saved when the first patrol begins."],["Resume",skip,"Return to title"],func(_i,a):
  if a=="Resume":game.menu("")
  elif a=="Skip practice":end_practice()
  elif a=="Skip to origin cinematic":finish()
  else:
   cleanup()
   game.menu("select"))

func cleanup():
 active=false
 if is_instance_valid(professor):professor.queue_free()
 if is_instance_valid(station):station.queue_free()
 professor=null
 station=null
 roommate=null
 if game and game.city.inside.place!="":
  game.city.inside.leave(game.hero)
  game.city.street(true)

func finish():
 var which=origin
 cleanup()
 practice_pending=true
 game.play_origin(which)

func after_origin(which):
 if not practice_pending:
  game.start(which)
  return
 practice_pending=false
 origin=which
 active=true
 stage=4
 practice_airborne=false
 var h=game.hero
 h.origin=which
 h.change_outfit(false)
 h.reset()
 practice_start=h.position
 h.camera.make_current()
 if game.incident:game.incident.visible=false
 game.refresh_touch()
 game.menu("")
 game.notify("Three weeks later / "+("Test your new abilities." if which==0 else "Test the suit in the open."))

func end_practice():
 cleanup()
 practice_pending=false
 game.start(origin)
