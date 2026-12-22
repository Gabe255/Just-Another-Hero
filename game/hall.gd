extends Node3D
## The Starlight Theater, where the Director runs the city like a show. The List hangs over the stage in lights.
const AT=Vector3(0,0,-600)
const STAGE=1.2
var game
var rows=[]
var cones=[]

func build(g):
 game=g
 position=AT
 var b=g.block
 var kit=preload("res://westbrook.gd").new()
 var lit=preload("res://westbrook.gd").new()
 b.box(self,Vector3(0,-.25,1),Vector3(42,.5,54),"33202c",true)
 b.box(self,Vector3(0,STAGE*.5,-16),Vector3(40,STAGE,16),"7a4d33",true)
 for k in 20:kit.detail(-19+k*2,STAGE+.004,-16,.05,.01,16,"5b3726")
 for x in [-20.5,20.5]:b.box(self,Vector3(x,10,1),Vector3(1,21,54),"4a1d2e",true)
 for z in [-25.0,27.0]:b.box(self,Vector3(0,10,z),Vector3(42,21,1),"381826",true)
 b.box(self,Vector3(0,20.6,1),Vector3(42,.6,54),"1b1220",true)
 # Gold arch, red curtains, footlights.
 for x in [-16.5,16.5]:
  b.box(self,Vector3(x,8,-8),Vector3(2.2,16,1.6),"c99a3c",true)
  for k in 5:kit.detail(x,1.6+k*3.2,-7.1,2.5,.35,.3,"ffe08a")
 b.box(self,Vector3(0,16.4,-8),Vector3(35,2.6,1.6),"c99a3c",true)
 for k in 17:lit.detail(-15+k*1.9,15.3,-7.1,.34,.34,.34,"ffe9b0","sphere")
 for side in [-1,1]:
  for k in 9:kit.detail(side*(15-k*.62),8.4,-9.4-(k%2)*.35,.62,14.4,.5,["a3203a","7f1730"][k%2],"cyl")
 for k in 7:kit.detail(0,14.6-k*.0,-9.3,29,.01,.01,"7f1730")
 for k in 19:kit.detail(-14+k*1.56,14.3+.35*(k%2),-9.2,1.5,2.0,.4,["a3203a","8c1a34"][k%2],"cyl")
 for k in 15:lit.detail(-14+k*2,STAGE+.12,-8.4,.5,.22,.3,"ffe6a8")
 # Seats, aisles with carpet lights, pillars to hide behind and catwalks to watch from.
 for r in 8:
  for c in range(-7,8):
   if abs(c)==3:continue
   var z=-2.2+r*2.9
   kit.detail(c*2.2,.42,z,1.7,.5,.8,"8c2436")
   kit.detail(c*2.2,1.0,z+.42,1.7,1.0,.22,"6f1a2b")
 for e in [-1,1]:
  for r in 11:lit.detail(e*6.6+.0,.03,-6+r*2.8,1.3,.02,.12,"ffb84a")
  for z in [0.0,9.0,18.0]:b.box(self,Vector3(e*17.6,8,z),Vector3(1.4,16,1.4),"5b2438",true)
  b.box(self,Vector3(e*13.5,10.5,8),Vector3(1.8,.3,32),"2a2030",true)
  kit.detail(e*12.65,11.2,8,.06,.06,32,"c99a3c")
 b.box(self,Vector3(0,10.5,23),Vector3(27,.3,1.8),"2a2030",true)
 for p in [Vector3(-9,0,-5.6),Vector3(9,0,-5.6),Vector3(-9,0,13),Vector3(10,0,6)]:
  b.box(self,p+Vector3(0,.9,0),Vector3(2.0,1.8,1.6),"6b4a35",true)
  kit.detail(p.x,1.0,p.z+.82,1.7,.2,.05,"c99a3c")
 # The List.
 b.box(self,Vector3(0,8.6,-24.2),Vector3(17,14.4,.5),"0d0f1a")
 for k in 20:
  lit.detail(-8.1+k*.853,15.9,-23.9,.3,.3,.2,"ffe9b0","sphere")
  lit.detail(-8.1+k*.853,1.6,-23.9,.3,.3,.2,"ffe9b0","sphere")
 for k in 20:
  var l=Label3D.new()
  add_child(l)
  l.position=Vector3(-4.1 if k<10 else 4.1,13.6-(k%10)*1.2,-23.9)
  l.font=g.moments.HEAD
  l.font_size=72
  l.outline_size=10
  l.pixel_size=.0088
  rows.append(l)
 kit.batch(self)
 var before=get_child_count()
 lit.batch(self)
 for k in range(before,get_child_count()):get_child(k).multimesh.mesh.material.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
 kit.free()
 lit.free()
 for spec in [[Vector3(-7,0,-14),"ffd9a0"],[Vector3(7,0,-14),"ff9ad0"],[Vector3(0,0,-19),"9fd0ff"]]:cones.append(cone(spec[0],spec[1]))
 for spec in [[Vector3(0,11,-13),"ffe2b8",2.6,30.0],[Vector3(0,12,2),"ffc9a0",2.2,34.0],[Vector3(0,9,18),"e59ac0",2.0,30.0]]:
  var light=OmniLight3D.new()
  add_child(light)
  light.position=spec[0]
  light.light_color=Color(spec[1])
  light.light_energy=spec[2]
  light.omni_range=spec[3]
  light.omni_attenuation=.7
 write_list()

func cone(p,color):
 var n=MeshInstance3D.new()
 add_child(n)
 n.mesh=CylinderMesh.new()
 n.mesh.top_radius=.35
 n.mesh.bottom_radius=3.2
 n.mesh.height=15
 n.mesh.cap_top=false
 n.mesh.cap_bottom=false
 n.position=p+Vector3.UP*(STAGE+7.5)
 var m=StandardMaterial3D.new()
 m.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
 m.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
 m.blend_mode=BaseMaterial3D.BLEND_MODE_ADD
 m.cull_mode=BaseMaterial3D.CULL_DISABLED
 m.albedo_color=Color(Color(color),.13)
 n.material_override=m
 return n

func write_list(dark=false):
 var names=game.grade.FAMOUS.filter(func(n):return n not in game.city.data.gone)
 var at=game.grade.place()
 names.insert(mini(at-1,names.size()),"Just Another Hero")
 for k in rows.size():
  var mine=k<names.size() and names[k]=="Just Another Hero"
  rows[k].text="%d   %s"%[k+1,names[k]] if k<names.size() and not dark else ""
  rows[k].modulate=Color("ffd23c") if mine else Color("fff4d8")

var beat=0.0
func tick(dt):
 beat+=dt
 for k in cones.size():cones[k].rotation=Vector3(sin(beat*.6+k*2)*.1,0,cos(beat*.5+k*1.7)*.16)
 var b=game.block
 b.env.ambient_light_color=Color("d6b4d0")
 b.env.ambient_light_energy=.95
 b.env.fog_density=0.0
 b.sun.light_energy=0.0
