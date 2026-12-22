extends SceneTree
## Renders the story issue covers (game/assets/ui/covers/N_HERO.jpg). Run with a display:
## godot --path game --resolution 688x940 --rendering-method gl_compatibility --script ../tools/covers.gd
const AVATAR=preload("res://avatar.gd")
const HEAD=preload("res://assets/fonts/OpenSans-ExtraBoldItalic.ttf")
const INK=Color("0d0f1a")
# [sky, rays, cry, cast: [who, position, turn, clip or pose, clip time, scale]]
const COVERS={
 1:["1d2f7a","4d78ff","JUST ANOTHER... WHO?",[["YOU",Vector3(0,-.15,.6),.35,"fists",0,1.25]]],
 2:["c98a12","ffd94a","LAST PLACE HAS TO START SOMEWHERE!",[["GoldStandard",Vector3(.35,.0,-1.5),-.15,"Idle",.4,1.75],["YOU",Vector3(-.55,-.45,.9),.5,"fists",0,1.1]]],
 3:["a83a16","ff8a3d","WHO WROTE THIS?!",[["Crashout",Vector3(.1,.1,-1.0),.1,"Cheer",.55,1.75],["YOU",Vector3(-.75,-.6,1.2),2.7,"brace",0,1.0]]],
 4:["1c1147","7a4bff","WHO TURNED OFF THE CITY?",[["Nocturnal",Vector3(.15,.45,-.8),-.1,"Hover",.4,1.6],["YOU",Vector3(-.7,-.65,1.2),2.6,"fists",0,1.0]]],
 5:["b8326f","ff9ac4","ONE OF THEM IS THE REAL ONE!",[["YOU",Vector3(-.62,-.2,.3),.25,"fists",0,1.2],["COPYCAT",Vector3(.62,-.2,.3),-.25,"fists",0,1.2]]],
 6:["7a1d1d","ff5a45","TOO HEAVY TO CARRY!",[["Heavyweight",Vector3(.2,.05,-1.1),-.1,"Cheer",.5,1.75],["Rubberband",Vector3(.85,-.6,1.0),-.7,"Idle",.4,.98],["YOU",Vector3(-.75,-.6,1.1),2.7,"brace",0,1.0]]],
 7:["3d0d22","d6325a","MEET THE MAN WITH THE SCRIPT!",[["TheDirector",Vector3(0,.2,-1.9),0,"Idle",.3,2.0],["JORDAN",Vector3(.62,-.65,1.0),-.4,"alarm",0,1.0],["YOU",Vector3(-.62,-.6,1.1),.4,"fists",0,1.05]]],
 8:["2a62d8","ffe27a","THERE CAN ONLY BE ONE! ...WAIT.",[["YOU",Vector3(0,-.42,1.3),.1,"fists",0,1.15],["Daybreak",Vector3(-.85,-.1,-.3),.3,"Idle",.4,1.15],["GoldStandard",Vector3(.85,-.1,-.3),-.3,"Idle",.4,1.15],["Crashout",Vector3(-1.45,.2,-1.7),.3,"Cheer",.5,1.15],["Heavyweight",Vector3(1.4,.2,-1.7),-.3,"Cheer",.5,1.15],["Rubberband",Vector3(.45,.35,-2.1),-.1,"Cheer",.5,1.15],["COPYCAT",Vector3(-.45,.35,-2.1),.1,"Cheer",.5,1.15]]]}
var film
var back=Control.new()
var front=Control.new()
var spec=[]
var number=1

func _initialize():call_deferred("run")
func run():
 var game=load("res://patrol.tscn").instantiate()
 game.profile.path="user://covers.json"
 root.add_child(game)
 film=game.cutscene
 var world=SubViewport.new()
 world.own_world_3d=true
 world.size=Vector2i(688,940)
 world.render_target_update_mode=SubViewport.UPDATE_ALWAYS
 world.msaa_3d=Viewport.MSAA_4X
 root.add_child(world)
 var paper=SubViewport.new()
 paper.size=Vector2i(688,940)
 paper.render_target_update_mode=SubViewport.UPDATE_ALWAYS
 root.add_child(paper)
 paper.add_child(back)
 world.add_child(front)
 var wall=Sprite3D.new()
 wall.texture=paper.get_texture()
 wall.shaded=false
 world.add_child(wall)
 back.draw.connect(draw_back)
 front.draw.connect(draw_front)
 var env=WorldEnvironment.new()
 env.environment=Environment.new()
 env.environment.background_mode=Environment.BG_COLOR
 env.environment.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
 env.environment.ambient_light_color=Color("aab6e6")
 env.environment.ambient_light_energy=.6
 world.add_child(env)
 for l in [[Vector3(-38,-32,0),"fff1d8",1.3],[Vector3(-12,150,0),"7fb4ff",.6]]:
  var sun=DirectionalLight3D.new()
  sun.rotation_degrees=l[0]
  sun.light_color=Color(l[1])
  sun.light_energy=l[2]
  world.add_child(sun)
 var cam=Camera3D.new()
 world.add_child(cam)
 cam.position=Vector3(0,1.15,6.4)
 cam.rotation.x=.07
 cam.fov=36
 # The drawn backdrop fills the frame, far behind everybody.
 wall.position=cam.position-cam.basis.z*14
 wall.rotation=cam.rotation
 wall.pixel_size=2*14*tan(deg_to_rad(18))/940
 cam.make_current()
 for origin in 2:
  for n in COVERS:
   number=n
   spec=COVERS[n]
   back.queue_redraw()
   front.queue_redraw()
   var made=[]
   for c in spec[3]:
    var v=AVATAR.new()
    world.add_child(v)
    made.append(v)
    if c[0]=="YOU":v.equip(origin)
    elif c[0]=="JORDAN" or c[0]=="COPYCAT":
     if c[0]=="COPYCAT":v.equip_npc("res://assets/street_npcs/RobberTrack.glb")
     else:
      var who=preload("res://npc.gd").new()
      who.visual=v
      v.equip(AVATAR.CIVILIAN)
      who.tint(who.look_for(0))
      who.queue_free()
     if c[0]=="COPYCAT":preload("res://copycat.gd").dress(v,game)
    else:v.equip_npc("res://assets/supporting/%s.glb"%c[0])
    v.position=c[1]+Vector3.UP*.9*c[5]
    v.scale=Vector3.ONE*c[5]
    v.rotation.y=PI+c[2]
    if film.POSES.has(c[3]):
     film.poses.clear()
     v.player.stop()
     film.pose(v,c[3],1.0)
    else:
     v.player.play(c[3])
     v.player.seek(c[4],true)
     v.player.pause()
   for i in 4:await process_frame
   var img=world.get_texture().get_image()
   img.resize(516,705,Image.INTERPOLATE_LANCZOS)
   img.save_jpg("res://assets/ui/covers/%d_%d.jpg"%[n,origin],.84)
   for v in made:v.queue_free()
   await process_frame
 quit()

func draw_back():
 back.draw_rect(Rect2(0,0,688,940),Color(spec[0]))
 var mid=Vector2(344,430)
 for k in 18:
  var a=k*TAU/18
  back.draw_colored_polygon([mid,mid+Vector2.from_angle(a)*1100,mid+Vector2.from_angle(a+TAU/36)*1100],Color(Color(spec[1]),.42))
 for y in 26:
  for x in 26:
   var p=Vector2(x*28+(y%2)*14,940-y*22)
   back.draw_circle(p,lerpf(12,0,y/26.0),Color(INK,.5))
 back.draw_circle(mid,250,Color(Color(spec[1]),.5))

func draw_front():
 var cry=spec[2]
 var size=46
 while HEAD.get_string_size(cry,HORIZONTAL_ALIGNMENT_LEFT,-1,size).x>590:size-=1
 var w=HEAD.get_string_size(cry,HORIZONTAL_ALIGNMENT_LEFT,-1,size).x
 var x=344-w*.5
 front.draw_colored_polygon([Vector2(x-30,846),Vector2(x+w+38,836),Vector2(x+w+26,914),Vector2(x-38,922)],INK)
 front.draw_colored_polygon([Vector2(x-22,852),Vector2(x+w+30,843),Vector2(x+w+19,907),Vector2(x-29,915)],Color("ffd23c"))
 front.draw_string(HEAD,Vector2(x,896),cry,HORIZONTAL_ALIGNMENT_LEFT,-1,size,INK)
