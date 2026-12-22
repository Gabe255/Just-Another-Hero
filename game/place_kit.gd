extends Node3D
## Local, disposable batches. One draw per primitive family for each group
## that needs to disappear together (wall, ceiling, rotor, street corner).
const BLACK="0d0f1a"
const PAPER="fbf4e2"
const GOLD="ffd23c"
const Kit=preload("res://westbrook.gd")
const INKS=preload("res://place_ink.gdshader")
var lite=preload("res://patrol.gd").lite()
var brush=Kit.new()
var body:StaticBody3D

func mount(parent,p=Vector3.ZERO,yaw=0.0):
 parent.add_child(self)
 position=p
 rotation.y=yaw
 brush.srgb=RenderingServer.get_current_rendering_method()!="gl_compatibility"
 return self

func b(x,y,z,w,h,d,c,kind="box",yaw=0.0):
 brush.detail(x,y,z,w,h,d,c,kind,yaw)

func line(a:Vector3,end:Vector3,r,c,kind="cyl"):
 var v=end-a
 var axis=v.normalized()
 var right=axis.cross(Vector3.BACK if abs(axis.z)<.95 else Vector3.RIGHT).normalized()
 var basis=Basis(right*r,axis*v.length(),right.cross(axis)*r)
 brush.pieces.append([Transform3D(basis,(a+end)*.5),Color(c.trim_prefix("+")).srgb_to_linear(),kind,.9 if c.begins_with("+") else .0])

func box_hit(x,y,z,w,h,d,layer=2):
 if not body:
  body=StaticBody3D.new()
  body.collision_layer=layer
  body.collision_mask=0
  add_child(body)
 var shape=CollisionShape3D.new()
 shape.shape=BoxShape3D.new()
 shape.shape.size=Vector3(w,h,d)
 shape.position=Vector3(x,y,z)
 body.add_child(shape)

func finish(reach=0.):
 var start=get_child_count()
 brush.batch(self)
 brush.free()
 var mat=ShaderMaterial.new()
 mat.shader=INKS
 for i in range(start,get_child_count()):
  var n=get_child(i)
  n.material_override=mat
  n.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
  n.visibility_range_end=reach
 return self
