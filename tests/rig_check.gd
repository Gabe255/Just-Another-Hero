extends SceneTree
# After -- : export folder, then optional character ids (default: the three protagonists).
func _initialize():
 var args=OS.get_cmdline_user_args()
 var folder=args[0]
 var ids=args.slice(1) if args.size()>1 else ["PoweredHuman","ArmoredHero","Civilian"]
 var passed=true
 for id in ids:
  if not check(folder.path_join(id+".glb"),id):passed=false
 print("RESULT ", "OK" if passed else "FAILED")
 quit(0 if passed else 1)

func check(path,id):
 var doc=GLTFDocument.new()
 var data=GLTFState.new()
 if doc.append_from_file(path,data)!=OK:return false
 var scene=doc.generate_scene(data)
 root.add_child(scene)
 var rig=scene.find_children("*","Skeleton3D",true,false)[0]
 var player=scene.find_children("*","AnimationPlayer",true,false)[0]
 var mesh=scene.find_children("*","MeshInstance3D",true,false)[0]
 print(id," / bones ",rig.get_bone_count()," / skin ",mesh.skin.get_bind_count()," / triangles ",mesh.mesh.get_faces().size()/3," / clips ",player.get_animation_list())
 if mesh.skin.get_bind_count()!=rig.get_bone_count():return false
 if id=="ArmoredHero":
  var rest=rig.get_bone_pose_scale(rig.find_bone("Wing.L"))
  print("  initial wing scale ",rest)
  if rest.x>0.01:return false
 var required=["Hips","Spine","Spine1","Spine2","Neck","Head"]
 for side in [".L",".R"]:
  for part in ["Shoulder","UpperArm","ForeArm","Hand","Index1","Little3","Thumb2","UpLeg","Leg","Foot","Toes"]:
   required.append(part+side)
 for k in required:
  if rig.find_bone(k)<0:
   print("Missing bone ",k)
   return false
 var tracks={"Idle":"Spine2"}
 if id=="ArmoredHero":
  tracks.Wings="Wing.L"
  tracks.Unseal="Helmet"
 for clip in tracks:
  if not player.has_animation(clip): return false
  player.play(clip)
  player.seek(0,true)
  var idx=rig.find_bone(tracks[clip])
  var start=rig.get_bone_pose(idx)
  var length=player.current_animation_length
  var changed=false
  for sample in 25:
   player.seek(length*sample/24,true)
   var pose=rig.get_bone_pose(idx)
   if not pose.is_equal_approx(start):changed=true
   for i in rig.get_bone_count():
    if not rig.get_bone_global_pose(i).is_finite(): return false
  var end=rig.get_bone_pose(idx)
  if not changed:return false
  if clip=="Idle" and not end.is_equal_approx(start):return false
  if clip=="Wings" and (start.basis.get_scale().x>.01 or end.basis.get_scale().x<.99):return false
  if clip=="Unseal" and (start.basis.get_scale().x<.99 or end.basis.get_scale().x>.01):return false
  print("  ",clip," ",length," s, pose OK")
 scene.free()
 return true
