extends Node3D
## Eight physical patrol partners. Optional roster GLBs; no approved asset edits.
const NPC=preload("res://npc.gd")
const ROSTER=[
 {"name":"Daybreak","specialty":"rescue","speed":6.0,"lane":8.0,"height":5.0,"start":-15.0,"color":"ffd36a"},
 {"name":"Echo","specialty":"lost_property","speed":3.0,"lane":10.55,"height":0.0,"start":10.0,"color":"ab78df"},
 {"name":"Overkill","specialty":"accident","speed":3.8,"lane":-10.55,"height":0.0,"start":13.0,"color":"ef8a42"},
 {"name":"Flashpoint","specialty":"","speed":3.2,"lane":0.0,"height":0.0,"start":0.0,"color":"65d8ff","district_route":2},
 {"name":"Frostbite","specialty":"","speed":3.4,"lane":0.0,"height":0.0,"start":0.0,"color":"b9eaff","district_route":6},
 {"name":"Astra","specialty":"","speed":4.5,"lane":0.0,"height":6.5,"start":0.0,"color":"bd91ff","district_route":8},
 {"name":"Gold Standard","specialty":"","speed":2.1,"lane":0.0,"height":0.0,"start":0.0,"color":"ffe080","district_route":0},
 {"name":"Rubberband","specialty":"","speed":4.0,"lane":0.0,"height":0.0,"start":0.0,"color":"a7ec63","district_route":10}
]
const LINES={
 "Daybreak":"Take care of yourself, too. The city needs you.",
 "Echo":"Every neighborhood has its own rhythm.",
 "Overkill":"Neighborhood check! Everybody good? GREAT!",
 "Flashpoint":"Traffic? Couldn't be me.",
 "Frostbite":"Not bad. Try keeping up next time.",
 "Astra":"It's quiet up here. For once.",
 "Gold Standard":"Always a pleasure, Westbrook!",
 "Rubberband":"Just stretching my legs. All the way across town."
}
const SOCIAL={
 "Daybreak":["Keep your feet on the ground, even when you can fly.","A good hero knows when to ask for help.","You've been showing up. That matters more than a perfect record."],
 "Echo":["Hey. New face on the circuit?","We should compare playlists sometime.","You bring a good rhythm to this city."],
 "Overkill":["NEW HERO! Welcome to the team!","We make a pretty good team!","Whatever comes next, we've got your back!"],
 "Flashpoint":["Nice suit. Does it come with free parking?","You again? This city's getting suspiciously small.","You're alright. Don't tell anyone I said that."],
 "Frostbite":["Another rookie? Let's see what you've got.","You're getting quicker. I'll give you that.","One day we'll settle who's faster."],
 "Astra":["Nice to see someone paying attention down here.","Things feel a little lighter with another hero around.","I trust your judgment. That's not something I say often."],
 "Gold Standard":["Welcome to the spotlight. Try not to stare at it.","People are starting to notice your work.","You're earning a good name. Keep it honest."],
 "Rubberband":["Hey! No pressure. I already stretched the welcome banner.","Look at us, stretching the definition of teamwork.","If you need backup, I'm flexible."]
}
const GROUP_CHAT={
 "Daybreak":["Remember to check on the neighborhood, not just the headlines.","Take breaks. No one can be everywhere at once."],
 "Echo":["Patrol playlist is officially a work in progress.","The Strip sounds different after dark."],
 "Overkill":["Check-in! Everyone doing alright?","Today's goal: help people and remember lunch!"],
 "Flashpoint":["I was late to my own portal. Don't ask.","Who keeps stealing my parking spot? I don't even own a car."],
 "Frostbite":["Anyone up for a friendly race someday?","Clear skies. Good day to practice traversal."],
 "Astra":["The park is peaceful today.","Taking the scenic route for a change."],
 "Gold Standard":["Central's looking lively. Thanks to the volunteers.","Remember, the people matter more than the cameras."],
 "Rubberband":["I've got a very flexible schedule.","My stretch goals have stretch goals."]
}
var city
var partners={}
var assigned=""
var assigned_kind=""
var assigned_serial=-1
var remaining=0.0
var offered_serial=-1
var encounter_cool=0.0
# An invitation belongs to one live incident, not to the save file.
var invitation={}
const INVITE_LINES={
 "Daybreak":"There's a rescue call. Let's help together.",
 "Echo":"Someone lost their bag. You up for helping?",
 "Overkill":"Neighborhood needs us! Team-up time!"
}

const SAVES={
 "Daybreak":"Up you get. I've got the next one.","Echo":"Heard you were losing. Loudly.","Overkill":"HEY! THAT'S MY FRIEND!",
 "Flashpoint":"Traffic was terrible. I'm kidding, I teleport.","Frostbite":"You owe me a race for this.","Astra":"Breathe. I have the sky, and them.",
 "Gold Standard":"No cameras. Just thought you could use a hand.","Rubberband":"Stretch break! For me. You rest."}
const JOINS={
 "Daybreak":"You looked busy. Mind some company?","Echo":"Heard this from three streets over.","Overkill":"TEAM-UP! Nobody told me there was a TEAM-UP!",
 "Flashpoint":"I was in the neighborhood. I'm in every neighborhood.","Frostbite":"First one to knock out two wins.","Astra":"There were too many of them. I counted from up there.",
 "Gold Standard":"Hold the applause until we're done.","Rubberband":"Room for one more? I can squeeze in."}
const BYES=["You good? Good. See you up there.","All yours. Finish strong.","Next one's on you."]
var guest="" # the friend who dropped in to save you
var guest_time=0.0
var guest_hit=0.0
var dropped_in=false # came by himself, not to pick you up off the floor
var brawl=0.0
var joined=-1
var bust=preload("res://bust.gd").new()

# The friend who trusts you most, if you have made one and he is not the one you are fighting.
func friend():
 var best=""
 for entry in ROSTER:
  var who=entry.name
  if not available(who) or who.replace(" ","")==city.events.villain_name or partners[who].state!="patrol":continue
  if relationship(who).trust>=5 and (best=="" or relationship(who).trust>relationship(best).trust):best=who
 return best

func rescue(who,unasked=false):
 guest=who
 dropped_in=unasked
 guest_time=0.0
 guest_hit=1.4
 var a=partners[who].actor
 partners[who].state="saving"
 partners[who].route=[]
 a.set_meta("from",city.hero.position+Vector3(randf_range(-7,7),24,randf_range(-7,7)))
 a.position=a.get_meta("from")
 a.set_tier(0)
 a.visual.player.play("FlyForward" if a.visual.player.has_animation("FlyForward") else "Idle",.1)
 if who=="Flashpoint":portal(city.hero.position+Vector3(1.6,0,0))

# A long street fight gets noticed, and whoever is closest comes without being called. Every other one: you still get your own.
func join_in(dt,enabled):
 var gang=city.events.gang
 var on=enabled and guest=="" and gang and not gang.quiet and gang.standing().size()>=3 and not city.game.chapter.cold and not city.hero.civilian
 brawl=brawl+dt if on else 0.0
 if brawl<9.0 or joined==city.events.next_kind:return
 joined=city.events.next_kind
 if joined%2:return
 var best=""
 for entry in ROSTER:
  var p=partners[entry.name]
  if p.state not in ["patrol","busy"] or not available(entry.name) or entry.name.replace(" ","")==city.events.villain_name:continue
  if best=="" or p.actor.position.distance_to(city.hero.position)<partners[best].actor.position.distance_to(city.hero.position):best=entry.name
 if best!="":rescue(best,true)

func foe():
 var gang=city.events.gang
 if gang and not gang.quiet and not gang.standing().is_empty():
  var up=gang.standing().filter(func(t):return t.mode not in ["fly","held"])
  if up.is_empty():return null
  up.sort_custom(func(x,y):return x.n.position.distance_to(city.hero.position)<y.n.position.distance_to(city.hero.position))
  return up[0]
 return null

# Drop in, clear the circle, trade punches for a while, leave the last one to you.
func fight_beside(dt):
 var a=partners[guest].actor
 var h=city.hero
 var was=guest_time
 guest_time+=dt
 a.visual.idle(dt)
 if guest_time<.75:
  a.position=a.get_meta("from").lerp(h.position+Vector3(1.6,0,0),pow(guest_time/.75,2))
  a.face(h.position,dt)
  return
 if was<.75:
  a.position=Vector3(h.position.x+1.6,maxf(0,h.position.y) if h.is_on_floor() else 0.0,h.position.z)
  if not dropped_in:h.hp=maxi(h.hp,60)
  h.shake=.9
  h.fx.impact(a.position+Vector3.UP*.4,2.4)
  city.game.sfx.play("boom")
  if city.events.gang and not city.events.gang.quiet:city.events.gang.area(a.position,6.0,3)
  if city.events.villain and city.events.villain.visible and city.events.villain_mode!="down":city.events.villain_down(4.0)
  a.say((JOINS if dropped_in else SAVES)[guest],3.5)
  a.visual.player.play("Idle",.2)
 var over=city.events.active=="" or guest_time>16.0
 if guest_time>2.0 and over:
  if not a.has_meta("bye"):
   a.set_meta("bye",guest_time)
   a.say(BYES[randi()%BYES.size()],3)
   var clip="FlyForward" if a.visual.player.has_animation("FlyForward") else "Idle"
   a.visual.player.play(clip,.3)
  a.position+=Vector3(0,16,-9)*dt*clampf(guest_time-a.get_meta("bye"),0,1)
  if guest_time-a.get_meta("bye")>2.4:
   a.remove_meta("bye")
   var entry=ROSTER.filter(func(e):return e.name==guest)[0]
   record_teamup(guest)
   a.position=city.DISTRICT_ROUTES[int(entry.district_route)][2]+Vector3.UP*float(entry.height) if entry.has("district_route") else Vector3(entry.lane,entry.height,entry.start)
   patrol_route(entry,partners[guest])
   guest=""
   city.game.save()
  return
 guest_hit-=dt
 var t=foe()
 if t==null or city.events.gang.standing().size()<2:return
 a.face(t.n.position,dt)
 var gap=t.n.position-a.position
 gap.y=0
 if gap.length()>1.5:a.position+=gap.normalized()*minf(7.0*dt,gap.length()-1.4)
 elif guest_hit<=0:
  guest_hit=1.5
  a.visual.player.play("Punch" if a.visual.player.has_animation("Punch") else "Blast",.08)
  a.visual.player.queue("Idle")
  h.fx.impact(t.n.position+Vector3.UP,1.0)
  city.game.sfx.play("hit")
  city.events.gang.hurt(t,3,gap.normalized() if gap.length()>.05 else Vector3.RIGHT,true)

func setup(c):
 city=c
 add_child(bust)
 bust.setup(self)
 for i in ROSTER.size():
  var entry=ROSTER[i]
  var actor=NPC.new()
  add_child(actor)
  actor.setup(600+i,entry.name,-1,"res://assets/supporting/%s.glb"%entry.name.replace(" ",""))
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
  var p={"actor":actor,"label":label,"route":[],"state":"patrol","end":-26.0 if i%2 else 27.0,"serial":-1,"waypoint":0,"pause":0.0,"assist_age":0.0,"greeting":0.0}
  if entry.has("district_route"):
   var corridor=city.DISTRICT_ROUTES[int(entry.district_route)]
   actor.position=corridor[2]+Vector3.UP*float(entry.height)
  partners[entry.name]=p
  patrol_route(entry,p)

func patrol_route(entry,p):
 var a=p.actor.position
 p.state="patrol"
 p.serial=-1
 p.assist_age=0.0
 if entry.has("district_route"):
  var corridor=city.DISTRICT_ROUTES[int(entry.district_route)]
  p.waypoint=1-int(p.waypoint)
  p.route=[corridor[2+int(p.waypoint)]+Vector3.UP*float(entry.height)]
  if entry.name=="Flashpoint":p.pause=5.0
  return
 # Return along the same open street corridor before resuming the loop.
 p.route=[Vector3(entry.lane,a.y,a.z),Vector3(entry.lane,entry.height,a.z),Vector3(entry.lane,entry.height,p.end)]
 p.end=-26.0 if p.end>0 else 27.0
 p.state="patrol"
 p.serial=-1

func reset_dispatch():
 if guest!="":partners[guest].actor.remove_meta("bye") # patrol_route below sends him home
 guest=""
 invitation={}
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
 if actor.tier<2:
  var v=delta.length()/maxf(dt,.001)
  var clip="Idle" if actor.position.y<=.5 else ("Hover" if v<.5 else ("FlyForward" if v>5.0 else "Fly"))
  var player=actor.visual.player
  if player.current_animation!=clip and player.has_animation(clip):player.play(clip,.35)
  if clip=="Idle":actor.animate(dt,v)
  else:actor.visual.idle(dt)

func tick(dt,enabled):
 if assigned!="" and (city.events.active!=assigned_kind or city.events.next_kind!=assigned_serial):
  reset_dispatch()
 if not invitation.is_empty() and (city.events.active=="" or city.events.next_kind!=int(invitation.get("serial",-1))):
  invitation={}
 if not visible:return
 if guest!="":fight_beside(dt)
 join_in(dt,enabled)
 bust.tick(dt,enabled)
 if enabled:offer_invitation()
 for entry in ROSTER:
  var p=partners[entry.name]
  if p.state in ["saving","busy"]:continue
  if p.state=="assisting" and (city.events.active=="" or city.events.next_kind!=p.serial):
   patrol_route(entry,p)
  # While the tutorial/interior gates dispatch, independent patrols remain active outdoors.
  if p.state=="responding" and not enabled:continue
  p.greeting=maxf(0.0,float(p.greeting)-dt)
  if entry.name=="Flashpoint" and p.state=="patrol" and not p.route.is_empty():
   p.pause=maxf(0.0,float(p.pause)-dt)
   if p.pause<=0.0:
    var destination=p.route[0]
    portal(p.actor.position)
    p.actor.position=destination
    portal(destination)
    p.route.clear()
  move_partner(p,dt,float(entry.speed) if entry.name!="Flashpoint" else 0.0)
  if p.state=="responding":
   remaining=route_distance(p)/float(entry.speed)
   if p.route.is_empty():
    var who=assigned
    assigned=""
    remaining=0.0
    if city.events.accept_hero_help(who):
     p.state="assisting"
     p.assist_age=0.0
     p.actor.say(LINES.get(who,"I've got this side."),3)
     var ledger=city.data.hero_network
     ledger[who]=int(ledger.get(who,0))+1
     city.game.save()
    else:patrol_route(entry,p)
  elif p.state=="patrol" and p.route.is_empty():patrol_route(entry,p)
  elif p.state=="assisting" and enabled:
   p.assist_age+=dt
   # Only unclaimed missing-property jobs are independently completed in this pass.
   if entry.name=="Echo" and p.assist_age>=20.0 and city.events.active=="lost_property" and city.events.stage==1:
    if city.events.resolve_partner_property(entry.name):
     patrol_route(entry,p)
  p.label.text=entry.name+(" / Responding" if p.state=="responding" else (" / Assisting" if p.state=="assisting" else ""))
 encounter_cool=maxf(0.0,encounter_cool-dt)
 for entry in ROSTER:
  var p=partners[entry.name]
  if p.state=="patrol" and p.greeting<=0.0 and p.actor.tier==0 and p.actor.position.distance_to(city.hero.position)<4.0 and not city.hero.civilian:
   p.greeting=45.0
   p.actor.say(LINES[entry.name],3.5)
 if encounter_cool<=0.0:
  encounter_cool=5.0
  greet_resident()
 if not enabled or city.events.active=="":return
 if city.events.active!="story" and assigned=="" and city.events.time>=24.0 and city.events.reported and offered_serial!=city.events.next_kind:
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
   p.actor.say(LINES[entry.name],3)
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
  var district="Westbrook"
  if entry.has("district_route"):district=String(city.DISTRICT_ROUTES[int(entry.district_route)][0]).capitalize()
  var state="On patrol / "+district
  if entry.name==assigned:state="Responding (%ds)"%int(ceil(remaining))
  elif entry.name==city.events.assistant_name:state="Assisting"
  lines.append(entry.name+" / "+state+" / "+entry.specialty.replace("_"," "))
 if city.events.active!="":lines.append("Current incident: "+city.events.alert_short())
 return lines

# Short-lived cosmetic portals; no physics or gameplay collision.
func portal(at):
 if city.hero.camera.global_position.distance_to(at)>55.0:return
 var ring=MeshInstance3D.new()
 var mesh=TorusMesh.new()
 mesh.inner_radius=.78
 mesh.outer_radius=.92
 mesh.rings=16
 mesh.ring_segments=12
 var mat=StandardMaterial3D.new()
 mat.albedo_color=Color("66dfff")
 mat.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
 mat.emission_enabled=true
 mat.emission=Color("66dfff")
 mesh.material=mat
 ring.mesh=mesh
 ring.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 add_child(ring)
 ring.position=at+Vector3.UP
 ring.rotation.x=PI/2.0
 var tween=create_tween()
 tween.tween_property(ring,"scale",Vector3.ONE*.02,.5)
 tween.tween_callback(ring.queue_free)

# Save only plain JSON data. No node references or identity links are serialized.
func relationship(who):
 if not partners.has(who):return {}
 var raw=city.data.hero_relationships.get(who,{})
 var r=raw if raw is Dictionary else {}
 for key in ["trust","talks","teamups","last_day"]:
  if not r.get(key,0) is int and not r.get(key,0) is float:r[key]=0
  else:r[key]=maxi(0,int(r.get(key,0)))
 r.trust=mini(100,r.trust)
 city.data.hero_relationships[who]=r
 return r

func relationship_title(who):
 var r=relationship(who)
 var trust=int(r.get("trust",0))
 if trust>=60:return "Trusted ally" if who!="Frostbite" else "Respected rival"
 if trust>=25:return "Teammate"
 if int(r.get("talks",0))>0 or int(r.get("teamups",0))>0:return "Acquainted"
 return "Not met"

# Someone who walked away from the team does not answer calls.
func available(who):return who not in city.data.gone

func nearby_contact():
 if not visible or city.inside.place!="" or city.hero.carrying:return ""
 var nearest=""
 var distance=2.8
 for entry in ROSTER:
  var p=partners[entry.name]
  if p.state!="patrol" or p.actor.tier>=2:continue
  var d=p.actor.position.distance_to(city.hero.position)
  if d<distance:
   distance=d
   nearest=entry.name
 return nearest

func converse(who):
 if not partners.has(who):return ""
 # Ordinary civilian small talk cannot expose the hero's private identity.
 if city.hero.civilian:return "Hey there. Hope you're having a good day."
 var r=relationship(who)
 var line=SOCIAL[who][0 if r.trust<10 else (1 if r.trust<25 else 2)]
 if r.talks==0 or r.last_day!=int(city.data.day):
  r.trust=mini(100,r.trust+5)
  r.talks+=1
  r.last_day=int(city.data.day)
  city.game.save()
 return line

func record_teamup(who):
 if not partners.has(who):return
 var r=relationship(who)
 r.teamups+=1
 r.trust=mini(100,r.trust+10)
 # Caller saves the completed incident and relationship atomically.

func relationship_lines():
 var lines=[]
 for entry in ROSTER:
  var who=entry.name
  var r=relationship(who)
  lines.append("%s / %s / %d trust"%[who,relationship_title(who),r.trust])
 return lines

func chat_lines():
 var lines=[]
 var offer=current_invitation()
 if not offer.is_empty() and offer.get("status","")=="offered":
  lines.append(str(offer.who)+": "+INVITE_LINES[offer.who])
 for i in ROSTER.size():
  var who=ROSTER[i].name
  var pool=GROUP_CHAT[who]
  lines.append(who+": "+pool[posmod(int(city.data.day)+i,pool.size())])
 for incident in city.data.event_history.slice(0,2):
  if not incident is Dictionary:continue
  if incident.get("result","")!="success":continue
  var who=str(incident.get("resolver","player"))
  if who!="player" and partners.has(who):
   lines.append(who+": Finished a neighborhood request. All sorted.")
  elif partners.has(str(incident.get("assistant",""))):
   lines.append(str(incident.assistant)+": Nice teamwork on that last call.")
 return lines

# Invitations use the same responder and incident serial as HeroLink dispatch.
func current_invitation():
 if invitation.is_empty() or city.events.active=="" or int(invitation.get("serial",-1))!=city.events.next_kind:return {}
 return invitation

func offer_invitation():
 if not current_invitation().is_empty() or city.events.active=="" or not city.events.reported or city.events.time<8.0:return false
 if assigned!="" or city.events.assistant_name!="":return false
 if city.events.active in ["rescue","lost_property"] and city.events.stage!=0:return false
 if city.events.active=="accident" and city.events.aided:return false
 for entry in ROSTER:
  if entry.specialty!=city.events.active:continue
  invitation={"who":entry.name,"kind":city.events.active,"serial":city.events.next_kind,"status":"offered"}
  city.game.notify("HeroLink / "+entry.name+" invited you to team up.")
  return true
 return false

func invitation_available():
 var offer=current_invitation()
 if offer.is_empty() or offer.get("status","")!="offered":return false
 if city.events.active in ["rescue","lost_property"] and city.events.stage!=0 and city.events.assistant_name!=offer.who:return false
 if city.events.active=="accident" and city.events.aided and city.events.assistant_name!=offer.who:return false
 return true

func answer_invitation(accept):
 if not invitation_available():return "That invitation is no longer available."
 var offer=current_invitation()
 if not accept:
  offer.status="declined"
  return "Invitation declined. Patrol continues."
 if assigned!=offer.who and city.events.assistant_name!=offer.who:
  if not dispatch():return "That partner is no longer available."
 offer.status="accepted"
 return str(offer.who)+" / Team-up accepted. Follow the CityWatch objective."

func accepted_teamup(who):
 var offer=current_invitation()
 return not offer.is_empty() and offer.get("status","")=="accepted" and offer.get("who","")==who

func invitation_lines():
 var offer=current_invitation()
 if offer.is_empty():return ["No current invitations.","Reported neighborhood calls can generate a team-up."]
 var status=str(offer.status)
 if status=="offered" and not invitation_available():status="unavailable"
 return [str(offer.who)+" / "+status.capitalize(),INVITE_LINES.get(offer.who,""),"Objective: "+city.events.alert_short()]

func invitation_count():
 return 1 if invitation_available() else 0
