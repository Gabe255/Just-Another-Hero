extends SceneTree

func _initialize():
 call_deferred("review")

func review():
 var out=OS.get_environment("CAPTURE")
 var old=out.ends_with("before")
 var cam=Camera3D.new()
 root.add_child(cam)
 cam.projection=Camera3D.PROJECTION_ORTHOGONAL
 cam.size=2.62
 cam.position=Vector3(0,.94,-4)
 cam.rotation.y=PI
 RenderingServer.set_default_clear_color(Color("98bfce"))
 var sun=DirectionalLight3D.new()
 root.add_child(sun)
 sun.rotation_degrees=Vector3(-40,150,0)
 var lead
 for i in 5:
  var actor=load("res://npc.gd").new()
  root.add_child(actor)
  actor.setup(7,"Jordan",0)
  actor.set_tier(0)
  if not old and i!=1:
   if not actor.visual.equip_npc(load("res://jordan.gd").outfit(i+1)):
    quit(1)
    return
  actor.visual.scale=Vector3.ONE
  actor.position.x=(2-i)*.9
  actor.rotation.y=.22
  actor.animate(.01,0)
  if i==1:lead=actor
 for i in 3:await RenderingServer.frame_post_draw
 root.get_texture().get_image().save_png(out+"/jordan.png")
 if old:
  quit()
  return
 for part in lead.visual.rig.find_children("*","MeshInstance3D",true,false):
  if part.mesh==lead.parts.get("Headset"):
   push_error("Headset still attached")
   quit(1)
   return
 root.transparent_bg=true
 root.size=Vector2i(200,208)
 root.content_scale_size=Vector2i(200,208)
 cam.size=.43
 cam.position=Vector3(.9,1.66,-3)
 var sheet=Image.create_empty(600,208,false,Image.FORMAT_RGBA8)
 for i in 3:
  lead.visual.voice=1 if i==1 else 0
  lead.visual.expression=-1 if i==2 else 0
  lead.visual.face_clock=.316
  lead.visual.update_face(.001)
  lead.visual.bend("Head",.04*i,.04*i,-.04*i)
  for j in 3:await RenderingServer.frame_post_draw
  var frame=root.get_texture().get_image()
  frame.convert(Image.FORMAT_RGBA8)
  sheet.blit_rect(frame,Rect2i(0,0,200,208),Vector2i(200*i,0))
 sheet.save_png(out+"/portrait.png")
 quit()
