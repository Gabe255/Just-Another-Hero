extends RefCounted
## Copycat's "costume": a bath towel, a cardboard helmet and a lightning bolt he drew himself. The I is backwards.
static func dress(v,game):
 var b=game.block
 var glue=func(bone,p,size,color,turn=Vector3.ZERO):
  if v.rig==null or v.rig.find_bone(bone)<0:return null
  var socket=BoneAttachment3D.new()
  socket.bone_name=bone
  v.rig.add_child(socket)
  var n=b.box(socket,p,size,color)
  n.rotation=turn
  return n
 glue.call("Head",Vector3(0,.13,0),Vector3(.33,.34,.33),"b98a55")
 glue.call("Head",Vector3(0,.31,0),Vector3(.36,.03,.36),"a37745")
 for s in [-1,1]:
  glue.call("Head",Vector3(s*.075,.13,-.168),Vector3(.1,.06,.01),"fffdf4",Vector3(0,0,s*.35))
  glue.call("Head",Vector3(s*.075,.13,.168),Vector3(.1,.06,.01),"fffdf4",Vector3(0,0,-s*.35))
 glue.call("Spine1",Vector3(0,-.3,-.24),Vector3(.5,.95,.03),"ff8fb4",Vector3(.1,0,0)) # towel, worn as a cape
 glue.call("Spine1",Vector3(0,.13,-.2),Vector3(.62,.07,.12),"ff8fb4")
 for k in [[.03,.14,.5],[-.03,.02,-.5],[.03,-.1,.5]]:glue.call("Spine1",Vector3(k[0],k[1],.17),Vector3(.15,.05,.012),"ffd23c",Vector3(0,0,k[2]))
