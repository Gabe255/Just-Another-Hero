extends Node3D
## Comic-book impact words: a jagged starburst with a bold onomatopoeia that pops, wobbles and fades at the hit point.
const WORDS={"Jab":["POW!","BIFF!","WAP!"],"Cross":["WHAM!","SMACK!","THWACK!"],"Launcher":["KABLOOM!","KA-POW!","BOOM!"],
 "Blast":["ZZAP!","KRZZT!","FWOOM!"],"tackle":["BAM!","OOF!","THUD!"],"big":["KA-BLAM!","KRAKA-BOOM!","WHAMMO!"]}
const INKS=[["ffe14a","ff5a2a"],["5ff0ff","2a6cff"],["ff7ad9","ff2a5a"],["b6ff5a","1fae5a"]]
var pops=[]
var burst_mesh

func _ready():
 burst_mesh=ArrayMesh.new()
 var points=PackedVector3Array()
 var r=RandomNumberGenerator.new()
 r.seed=7
 for i in 14:
  var a=TAU*i/14.0
  var a2=TAU*(i+.5)/14.0
  points.append_array([Vector3.ZERO,Vector3(cos(a),sin(a),0)*r.randf_range(.9,1.15),Vector3(cos(a2),sin(a2),0)*.55])
  var a3=TAU*(i+1)/14.0
  points.append_array([Vector3.ZERO,Vector3(cos(a2),sin(a2),0)*.55,Vector3(cos(a3),sin(a3),0)*r.randf_range(.9,1.15)])
 var arrays=[]
 arrays.resize(Mesh.ARRAY_MAX)
 arrays[Mesh.ARRAY_VERTEX]=points
 burst_mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arrays)

func material(color):
 var m=StandardMaterial3D.new()
 m.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
 m.billboard_mode=BaseMaterial3D.BILLBOARD_ENABLED
 m.cull_mode=BaseMaterial3D.CULL_DISABLED
 m.no_depth_test=true
 m.albedo_color=Color(color)
 m.render_priority=1
 return m

func pop(at,move,combo=1):
 var key=move if WORDS.has(move) else "Jab"
 if combo>=5 and combo%5==0:key="big"
 var word=WORDS[key][randi()%WORDS[key].size()]
 var ink=INKS[0] if key in ["Jab","Cross","tackle"] else (INKS[1] if key=="Blast" else (INKS[2] if key=="big" else INKS[0]))
 var root=Node3D.new()
 add_child(root)
 root.global_position=at+Vector3(randf_range(-.25,.25),.35,0)
 var edge=MeshInstance3D.new()
 edge.mesh=burst_mesh
 edge.material_override=material("101018")
 edge.scale=Vector3.ONE*1.18
 root.add_child(edge)
 var burst=MeshInstance3D.new()
 burst.mesh=burst_mesh
 burst.material_override=material(ink[1])
 burst.material_override.render_priority=2
 root.add_child(burst)
 var l=Label3D.new()
 root.add_child(l)
 l.text=word
 l.font_size=110
 l.outline_size=34
 l.pixel_size=.0062
 l.modulate=Color(ink[0])
 l.outline_modulate=Color("101018")
 l.billboard=BaseMaterial3D.BILLBOARD_ENABLED
 l.no_depth_test=true
 l.render_priority=4
 l.outline_render_priority=3
 l.rotation.z=randf_range(-.22,.22)
 var heavy=key in ["Launcher","big"]
 root.set_meta("size",(1.25 if heavy else .85)+minf(combo,10)*.03)
 root.set_meta("tilt",randf_range(-.25,.25))
 pops.append([root,0.0])
 if pops.size()>6:
  pops[0][0].queue_free()
  pops.pop_front()

func _process(dt):
 for p in pops.duplicate():
  p[1]+=dt
  var t=p[1]
  var n=p[0]
  var size=float(n.get_meta("size"))
  # Overshoot pop, hold, then shrink away.
  var s=size*(ease(clampf(t/.12,0,1),.4)*1.0+.25*sin(clampf(t/.12,0,1)*PI))*(1.0-smoothstep(.45,.7,t))
  n.scale=Vector3.ONE*maxf(s,.001)
  n.position.y+=dt*.6
  n.get_child(1).rotation.z=float(n.get_meta("tilt"))+t*.8
  n.get_child(0).rotation.z=n.get_child(1).rotation.z
  if t>.7:
   n.queue_free()
   pops.erase(p)

func clear():
 for p in pops:p[0].queue_free()
 pops.clear()
