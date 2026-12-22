extends Node3D
## Optional fictional mystery scene. No dependency on new map or character assets.
const CLUE=Vector3(-9.6,0,10)
const NPC=preload("res://npc.gd")
const CUES=[Vector3(-9.6,0,7),Vector3(-9.6,0,10),Vector3(-9.6,0,13)]
const REVEAL=[
 ["THE REHEARSAL / FINAL CUE","You: Three marks. All part of the same show."],
 ["THE DIRECTOR","The Director: You arrived right on cue."],
 ["CHAPTER 2 / THE SHOW BEGINS","The Director: Shall we begin the next act?"]
]
const BEATS=[
 ["WESTBROOK / AFTER THE SHOW","You: Okay. That's definitely not normal ink."],
 ["UNKNOWN / A RECORDED MESSAGE","Unknown: Every good performance begins with an entrance."],
 ["THE FIRST CLUE","Unknown: Excellent performance. Exactly as rehearsed."]
]
var game
var ink
var camera=Camera3D.new()
var layer=CanvasLayer.new()
var heading
var line
var fade
var scene_playing=false
var beat=0
var elapsed=0.0
var reveal=false
var actor
var scene_anchor=CLUE

func setup(g):
 game=g
 add_child(camera)
 camera.fov=48
 add_child(layer)
 layer.layer=6
 layer.hide()
 for y in [0,544]:
  var bar=ColorRect.new()
  layer.add_child(bar)
  bar.position=Vector2(0,y)
  bar.size=Vector2(1152,104)
  bar.color=Color("080a12")
  bar.mouse_filter=Control.MOUSE_FILTER_IGNORE
 heading=g.label(layer,Vector2(44,32),23,"ffe14a")
 line=g.label(layer,Vector2(60,562),22,"ffffff")
 line.custom_minimum_size.x=1032
 line.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
 g.label(layer,Vector2(920,620),14,"a8bcdf").text="Tap / press to advance"
 fade=ColorRect.new()
 layer.add_child(fade)
 fade.size=Vector2(1152,648)
 fade.mouse_filter=Control.MOUSE_FILTER_IGNORE
 fade.color=Color(0,0,0,0)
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
 set_process(false)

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
 return "STORY / Investigate the strange ink near Harbor Coffee"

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
   lines.append("A witness reported strange ink near Harbor Coffee.")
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
 reveal=stage()==4
 if reveal and cue_index()<CUES.size()-1:
  game.city.data.story.ink_cues=cue_index()+1
  ink.position=target()
  game.notify("The Rehearsal / A new mark appears.")
  game.save()
  return true
 scene_anchor=target()
 scene_playing=true
 if reveal:spawn_director()
 beat=0
 elapsed=0.0
 game.menu("story_scene")
 game.panel.hide()
 game.hud_layer.hide()
 game.touch_ui.hide()
 layer.show()
 camera.make_current()
 show_beat()
 set_process(true)
 return true

func show_beat():
 elapsed=0.0
 var lines=REVEAL if reveal else BEATS
 heading.text=lines[beat][0]
 line.text=lines[beat][1]
 if is_instance_valid(actor):actor.visible=reveal and beat==1
 fade.color=Color(0,0,0,1)

func _process(dt):
 if not scene_playing:return
 elapsed+=dt
 var k=smoothstep(0,4.5,elapsed)
 var offsets=[Vector3(2.8,2.5,3.0),Vector3(1.9,1.4,-1.5),Vector3(0.1,3.6,0.1)]
 var offset=offsets[beat]
 var focus=scene_anchor+Vector3.UP*.05
 if reveal and beat==1 and is_instance_valid(actor):
  focus=actor.position+Vector3.UP*1.35
  offset=Vector3(2.5,.45,2.6)
  actor.animate(dt,0.0)
 camera.global_position=focus+offset.lerp(offset*.72,k)
 camera.look_at(focus)
 ink.rotation.y=elapsed*.12
 fade.color=Color(0,0,0,1.0-smoothstep(0,.3,elapsed))
 if elapsed>=5.5:advance()

func advance():
 if not scene_playing:return
 beat+=1
 if beat<(REVEAL.size() if reveal else BEATS.size()):
  show_beat()
  return
 scene_playing=false
 set_process(false)
 layer.hide()
 ink.hide()
 if is_instance_valid(actor):actor.queue_free()
 actor=null
 game.city.data.story.ink_case=5 if reveal else 3
 game.hero.camera.make_current()
 game.menu("")
 game.notify("Story journal / The rehearsal complete." if reveal else "Story journal / First clue recorded.")
 game.save()

func spawn_director():
 var asset="res://assets/supporting/TheDirector.glb"
 if not ResourceLoader.exists(asset):return
 actor=NPC.new()
 add_child(actor)
 actor.setup(812,"The Director",-1,asset)
 if actor.visual.outfit!=actor.visual.NPC_OUTFIT:
  actor.queue_free()
  actor=null
  return
 actor.position=scene_anchor+Vector3(0,0,-1.6)
 actor.rotation.y=0
 actor.state="wait"
 actor.timer=1e9
 actor.hide()

