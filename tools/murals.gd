extends SceneTree
## Cuts out the figures for the wall murals, then tools/murals.py paints them. Run with a display:
## OUT=/some/dir godot --path game --resolution 900x900 --rendering-method gl_compatibility --script ../tools/murals.gd
const AVATAR=preload("res://avatar.gd")
# name: [who, pose or clip, clip time, turn, camera height, look height, distance]
const CUTS={"you0":["0","fists",0,.45,.35,1.25,2.6],"you1":["1","fists",0,-.45,.35,1.25,2.6],"daybreak":["Daybreak","Hover",.4,.5,.5,1.35,3.0],
 "kid":["PedKid","brace",0,-.5,1.0,1.0,2.7],"elder":["PedElder","fists",0,.45,1.3,1.45,2.4],"jordan":["JORDAN","fists",0,-.35,1.3,1.45,2.4],"student":["PedStudent","fists",0,.1,1.3,1.45,2.4]}
func _initialize():call_deferred("run")
func run():
 var game=load("res://patrol.tscn").instantiate()
 game.profile.path="user://murals.json"
 root.add_child(game)
 var film=game.cutscene
 var world=SubViewport.new()
 world.own_world_3d=true
 world.transparent_bg=true
 world.size=Vector2i(900,900)
 world.render_target_update_mode=SubViewport.UPDATE_ALWAYS
 world.msaa_3d=Viewport.MSAA_4X
 root.add_child(world)
 var env=WorldEnvironment.new()
 env.environment=Environment.new()
 env.environment.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
 env.environment.ambient_light_color=Color("ffffff")
 env.environment.ambient_light_energy=.45
 world.add_child(env)
 var sun=DirectionalLight3D.new()
 sun.rotation_degrees=Vector3(-35,-45,0)
 sun.light_energy=1.4
 world.add_child(sun)
 var cam=Camera3D.new()
 world.add_child(cam)
 cam.fov=40
 cam.make_current()
 for name in CUTS:
  var c=CUTS[name]
  var v=null
  var holder=null
  if c[0].begins_with("Ped") or c[0]=="JORDAN":
   holder=preload("res://npc.gd").new()
   world.add_child(holder)
   holder.setup(41,"Jordan" if c[0]=="JORDAN" else "X",0 if c[0]=="JORDAN" else -1,"" if c[0]=="JORDAN" else "res://assets/street_npcs/%s.glb"%c[0])
   v=holder.visual
  else:
   v=AVATAR.new()
   world.add_child(v)
   if c[0].length()==1:v.equip(int(c[0]))
   else:v.equip_npc("res://assets/supporting/%s.glb"%c[0])
   v.position.y=.9
  (holder if holder else v).rotation.y=PI+c[3]
  if film.POSES.has(c[1]):
   film.poses.clear()
   v.player.stop()
   film.pose(v,c[1],1.0)
  else:
   v.player.play(c[1])
   v.player.seek(c[2],true)
   v.player.pause()
  cam.position=Vector3(0,c[4],c[6])
  cam.look_at(Vector3(0,c[5],0))
  for i in 5:await process_frame
  world.get_texture().get_image().save_png("%s/%s.png"%[OS.get_environment("OUT"),name])
  (holder if holder else v).queue_free()
  await process_frame
 quit()
