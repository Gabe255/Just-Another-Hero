extends SceneTree
## Native regression coverage for outfit imports, lab props and street access.
var failures=0
const Wardrobe=preload("res://jordan.gd")

func check(ok,title):
 print("PASS " if ok else "FAIL ",title)
 if not ok:failures+=1

func _initialize():call_deferred("review")

func review():
 var paths=[]
 var reference=[]
 for day in [2,1,3,4,5]:
  var path=Wardrobe.outfit(day)
  check(path not in paths and Wardrobe.outfit(day+5)==path,"calendar "+path)
  paths.append(path)
  var n=load("res://npc.gd").new()
  if day%2:root.add_child(n)
  n.setup(7,"Jordan",0)
  if day!=2:
   check(n.visual.equip_npc(path),"equip "+path)
   n.wear("Headset:e8742f")
  if not n.is_inside_tree():root.add_child(n)
  n.set_tier(0)
  n.animate(.016,0)
  await process_frame
  await process_frame
  var rig=n.visual.rig
  var signature=[n.visual.player.get_animation_list()]
  # The GLB joint order is fixed. face_import.gd appends expression
  # controls in vertex discovery order, and avatar.gd resolves them by name.
  var controls={}
  for i in rig.get_bone_count():
   var bone=rig.get_bone_name(i)
   if i<52:signature.append([bone,rig.get_bone_parent(i)])
   else:controls[bone]=rig.get_bone_name(rig.get_bone_parent(i))
  signature.append(controls)
  if day==2:reference=signature
  check(signature==reference and rig.find_bone("FaceEyes")>=0 and rig.find_bone("FaceMouth")>=0,"skeleton, clips and facial rig")
  var clean=true
  for mi in rig.find_children("*","MeshInstance3D",true,false):
   if mi.mesh==n.parts.Headset:clean=false
  check(clean,"no headset")
  n.queue_free()
 var g=load("res://patrol.tscn").instantiate()
 g.profile.path="user://places-test-"+str(Time.get_ticks_usec())+".json"
 root.add_child(g)
 g.start(0)
 g.set_physics_process(false)
 var stage=g.cutscene
 for origin in 2:
  stage.origin=origin
  stage.build_lab()
  stage.lab_walls()
  await physics_frame
  var detail=stage.set_root.get_node("LabDetail")
  var angle=detail.rotor.rotation.y
  detail._process(.5)
  check(detail.rotor.rotation.y!=angle,"lab rotor "+str(origin))
  if origin==0:
   detail.alarm()
   detail._process(1.)
   check(detail.screen.text=="CONTAINMENT   60%","alarm numbers")
   detail._process(1.)
   detail.alarm()
   detail._process(.05)
   check(detail.screen.text=="CONTAINMENT   11%","shot change does not rewind alarm")
  for point in [Vector3(-3,0,2.2),Vector3(2.2,0,-1.2),Vector3(3.4,0,2.6),Vector3(2,0,1.9)]:
   var p=stage.LAB+point
   check(g.hero.ray(p+Vector3.UP*1.85,p+Vector3.UP*.1,3).is_empty(),"clue or bench "+str(point))
  stage.set_root.queue_free()
  await process_frame
 for pos in [Vector3(5,0,58),Vector3(71.28,12,-26),Vector3(-99.6,0,87.8)]:
  check(not g.hero.ray(pos+Vector3.UP*7,pos+Vector3.UP*.32).is_empty(),"solid "+str(pos))
 print("Place failures ",failures)
 quit(int(failures>0))
