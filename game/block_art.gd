extends RefCounted
## Use the street's existing per-cell MultiMeshes, night shader and reach
## limits. Locations are deterministic, without consuming gameplay RNG.
const INK="0d0f1a"
const GOLD="ffd23c"
const PAPER="fbf4e2"
const TEAL="128684"
const PAINT=["e4484a",TEAL,"e98539","85568c","3b698b",GOLD]

static func beam(d,a:Vector3,b:Vector3,w,c):
 var axis=(b-a).normalized()
 var side=axis.cross(Vector3.RIGHT if abs(axis.x)<.95 else Vector3.BACK).normalized()
 var frame=Basis(side*w,axis*(b-a).length(),side.cross(axis)*w)
 d.pieces.append([Transform3D(frame,(a+b)*.5),Color(c.trim_prefix("+")).srgb_to_linear(),"box",.9 if c.begins_with("+") else .0])

static func hit(body,p,size):
 var shape=CollisionShape3D.new()
 shape.shape=BoxShape3D.new()
 shape.shape.size=size
 shape.position=p
 body.add_child(shape)

static func west(d,s,i,z,h):
 var lite=preload("res://patrol.gd").lite()
 var motif=posmod(i+(3 if s>0 else 0),5)
 var tone=[PAPER,"a64739","2c415b","13736f","e49642"][motif]
 # Distinct bays above the shop signs. The fire-escape landing stays clear.
 for edge in [-1,1]:
  d.detail(s*12.26,h*.5+1.94,z+edge*4.72,.32,h-4,.38,tone)
  for y in [3.86,h-.77]:d.detail(s*12.15,y,z+edge*4.72,.5,.32,.48,PAPER)
 d.detail(s*12.22,h-.62,z,.47,.29,9.64,tone)
 for floor_id in range(1,int((h-.4)/3)):
  var y=3*floor_id+1.75
  for j in range(-2,3):
   if i%3==1 and abs(j)<2:continue
   var center=z+j*1.83
   match motif:
    0,3:
     for e in [-1,1]:
      d.detail(s*12.24,y,center+e*.69,.16,1.97,.14,tone)
      beam(d,Vector3(s*12.22,y+.94,center+e*.72),Vector3(s*12.22,y+1.32,center),.15,tone)
     d.detail(s*12.19,y+1.23,center,.23,.33,.22,GOLD)
    1,4:
     d.detail(s*12.19,y+.84,center,.39,.32,1.56,tone)
     if not lite:
      for k in 4:d.detail(s*11.98,y+.84,center-.61+.4*k,.05,.31,.15,PAPER)
    2:
     d.detail(s*12.33,y,center,.12,2.83,1.64,"142738")
     d.detail(s*12.24,y,center,.08,2.56,1.38,"486288")
     d.detail(s*12.16,y+.47,center,.1,.09,1.39,GOLD)
   if not lite and posmod(j+floor_id+i,3)==1:
    d.detail(s*12.13,y-.8,center,.4,.32,1.24,"9c5038")
    for k in 5:
     d.detail(s*12.08,y-.57,center-.47+.236*k,.34,.38,.34,"409550","sphere")
     d.detail(s*11.95,y-.45,center-.47+.236*k,.16,.16,.16,PAINT[posmod(i+k,6)],"sphere")
 if i==4 and s<0:
  print_wall(d,Vector3(-12.02,9.94,z),PI/2,8.53,1.83)
 if i==2 and s<0:
  print_wall(d,Vector3(-25.91,1.47,z+1.75),-PI/2,2.81,2.56)
 # Service doors and cut-throughs remain at their original coordinates.
 if lite:return
 var side=-1 if d.kit.passage(s,z)==1 else 1
 var at=z-1.24*side
 if i%3!=1:
  var patch=StaticBody3D.new()
  d.add_child(patch)
  var x=s*20.36
  var at_z=z-3.36
  if i%2==0:
   # Herb planters tucked up against the parapet.
   d.detail(x,h+.26,at_z,3.06,.52,1.24,"864130")
   for e in [-1,1]:d.detail(x,h+.52,at_z+e*.61,3.18,.1,.1,PAPER)
   for j in 7:
    var u=x-1.26+j*.42
    d.detail(u,h+.74,at_z,.67,.73,.96,["4c9443","7ec34e","215940"][j%3],"sphere")
    d.detail(u,h+1.04,at_z+.11,.24,.22,.27,PAINT[j%6],"sphere")
   hit(patch,Vector3(x,h+.47,at_z),Vector3(3.13,.94,1.26))
  else:
   # Two opposing seats on striped roof rugs.
   d.detail(x,h+.014,at_z,3.4,.022,1.93,TEAL)
   for j in range(-4,5):d.detail(x+j*.33,h+.029,at_z,.073,.018,1.88,PAPER)
   d.detail(x,h+.3,at_z,.84,.6,.84,"ce6342","cyl")
   for e in [-1,1]:
    d.detail(x+e*1.18,h+.22,at_z,.74,.44,1.45,"b5533e")
    d.detail(x+e*1.18,h+.48,at_z,.78,.15,1.51,GOLD)
    hit(patch,Vector3(x+e*1.18,h+.28,at_z),Vector3(.78,.56,1.51))
   hit(patch,Vector3(x,h+.3,at_z),Vector3(.81,.6,.81))
 if i%2==0:
  for j in 2:
   d.detail(s*25.998,.33+j*.61,at,.75,.58,1.02,"946040")
   for k in [-1,1]:d.detail(s*26.384,.33+j*.61,at+k*.32,.04,.59,.098,"d5ad69")
  var crates=StaticBody3D.new()
  d.add_child(crates)
  hit(crates,Vector3(s*26,.62,at),Vector3(.79,1.24,1.03))
 if i in [0,2,4,6]:
  for j in range(-4,5):
   var top=7.28+.032*j*j
   var q=z+j*.88
   beam(d,Vector3(s*26.04,top,q),Vector3(s*26.04,7.28+.032*(j+1)*(j+1),q+.88),.035,INK)
   var c=PAINT[posmod(i+j,6)]
   d.detail(s*26.04,top-.44,q,.06,.86,.61,c)
   d.detail(s*26.04,top-.19,q,.07,.32,.83,c)
   d.detail(s*26.08,top-.1,q,.05,.15,.15,PAPER)
  for e in [-1,1]:d.detail(s*25.8,7.87,z+e*3.98,.8,.1,.09,INK)

static func facade(d,x,z,w,depth,h):
 # Three facade systems tied to address, independent of tower height.
 var variant=posmod(roundi(x/7.5)+roundi(z/20),3)
 var accent=[GOLD,"88ded9","ed774a"][variant]
 var lite=preload("res://patrol.gd").lite()
 for side in [-1,1]:
  var face=z+side*(depth/2+.21)
  for j in range(6,int(h)-3,9):
   var level=minf(8.94,h-j-.75)
   match variant:
    0:
     for e in [-1,1]:
      var a=Vector3(x+e*w*.405,j,face)
      var end=Vector3(x-e*w*.405,j+level,face)
      beam(d,a,end,.36,INK)
      beam(d,a+Vector3.BACK*.21*side,end+Vector3.BACK*.21*side,.15,accent)
     d.detail(x,j+level*.5,face,.95,.95,.56,accent,"cyl")
    1:
     for n in 3:
      if j+n*3>h-.4:break
      d.detail(x,j+n*3,face,w-.82,.56,.21,"183d58")
      d.detail(x,j+n*3+.22,face+side*.125,w-.82,.13,.068,"+57ded4")
     for e in [-1,1]:d.detail(x+e*w*.27,j+level*.5,face,.36,level,.45,PAPER)
    2:
     for n in 5:
      var u=x+(n-2)*w*.18
      var rise=level-.82*abs(n-2)
      d.detail(u,j+rise*.5,face,.67,rise,.29,"582844")
      d.detail(u,j+rise*.5,face+.17*side,.21,rise,.08,accent)
      d.detail(u,j+rise,face+.19*side,.66,.33,.11,"+ffcc74")
   if not lite:
    var wall=x+side*(w/2+.16)
    for n in 4:
     var t=z+(n-1.5)*depth*.23
     d.detail(wall,j+level*.5,t,.25,level,.33,accent)
     d.detail(wall,j,t,.33,.36,depth*.23,INK)

static func district(d,part):
 var lite=preload("res://patrol.gd").lite()
 match part:
  "harbor":harbor(d,lite)
  "park":park(d,lite)
  "strip":strip(d,lite)
  "bayview":gardens(d,lite)

static func strip(d,lite):
 # Stepped bulbs, record halos and equalizers over the marquee line.
 for side in [-1,1]:
  var x=80+side*8.72
  for j in 6:
   var z=-54-12*j
   var c="+"+d.NEON[posmod(j*2+side,6)]
   var style=posmod(j+side,3)
   if style==0:
    for e in [-1,1]:
     for k in 4:
      var u=z+e*(.4+k*.93)
      beam(d,Vector3(x,3.77,u),Vector3(x,4.72,u+e*.69),.16,c)
      beam(d,Vector3(x,4.72,u+e*.69),Vector3(x,3.77,u+e*1.3),.11,"+ffd23c")
   elif style==1:
    for i in 3:
     var q=z+(i-1)*2.48
     d.detail(x,4.6,q,.24,1.93,1.93,INK,"sphere")
     d.detail(x-side*.14,4.6,q,.06,.74,.74,c,"sphere")
     if lite:continue
     for n in 16:
      var a=n*PI/8
      beam(d,Vector3(x-side*.08,4.6+sin(a),q+cos(a)),Vector3(x-side*.08,4.6+sin(a+PI/8),q+cos(a+PI/8)),.085,c)
   else:
    for n in 24:
     d.detail(x,4.33,z-4.22+n*.365,.21,.47+absf(sin(n*.53))*1.14,.21,c if n%2 else "+ffc254")

static func harbor(d,lite):
 for j in 3:
  var z=-22+j*22
  var c=["ee7e2e","51cbac","e54947"][j]
  for e in [-1,1]:
   # Framed roller doors. The loading aprons remain clear for traffic.
   for s in [-1,1]:
    var u=z+e*4.2+s*2.29
    d.detail(74.22,2.64,u,.33,5.25,.29,c)
    for n in 5:d.detail(74.39,.3+n*.47,u,.05,.19,.29,INK)
   d.detail(74.33,2.08,z+e*4.2,.08,.48,4.3,c)
   for n in 6:d.detail(74.34,3.72,z+e*4.2+(n-2.5)*.61,.06,.53,.5,INK)
   d.detail(74.45,5.92,z+e*4.2,.57,.64,5.45,c)
   for n in 6:d.detail(74.75,5.91,z+e*4.2-2.12+n*.85,.05,.32,.59,INK)
   d.detail(74.24,5.9,z+e*8.58,.38,11.8,.46,c)
   d.detail(74.23,11.44,z+e*4.28,.41,.41,8.68,c)
   hit(d.body,Vector3(74.79,5.62,z+e*4.2),Vector3(1.58,1.04,5.41))
  # Twin process pipes with flange collars.
  for e in [-1,1]:
   d.detail(74.33,3.09,z+e*.59,.44,6.18,.44,"6d809e","cyl")
   beam(d,Vector3(74.33,6.18,z+e*.59),Vector3(74,6.38,z+e*.59),.42,"6d809e")
   if not lite:
    for i in 3:d.detail(74.33,.47+i*2,z+e*.59,.61,.23,.61,c,"cyl")
  hit(d.body,Vector3(74.22,3.09,z),Vector3(.66,6.18,1.67))
  if j==1:continue
  # Rooftop condenser stacks along the end wall, away from the ridge.
  for q in 2:
   var at=Vector3(71.28,12.6,z-4+q*7)
   var size=3.3+j*.48+q
   d.detail(at.x,at.y+size*.5,at.z,2.08,size,2.08,c,"cyl")
   for i in 3:d.detail(at.x,at.y+size*(i+.5)/3,at.z,2.18,.19,2.18,PAPER,"cyl")
   d.detail(at.x,at.y+size,at.z,2.23,.33,2.23,INK,"cyl")
   hit(d.body,at+Vector3.UP*(size*.5+.08),Vector3(1.96,size+.16,1.96))

static func park(d,lite):
 # Refit the existing concession stand without moving its service point.
 d.detail(5,1.24,58,1.98,.1,1.18,PAPER)
 d.detail(5,.19,58,1.94,.23,1.12,INK)
 hit(d.body,Vector3(5,.64,58),Vector3(1.93,1.28,1.16))
 hit(d.body,Vector3(5,1.86,58),Vector3(.09,1.26,.09))
 hit(d.body,Vector3(5,2.58,58),Vector3(2.38,.36,2.38))
 for s in [-1,1]:
  for c in [-1,1]:
   d.detail(5+s*.65,.35,58+c*.52,.63,.63,.17,INK,"sphere")
   d.detail(5+s*.65,.35,58+c*.6,.35,.35,.1,PAPER,"sphere")
 for i in 18:
  var a=TAU*i/18
  var p=Vector3(5+cos(a)*1.18,2.45,58+sin(a)*1.18)
  var color=PAPER if i%2 else "ee3634"
  beam(d,p,Vector3(5,2.98,58),.108,color)
  d.detail(p.x,p.y,p.z,.18,.31,.45,color,"sphere",-a)
 for i in 3:
  d.detail(5.34+i*.19,1.45,58.22,.14,.32,.14,[GOLD,"e64630",TEAL][i],"cyl")
  d.detail(5.34+i*.19,1.64,58.22,.07,.11,.07,PAPER,"cone")
 if lite:return
 for j in 6:
  d.detail(4.49,1.31,57.64+j*.14,.65,.054,.11,INK)
  d.detail(4.49,1.38,57.64+j*.14,.42,.13,.128,"b53e22","sphere")
 # A flower mosaic made of paving inlays around the bandstand.
 for j in 20:
  var a=j*TAU/20
  d.detail(-18+cos(a)*4.5,.011,62+sin(a)*4.5,1.86,.013,.71,PAINT[j%6],"box",-a)

static func gardens(d,lite):
 for i in 4:
  var t=[53.,65.,99.,111.][i]
  for e in [-1,1]:
   for along in [false,true]:
    var out=Vector3(0,0,-e) if along else Vector3(-e,0,0)
    var side=Vector3(out.z,0,-out.x)
    var front=Vector3(t,0,82+e*12) if along else Vector3(82+e*12,0,t)
    front+=out*4.12
    var yaw=atan2(out.x,out.z)
    var theme=posmod(i+e+int(along),4)
    var color=PAINT[theme]
    var latch=front+side*.32
    d.detail(latch.x,1.02,latch.z,.14,.14,.14,GOLD,"sphere")
    # Coastal gables alternate between a fanlight and timber trusses.
    # Follow the roof pitch and keep all trim on the existing house.
    var gable=front+out*.31+Vector3.UP*4.36
    for s in [-1,1]:
     beam(d,gable+side*3.76*s,gable+Vector3.UP*1.94,.17,color)
    d.detail(gable.x,4.36,gable.z,7.12,.21,.16,color,"box",yaw)
    if theme<2:
     d.detail(gable.x,4.49,gable.z,2.14,2.1,.18,INK,"sphere",yaw)
     var glass=gable+out*.12
     d.detail(glass.x,4.49,glass.z,1.91,1.88,.14,"486288","sphere",yaw)
     for j in 7:
      var a=j*PI/6
      var base_ray=glass+out*.075+Vector3.UP*.13
      beam(d,base_ray,base_ray+side*cos(a)*.94+Vector3.UP*sin(a)*.94,.069,PAPER)
     d.detail(glass.x,4.5,glass.z,2.61,.13,.34,PAPER,"box",yaw)
     for j in 6:
      var arc_a=j*PI/6
      var arc_b=(j+1)*PI/6
      var center=glass+out*.08+Vector3.UP*.13
      beam(d,center+side*cos(arc_a)+Vector3.UP*sin(arc_a),center+side*cos(arc_b)+Vector3.UP*sin(arc_b),.1,INK)
      beam(d,center+side*cos(arc_a)-Vector3.UP*sin(arc_a),center+side*cos(arc_b)-Vector3.UP*sin(arc_b),.1,INK)
     beam(d,glass+out*.11-Vector3.UP*.86,glass+out*.11+Vector3.UP*.12,.075,PAPER)
     beam(d,glass+out*.11-Vector3.UP*.32-side*.85,glass+out*.11-Vector3.UP*.32+side*.85,.058,PAPER)
    else:
     for j in range(-3,4):
      var p=gable+side*j*.78
      var rise=1.82-abs(j)*.396
      d.detail(p.x,4.36+rise*.5,p.z,.15,rise,.18,color,"box",yaw)
    # Side windows get either fabric blinds or projecting cedar pergolas.
    for s in [-1,1]:
     var p=front+side*2.28*s
     if theme%2:
      for j in 7:
       var at=p+side*(j-3)*.246+out*.32
       d.detail(at.x,3.23,at.z,.25,.13,.83,color if j%2 else PAPER,"box",yaw)
       d.detail(at.x+out.x*.38,3.12,at.z+out.z*.38,.24,.32,.13,color if j%2 else PAPER,"sphere",yaw)
     else:
      for k in [-1,0,1]:
       var at=p+side*k*.57+out*.47
       d.detail(at.x,3.23,at.z,.12,.16,1.16,"814533","box",yaw)
      for k in 4:
       var at=p+out*(.18+k*.21)
       d.detail(at.x,3.35,at.z,1.62,.09,.14,color,"box",yaw)
     if lite:continue
     for j in 5:
      var at=p+side*(j-2)*.27+out*.45
      d.detail(at.x,.84,at.z,.32,.34,.32,PAINT[posmod(i+j+theme,6)],"sphere")
    var base=front+out*2.19
    d.detail(base.x,2.54,base.z,3.45,.22,.15,color,"box",yaw)
    for j in 7:
     var at=base+side*(j-3)*.42
     d.detail(at.x,2.24+.13*absf(sin(j)),at.z,.14,.16,.14,"+fff0a6","sphere")
     d.detail(at.x,2.38,at.z,.035,.27,.035,INK)

static func print_wall(d,p,yaw,w,h):
 var panel=MeshInstance3D.new()
 panel.mesh=QuadMesh.new()
 panel.mesh.size=Vector2(w,h)
 panel.material_override=ShaderMaterial.new()
 panel.material_override.shader=preload("res://tide_print.gdshader")
 panel.material_override.set_shader_parameter("aspect",w/h)
 panel.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 panel.visibility_range_end=55
 d.add_child(panel)
 panel.position=p
 panel.rotation.y=yaw
