extends Node
## Local hero network. Partners with a model (Daybreak, Flashpoint) appear at the scene when they assist.
const ROSTER=[
 {"name":"Daybreak","specialty":"rescue","delay":12.0},
 {"name":"Flashpoint","specialty":"robbery","delay":3.0},
 {"name":"Echo","specialty":"lost_property","delay":16.0},
 {"name":"Overkill","specialty":"accident","delay":18.0}
]
var city
var assigned=""
var assigned_kind=""
var assigned_serial=-1
var remaining=0.0
var offered_serial=-1

func setup(c):
 city=c

func reset_dispatch():
 assigned=""
 assigned_kind=""
 assigned_serial=-1
 remaining=0.0
 offered_serial=-1

func tick(dt,enabled):
 if assigned!="" and (city.events.active!=assigned_kind or city.events.next_kind!=assigned_serial):
  reset_dispatch()
 if not enabled or city.events.active=="":return
 if assigned!="":
  remaining=maxf(0.0,remaining-dt)
  if remaining<=0:
   var who=assigned
   assigned=""
   if city.events.accept_hero_help(who):
    var ledger=city.data.hero_network
    ledger[who]=int(ledger.get(who,0))+1
    city.game.save()
  return
 # Give the player a chance first. Only one automatic offer per incident.
 if city.events.time>=24.0 and offered_serial!=city.events.next_kind:
  offered_serial=city.events.next_kind
  if city.events.reported and city.events.assistant_name=="":dispatch()

func dispatch():
 if assigned!="" or city.events.assistant_name!="":return false
 for entry in ROSTER:
  if entry.specialty==city.events.active:
   assigned=entry.name
   assigned_kind=city.events.active
   assigned_serial=city.events.next_kind
   remaining=entry.delay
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
  var state="On patrol"
  if entry.name==assigned:state="Responding (%ds)"%int(ceil(remaining))
  elif entry.name==city.events.assistant_name:state="Assisting"
  lines.append(entry.name+" / "+state+" / "+entry.specialty.replace("_"," "))
 if city.events.active!="":lines.append("Current incident: "+city.events.alert_short())
 return lines
