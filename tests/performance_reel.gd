extends SceneTree
## Isolated native animation review. Set PATROL_CAPTURE to an existing absolute directory.
var h=preload("res://hero.gd").new()
var stage=preload("res://block.gd").new()
var camera=Camera3D.new()
var actor=preload("res://npc.gd").new()
var director=preload("res://controls.gd").new()
var label=Label.new()
var folder=OS.get_environment("PATROL_CAPTURE")
var preview="--samples" in OS.get_cmdline_user_args()

func _initialize():call_deferred("record")

func record():
 if folder.is_empty():
  quit(1)
  return
 root.add_child(stage)
 stage.add_child(stage.district)
 stage.add_child(stage.districts)
 stage.districts.add_child(stage.districts.body)
 var environment=WorldEnvironment.new()
 var env=Environment.new()
 env.background_mode=Environment.BG_COLOR
 env.background_color=Color("32598e")
 env.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
 env.ambient_light_color=Color("e4f0ff")
 env.ambient_light_energy=.65
 environment.environment=env
 stage.add_child(environment)
 for key in [true,false]:
  var sun=DirectionalLight3D.new()
  stage.add_child(sun)
  sun.rotation_degrees=Vector3(-46,155,0) if key else Vector3(-22,-12,0)
  sun.light_color=Color("fff3df" if key else "6fbfff")
  sun.light_energy=1.2 if key else .77
  sun.shadow_enabled=key
  sun.directional_shadow_max_distance=15
 stage.box(stage,Vector3(0,-.1,-20),Vector3(32,.2,180),"30588a",true)
 for i in range(-45,12):
  stage.box(stage,Vector3(0,.001,i*2),Vector3(32,.002,.018),"658fbb")
 for i in range(-6,7):
  stage.box(stage,Vector3(i*2,.001,-20),Vector3(.016,.003,180),"658fbb")
 var skin=preload("res://profile.gd").new()
 director.setup(skin.data)
 h.physics_interpolation_mode=Node.PHYSICS_INTERPOLATION_MODE_OFF
 stage.add_child(h)
 h.setup(director)
 stage.avatar(h)
 h.spawn=Vector3.ZERO
 stage.add_child(actor)
 actor.setup(7,"Jordan",0)
 actor.hide()
 actor.state="talk"
 actor.focus=Vector3(0,0,2)
 actor.rotation.y=PI
 actor.timer=60
 stage.add_child(camera)
 camera.make_current()
 camera.fov=29
 camera.physics_interpolation_mode=Node.PHYSICS_INTERPOLATION_MODE_OFF
 var overlay=CanvasLayer.new()
 root.add_child(overlay)
 overlay.add_child(label)
 label.position=Vector2(25,22)
 label.add_theme_font_override("font",preload("res://assets/fonts/OpenSans-ExtraBoldItalic.ttf"))
 label.add_theme_font_size_override("font_size",23)
 label.add_theme_color_override("font_color",Color("ffe164"))
 label.add_theme_constant_override("outline_size",6)
 label.add_theme_color_override("font_outline_color",Color("071633"))
 var number=0
 for scene in ["Stride","Combo","Flight","Jets","Dialogue"]:
  for a in ["forward","boost","guard","strike","fly","jump","blast"]:Input.action_release(a)
  h.origin=int(scene=="Jets")
  h.change_outfit(scene=="Stride")
  h.reset()
  h.visible=scene!="Dialogue"
  actor.visible=not h.visible
  camera.fov=29
  for i in 4:
   await physics_frame
   h.step(1.0/60)
  for i in 144:
   await physics_frame
   var focus=Vector3(0,.94,0)
   var angle=Vector3(3,0,-3.4)
   match scene:
    "Stride":
     label.text="01   /   STREETWEAR"
     if i==0:Input.action_press("forward",.45)
     if i==68:
      Input.action_press("forward")
      Input.action_press("boost")
     angle=Vector3(3.8,-.04,-2.55)
    "Combo":
     label.text="02   /   JAB   +   CROSS   +   LAUNCHER"
     if i in [18,33,50]:Input.action_press("strike")
     if i in [21,36,53]:Input.action_release("strike")
     if i==91:Input.action_press("blast")
     if i==96:Input.action_release("blast")
     if i==122:Input.action_press("guard")
     angle=Vector3(3.42,.06,-2.9)
    "Flight","Jets":
     label.text="03   /   POWERED FLIGHT" if h.origin==0 else "04   /   WINGS   +   THRUSTERS"
     if i in [5,85]:Input.action_press("fly")
     if i in [8,88]:Input.action_release("fly")
     if i==9:Input.action_press("jump")
     if i==21:Input.action_release("jump")
     if i==32:Input.action_press("forward")
     if i==62:Input.action_release("forward")
     angle=Vector3(3.75,.32 if h.origin==0 else 1.35,-3.6 if h.origin==0 else 3.6)
     if i>84:focus.y=lerpf(.98,.73,smoothstep(119,130,i))
    "Dialogue":
     label.text="05   /   JORDAN"
     if i==0:actor.visual.face_clock=3
     if i==14:actor.say("You're floating again.",1.22)
     actor.tick(1.0/60)
     focus=Vector3(0,1.57,0)
     angle=Vector3(-.38,.06,1.46)
   if h.visible:
    h.step(1.0/60)
    focus+=h.position
   camera.position=focus+angle
   camera.look_at(focus)
   if i%2==1:
    if not preview or i in [5,21,27,39,49,57,73,89,103,113,119,127]:
     await RenderingServer.frame_post_draw
     if root.get_texture().get_image().save_png(folder.path_join("%04d.png"%number))!=OK:
      quit(1)
      return
    number+=1
  print("REVIEW ",scene," ",number)
 quit()
