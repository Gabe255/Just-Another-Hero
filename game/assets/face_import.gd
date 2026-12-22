@tool
extends EditorScenePostImport
## Bind the separate ink, eye, brow and mouth pieces of our adult rigs.
## Append only, so existing tracks, skin indices and mechanical bones stay valid.
const PARTS={"FaceEyes":Vector3(0,1.696,.09),
 "FaceBrowL":Vector3(.043,1.722,.09),"FaceBrowR":Vector3(-.043,1.722,.09),
 "FaceMouth":Vector3(0,1.633,.108),"MaskLenses":Vector3(0,1.716,.10)}

func piece(mat:String,v:Vector3,masked:bool)->String:
 if v.z<.04 or absf(v.x)>.1:return ""
 if masked:
  if mat in ["Ink_Suit","Blue_Energy","Core_Energy","Arc_Energy"] and v.y>1.68 and v.y<1.77:return "MaskLenses"
  return ""
 if mat in ["Ink_Suit","Milk_Paint"] and v.y>1.682 and v.y<1.708:return "FaceEyes"
 if mat in ["Lip_Skin","Ink_Suit"] and v.y>1.62 and v.y<1.64:return "FaceMouth"
 if mat in ["Hair_Fabric","Brow_Fabric"] and v.y>1.71 and v.y<1.735 and absf(v.x)<.077 and v.z>.048:
  return "FaceBrowL" if v.x>0 else "FaceBrowR"
 return ""

# Reject entire islands crossing the feature boundary (e.g. curls next to the brows).
# Use rest coordinates to connect the duplicated vertices at UV seams.
func complete_features(keys,xyz,indices):
 var adjacent={}
 for i in range(0,indices.size(),3):
  for j in 3:
   var a=indices[i+j]
   var b=indices[i+(j+1)%3]
   adjacent.get_or_add(xyz[a],[]).append(b)
   adjacent.get_or_add(xyz[b],[]).append(a)
 var pending=[]
 for j in keys.size():
  if keys[j]=="":pending.append(j)
 while not pending.is_empty():
  var j=pending.pop_back()
  for k in adjacent.get(xyz[j],[]):
   if keys[k]!="":
    keys[k]=""
    pending.append(k)

func _post_import(scene):
 var rig=scene.find_children("*","Skeleton3D",true,false)[0]
 var body=scene.find_children("*","MeshInstance3D",true,false)[0]
 var head=rig.find_bone("Head")
 var rest=rig.get_bone_global_rest(head)
 var skin=body.skin.duplicate()
 var head_slot=-1
 for b in skin.get_bind_count():
  if skin.get_bind_name(b)=="Head":head_slot=b
 var height_scale=rest.origin.y/1.64
 if head_slot<0 or not is_finite(height_scale) or height_scale<.9 or height_scale>1.1:
  push_error("Unexpected head bind in "+get_source_file())
  return scene
 var masked=get_source_file().ends_with("PoweredHuman.glb")
 var slots={}
 var original=body.mesh
 var output=ImporterMesh.new()
 for i in original.get_surface_count():
  var material=original.surface_get_material(i)
  var arrays=original.surface_get_arrays(i)
  var xyz:PackedVector3Array=arrays[Mesh.ARRAY_VERTEX]
  var bones:PackedInt32Array=arrays[Mesh.ARRAY_BONES]
  var weights:PackedFloat32Array=arrays[Mesh.ARRAY_WEIGHTS]
  var stride=bones.size()/xyz.size()
  # Welded street bodies: one surface, UV.x tells which garment (tools/split_clothes.py).
  var garments=preload("res://assets/street_npcs/people.gd").TABLE.get(get_source_file().get_file().get_basename(),[]) if original.get_surface_count()==1 else []
  var uv=arrays[Mesh.ARRAY_TEX_UV]
  var places=[]
  for j in xyz.size():places.append(Vector4(xyz[j].x,xyz[j].y,xyz[j].z,int(uv[j].x*32) if garments else 0))
  var features=[]
  features.resize(xyz.size())
  features.fill("")
  for j in xyz.size():
   if bones[j*stride]!=head_slot or weights[j*stride]<.999:continue
   var v=xyz[j]
   v.y/=height_scale
   features[j]=piece(garments[int(uv[j].x*32)][0] if garments else material.resource_name,v,masked)
  if features.count("")!=features.size():
   complete_features(features,places,arrays[Mesh.ARRAY_INDEX])
  for j in xyz.size():
   var key=features[j]
   if key=="":continue
   if not slots.has(key):
    var idx=rig.add_bone(key)
    var pivot=Transform3D(Basis.IDENTITY,PARTS[key])
    pivot.origin.y*=height_scale
    rig.set_bone_parent(idx,head)
    rig.set_bone_rest(idx,rest.affine_inverse()*pivot)
    rig.reset_bone_pose(idx)
    slots[key]=skin.get_bind_count()
    skin.add_named_bind(key,pivot.affine_inverse())
   bones[j*stride]=slots[key]
  arrays[Mesh.ARRAY_BONES]=bones
  output.add_surface(Mesh.PRIMITIVE_TRIANGLES,arrays,[],{},material,original.surface_get_name(i))
 output.generate_lods(25,60,[])
 body.mesh=output.get_mesh()
 body.skin=skin
 return scene
