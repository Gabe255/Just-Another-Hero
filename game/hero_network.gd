extends Node3D
## Three physical patrol partners. Optional roster GLBs; no approved asset edits.
const NPC=preload("res://npc.gd")
const ROSTER=[
 {"name":"Daybreak","specialty":"rescue","speed":6.0,"lane":8.0,"height":5.0,"start":-15.0,"color":"ffd36a"},
 {"name":"Echo","specialty":"lost_property","speed":3.0,"lane":10.55,"height":0.0,"start":10.0,"color":"ab78df"},
 {"name":"Overkill","specialty":"accident","speed":3.8,"lane":-10.55,"height":0.0,"start":13.0,"color":"ef8a42"}
]
var city
var partners={}
var assigned=""
var assigned_kind=""
var assigned_serial=-1
var remaining=0.0
var offered_serial=-1
var encounter_cool=0.0

func setup(c):
 city=c
 for i in ROSTER.size():
  var entry=ROSTER[i]
  var actor=NPC.new()
  add_child(actor)
  actor.setup(600+i,entry.name,-1,"res://assets/supporting/%s.glb"%entry.name)
  actor.position=Vector3(entry.lane,entry.height,entry.start)
  actor.state="wait"
  actor.timer=1e9
  var label=Label3D.new()
  actor.add_child(label)
  label.position=Vector3(0,2.6,0)
  label.billboard=BaseMaterial3D.BILLBOARD_ENABLED
  label.font_size=36
  label.pixel_size=.006
  label.outline_size=8
  label.modulate=Color(entry.color)
  label.visibility_range_end=35
  label.text=entry.name
  partners[entry.name]={"actor":actor,"label":label,"route":[],"state":"patrol","end":-26.0 if i%2 else 27.0,"serial":-1}
  patrol_route(entry,partners[entry.name])

func patrol_route(entry,p):
 var a=p.actor.position
 # Return along the same open street corridor before resuming the loop.
 p.route=[Vector3(entry.lane,a.y,a.z),Vector3(entry.lane,entry.height,a.z),Vector3(entry.lane,entry.height,p.end)]
 p.end=-26.0 if p.end>0 else 27.0
 p.state="patrol"
 p.serial=-1

func reset_dispatch():
 assigned=""
 assigned_kind=""
 assigned_serial=-1
 remaining=0.0
 offered_serial=-1
 for entry in ROSTER:
  if not partners.has(entry.name):continue
  var p=partners[entry.name]
  if p.state!="patrol":patrol_route(entry,p)

func response_route(entry,p):
 var a=p.actor.position
 match entry.specialty:
  "rescue":
   var worker=city.events.worker.position
   return [Vector3(entry.lane,a.y,a.z),Vector3(entry.lane,a.y,worker.z),Vector3(entry.lane,worker.y,worker.z),Vector3(11.5,worker.y,worker.z)]
  "lost_property":
   var owner=city.events.owner_npc.position
   return [Vector3(entry.lane,0,a.z),Vector3(entry.lane,0,owner.z+1.4)]
  "accident":
   var driver=city.events.driver.position
   return [Vector3(entry.lane,0,a.z),Vector3(entry.lane,0,driver.z+1.0),Vector3(-2.8,0,driver.z+1.0)]
 return []

func route_distance(p):
 var previous=p.actor.position
 var distance=0.0
 for goal in p.route:
  distance+=previous.distance_to(goal)
  previous=goal
 return distance

func move_partner(p,dt,speed):
 var actor=p.actor
 var budget=speed*dt
 var start=actor.position
 while not p.route.is_empty():
  var goal=p.route[0]
  var distance=actor.position.distance_to(goal)
  if distance<=budget+.001:
   actor.position=goal
   budget=maxf(0,budget-distance)
   p.route.pop_front()
  else:
   actor.position=actor.position.move_toward(goal,budget)
   break
 var delta=actor.position-start
 if Vector2(delta.x,delta.z).length()>.001:
  actor.face(actor.position+delta,dt)
 var view=city.hero.camera.global_position.distance_to(actor.global_position)
 actor.set_tier(0 if view<24 else (1 if view<50 else 2))
 # NPC animation is reused for walkers; Daybreak's aerial pose is provisional.
 if actor.tier<2:actor.animate(dt,0.0 if actor.position.y>.5 else delta.length()/maxf(dt,.001))
 if actor.bubble.has_meta("until") and Time.get_ticks_msec()>int(actor.bubble.get_meta("until")):actor.bubble.text=""

func tick(dt,enabled):
 if assigned!="" and (city.events.active!=assigned_kind or city.events.next_kind!=assigned_serial):
  reset_dispatch()
 if not visible:return
 for entry in ROSTER:
  var p=partners[entry.name]
  if p.state=="assisting" and (city.events.active=="" or city.events.next_kind!=p.serial):
   patrol_route(entry,p)
  # While the tutorial/interior gates dispatch, independent patrols remain active outdoors.
  if p.state=="responding" and not enabled:continue
  move_partner(p,dt,float(entry.speed))
  if p.state=="responding":
   remaining=route_distance(p)/float(entry.speed)
   if p.route.is_empty():
    var who=assigned
    assigned=""
    remaining=0.0
    if city.events.accept_hero_help(who):
     p.state="assisting"
     p.actor.say("I've got this side.",3)
     var ledger=city.data.hero_network
     ledger[who]=int(ledger.get(who,0))+1
     city.game.save()
    else:patrol_route(entry,p)
  elif p.state=="patrol" and p.route.is_empty():patrol_route(entry,p)
  p.label.text=entry.name+(" / Responding" if p.state=="responding" else (" / Assisting" if p.state=="assisting" else ""))
 encounter_cool=maxf(0.0,encounter_cool-dt)
 if encounter_cool<=0.0:
  encounter_cool=5.0
  greet_resident()
 if not enabled or city.events.active=="":return
 if assigned=="" and city.events.time>=24.0 and city.events.reported and offered_serial!=city.events.next_kind:
  offered_serial=city.events.next_kind
  if city.events.assistant_name=="":dispatch()

func greet_resident():
 for entry in ROSTER:
  var p=partners[entry.name]
  if p.state!="patrol" or p.actor.tier!=0:continue
  for n in city.crowd:
   if n.tier!=0 or n.state not in ["walk","wait","phone"]:continue
   if n.position.distance_to(p.actor.position)>6.5:continue
   var key="partner_seen_"+entry.name
   if int(n.memory.get(key,0))>=1:continue
   n.remember(key)
   n.say("Hey, "+entry.name+"!",2.5)
   return

func dispatch():
 if assigned!="" or city.events.active=="" or city.events.assistant_name!="":return false
 for entry in ROSTER:
  if entry.specialty!=city.events.active:continue
  # Do not dispatch to an objective already completed by the player.
  if city.events.active in ["rescue","lost_property"] and city.events.stage!=0:return false
  if city.events.active=="accident" and city.events.aided:return false
  var p=partners[entry.name]
  p.route=response_route(entry,p)
  if p.route.is_empty():return false
  assigned=entry.name
  assigned_kind=city.events.active
  assigned_serial=city.events.next_kind
  offered_serial=assigned_serial
  p.state="responding"
  p.serial=assigned_serial
  remaining=route_distance(p)/float(entry.speed)
  city.game.notify("HeroLink / "+assigned+" is on the way.")
  return true
 return false

func request():
 if city.events.active=="":return "No active neighborhood incident."
 if assigned!="":return assigned+" is already responding."
 if city.events.assistant_name!="":return city.events.assistant_name+" has already assisted."
 if not dispatch():return "No matching partner available for this incident."
 return assigned+" accepted the request."

func status_lines():
 var lines=[]
 for entry in ROSTER:
  var state="On patrol / Westbrook"
  if entry.name==assigned:state="Responding (%ds)"%int(ceil(remaining))
  elif entry.name==city.events.assistant_name:state="Assisting"
  lines.append(entry.name+" / "+state+" / "+entry.specialty.replace("_"," "))
 if city.events.active!="":lines.append("Current incident: "+city.events.alert_short())
 return lines
