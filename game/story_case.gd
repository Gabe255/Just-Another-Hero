extends Node3D
## Optional fictional mystery scene. No dependency on new map or character assets.
const CLUE=Vector3(-9.7,0,-5.6)
const CUES=[Vector3(-9.7,0,1),Vector3(-9.7,0,-2.7),Vector3(-9.7,0,-5.6)]
var game
var ink
var scene_playing=false

func setup(g):
 game=g
 ink=Node3D.new()
 add_child(ink)
 ink.position=CLUE
 for i in 6:
  var disc=MeshInstance3D.new()
  var mesh=CylinderMesh.new()
  mesh.top_radius=.32+.06*(i%3)
  mesh.bottom_radius=mesh.top_radius
  mesh.height=.012
  mesh.radial_segments=16
  disc.mesh=mesh
  var mat=StandardMaterial3D.new()
  mat.albedo_color=Color("10101b")
  mat.roughness=.22
  disc.material_override=mat
  disc.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
  ink.add_child(disc)
  var angle=float(i)*TAU/6.0
  disc.position=Vector3(cos(angle)*.38,.025+i*.004,sin(angle)*.38)
 ink.hide()

# Something scripted is running: nothing random may start on top of it.
func busy():return scene_playing

func stage():
 var raw=game.city.data.story.get("ink_case",0)
 return clampi(int(raw),0,5) if raw is int or raw is float else 0

func eligible():
 if not game.incident or not game.incident.info.closed:return false
 var count=0
 for entry in game.city.data.event_history:
  if entry is Dictionary and entry.get("result","")=="success" and entry.get("resolver","player")=="player":count+=1
 return count>=2

func tick(_dt):
 if stage()==0 and eligible():
  game.city.data.story.ink_case=1
  game.notify("CityWatch / New mystery in your story journal.")
  game.save()
 ink.visible=tracking()
 if ink.visible:ink.position=target()

func cue_index():
 var raw=game.city.data.story.get("ink_cues",0)
 return clampi(int(raw),0,CUES.size()-1) if raw is int or raw is float else 0

func target():
 return CUES[cue_index()] if stage()==4 else CLUE

func tracking():
 return stage() in [2,4] and game.city.inside.place=="" and game.incident and game.incident.info.closed

func objective():
 if stage()==4:return "THE REHEARSAL / Follow the ink marks (%d/%d)"%[cue_index()+1,CUES.size()]
 return "STORY / Investigate the strange ink by the Loop Street crosswalk"

func prompt():
 if not tracking() or game.city.events.active!="" or game.hero.civilian or game.hero.carrying:return ""
 if game.hero.position.distance_to(target())>=2.2:return ""
 return "Read the next ink mark" if stage()==4 else "Inspect strange ink"

func journal():
 var lines=["Chapter 1 / Just a Regular Tuesday"]
 var opts=["Back to CityWatch"]
 match stage():
  0:lines.append("More neighborhood calls may reveal a new lead.")
  1:
   lines.append("A witness reported strange ink by the Loop Street crosswalk.")
   opts.push_front("Track mystery")
  2:
   lines.append(objective())
   opts.push_front("Return to patrol")
  3:
   lines+=["The first clue / Complete","Three new marks have appeared nearby."]
   opts.push_front("Track the rehearsal")
  4:
   lines.append(objective())
   opts.push_front("Return to patrol")
  5:lines+=["The rehearsal / Complete","The Director has introduced himself."]
 game.dialog("STORY JOURNAL",lines,opts,func(_i,a):
  if a=="Track mystery":
   game.city.data.story.ink_case=2
   game.save()
   game.menu("")
  elif a=="Track the rehearsal":
   game.city.data.story.ink_case=4
   game.city.data.story.ink_cues=0
   game.save()
   game.menu("")
  elif a=="Return to patrol":game.menu("")
  else:game.menu("phone"))

func inspect():
 if prompt()=="":return false
 var reveal=stage()==4
 if reveal and cue_index()<CUES.size()-1:
  game.city.data.story.ink_cues=cue_index()+1
  ink.position=target()
  game.notify("The Rehearsal / A new mark appears.")
  game.save()
  return true
 scene_playing=true
 var S=game.campaign.issues
 var you=["YOU",Vector3(1.0,-.44,0),Vector3(0,.4,0),"kneel"]
 var close=[Vector3(2.6,1.5,2.8),Vector3(.4,.7,0),Vector3(2.1,1.35,2.3),Vector3(.4,.7,0)]
 var shots=[
  S.S(target(),close,[you],[["CAP","WESTBROOK. AFTER THE SHOW."],["YOU","Okay. That's definitely not normal ink."]]),
  S.S(target(),[Vector3(.5,1.9,1.3),Vector3(0,0,0),Vector3(.35,1.5,1.0),Vector3(0,0,0)],[],[["UNKNOWN","Every good performance begins with an entrance."],["UNKNOWN","Excellent. Exactly as rehearsed."]])]
 if reveal:
  var him=["THE DIRECTOR",Vector3(0,0,-1.6),Vector3(1.0,0,0),"Idle"]
  you=["YOU",Vector3(1.0,0,.6),Vector3(0,0,-1.6),"slump"]
  shots=[
   S.S(target(),close,[you],[["CAP","THE FINAL MARK."],["YOU","Three marks. All part of the same show."]]),
   S.S(target(),[Vector3(2.0,1.7,1.0),Vector3(0,1.45,-1.6),Vector3(1.6,1.65,.6),Vector3(0,1.5,-1.6)],[him],[["THE DIRECTOR","You arrived right on cue."],["THE DIRECTOR","Shall we begin the next act?"]])]
 game.cutscene.roll(shots,func():
  scene_playing=false
  ink.hide()
  game.city.data.story.ink_case=5 if reveal else 3
  game.notify("Story journal / The rehearsal complete." if reveal else "Story journal / First clue recorded.")
  game.save())
 return true
