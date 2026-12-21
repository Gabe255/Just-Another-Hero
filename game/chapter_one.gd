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
var last_position=Vector3.ZERO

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
 last_position=h.position
 h.camera.make_current()
 game.refresh_touch()
 game.menu("")
 game.notify("CHAPTER 1 / JUST A REGULAR TUESDAY")

func target():
 match stage:
  0:return roommate.global_position if is_instance_valid(roommate) else game.city.inside.ORIGIN+Vector3(-.5,0,3.8)
  1:return game.city.inside.ORIGIN+Vector3(0,0,6.4)
  2:return CAMPUS
  3:return STATIONS[origin]
 return Vector3.ZERO

func objective():
 return "CHAPTER 1 / "+GOALS[clampi(stage,0,3)]

func prompt():
 if not active:return ""
 if game.hero.position.distance_to(target())>2.5:return ""
 return ["Talk to Jordan","Leave apartment","Talk to professor","Review lab assignment"][clampi(stage,0,3)]

func use():
 if prompt()=="":return false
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
 if game.page!="":return
 game.timer-=dt
 if game.timer<=0:game.message.text=""
 game.goal_time=2.0
 game.update_hud(objective(),prompt())
 var point=target()+Vector3.UP*1.7
 game.marker.visible=true
 var screen=h.camera.unproject_position(point) if not h.camera.is_position_behind(point) else Vector2(522,502)
 game.marker.position=screen.clamp(Vector2(35,135),Vector2(1000,512))
 game.marker.text="V  %d m"%h.position.distance_to(target())

func phone():
 var line="Jordan: Text me when you get to campus." if stage<2 else "Jordan: Please don't bring another weird science project home."
 game.dialog("MESSAGES / JORDAN",[line,objective()],["Back"],func(_i,_a):game.menu(""))

func pause_menu():
 game.dialog("CHAPTER 1 PAUSED",["The opening is saved when the first patrol begins."],["Resume","Skip to origin cinematic","Return to title"],func(_i,a):
  if a=="Resume":game.menu("")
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
 game.play_origin(which)
