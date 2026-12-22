extends "res://place_kit.gd"
## The observation bay sits inside the existing shell, behind a sealed sill.
const Detail=preload("res://place_kit.gd")
const STEEL="8596ac"
const PANEL="334262"
const ICE="+66f2ff"
var rotor
var scanner
var screen

var alarm_time=-1.
var elapsed=0.

func install(stage):
 mount(stage.set_root)
 name="LabDetail"
 var core=stage.origin==0
 var x=0. if core else 1.5
 stage.core_light.position.x=x
 stage.core_light.position.z=-2.3
 stage.core_light.light_energy=3.0
 for child in stage.set_root.get_children():
  if child is Label3D:
   if child.text.begins_with("CONTAINMENT"):
    screen=child
    screen.text="CONTAINMENT   98%"
    screen.pixel_size=.002
    screen.position.y=1.64
   elif child.position.x< -7:
    child.text="COIL B    12.4 A   /   48 V\nΔT = 3.8 K    •    RUN 04\nRepeat after coolant purge"
    child.pixel_size=.00265
    child.position.y=2.28
    child.outline_size=0
 # A plotted decay curve under the measurements.
 for i in 23:
  var k=i*.11
  line(Vector3(-7.756,1.61+.34*exp(-k*1.5),-2.48+k),Vector3(-7.756,1.61+.34*exp(-(k+.11)*1.5),-2.37+k),.024,"c64143")
 # Suspended service bridge and colour-coded supply risers.
 for i in 3:
  var z=-5.9+i*.22
  var tint=[STEEL,"dc433e",GOLD][i]
  line(Vector3(-7.6,3.64,z),Vector3(7.7,3.64,z),.16,tint)
  for s in [-1,1]:
   var end=Vector3(s*(3.15-i*.24),3.64,z)
   line(end,Vector3(end.x,.22,z),.16,tint)
   for y in [.4,1.25,2.8,3.52]:b(end.x,y,z,.22,.09,.22,BLACK,"cyl")
 for i in 7:
  b(-6+i*2,3.64,-5.68,.09,.27,.73,BLACK)
 for s in [-1,1]:
  b(s*2.15,1.66,-6.14,.7,3.32,.38,PANEL)
  b(s*2.15,1.68,-5.93,.48,2.93,.06,BLACK)
  for i in 13:b(s*2.15,.42+i*.21,-5.88,.42,.08,.08,STEEL)
  box_hit(s*2.15,1.8,-5.74,1.22,3.6,1.26)
  for j in 2:
   var start=Vector3(x+s*(.68+j*.13),3.15,-3.6)
   for k in 10:
    var t=(k+1)/10.
    var end=Vector3(lerpf(x+s*(.68+j*.13),s*2.7,t),3.15+.42*t-(.68+j*.36)*sin(t*PI),-3.6-1.93*t)
    line(start,end,.065,BLACK if j==0 else "fa872d")
    start=end
 # A moving scanner on independent rails. The two origins share the drive.
 rotor=Detail.new().mount(self,Vector3(x,3.39,-3.6))
 scanner=Detail.new().mount(self,Vector3(x,0,-3.6))
 for j in 24:
  var a=j*TAU/24
  rotor.b(cos(a),0,sin(a),.18,.16,.235,GOLD if j%3 else BLACK,"box",-a)
  if core:
   scanner.b(.93*cos(a),0,.93*sin(a),.09,.065,.24,ICE,"box",-a)
  b(x+1.57*cos(a),.016,-3.6+1.57*sin(a),.07,.016,.41,"+66dbed" if j%3 else BLACK,"box",-a)
 if not core:
  for s in [-1,1]:scanner.b(s*.82,0,-.76,.48,.11,.16,ICE)
 rotor.finish()
 scanner.finish()
 box_hit(x,1.65,-3.6,2.25,3.3,2)
 if core:
  b(-1.9,1.54,-1.956,1.22,.62,.048,BLACK)
  b(-1.9,1.24,-1.94,.19,.42,.08,STEEL)
  for i in 14:b(-2.36+i*.07,1.46,-1.9,.046,.095,.01,ICE if i<12 else GOLD)
  for j in 5:b(-1.9,.36+.084*j,-1.14,1.12,.032,.03,BLACK)
  b(-1.9,.88,-1.13,1.51,.11,.06,GOLD)
  box_hit(-1.9,.77,-1.57,1.6,1.54,.82)
  box_hit(6.6,1,-2.4,1.1,2,.9)
 else:
  box_hit(-2.2,.52,-2.6,3,1.04,1.2)
  box_hit(-5.8,.4,-5.2,1.4,.8,1)
 bay()
 for side in [-1,1]:
  var dx=side*5.2
  b(dx,.755,1.34,2.6,.08,1.12,STEEL)
  box_hit(dx,.48,1.35,2.6,.96,1.14)
  box_hit(dx,.44,2.29,.55,.88,.56)
  for s in [-1,1]:
   b(dx+s*1.15,.37,1.36,.12,.74,1,BLACK)
   b(dx+s*.4,1.15,.924,.79,.5,.07,BLACK)
  b(dx+.95,.904,1.5,.084,.01,.084,"5b3021","cyl")
  b(dx+.95,.84,1.5,.096,.045,.096,"d98235","cyl")
 box_hit(-7.2,1.1,-4.85,.94,2.2,2.5)
 box_hit(-7.35,1.4,5.6,.95,2.8,1.6)
 box_hit(-3.6,.37,3.8,.4,.74,.4)
 for z in [-2.1,-.85]:
  b(-5.85,.72,z,.55,.12,.55,"ec7934","cyl")
  b(-5.85,.63,z,.47,.08,.47,BLACK,"cyl")
  b(-5.85,.31,z,.07,.62,.07,STEEL,"cyl")
  b(-5.85,.04,z,.54,.08,.54,BLACK,"cyl")
  box_hit(-5.85,.38,z,.55,.76,.55)
 if not lite:
  for i in 3:
   var z=4.6+i*.5
   for s in [-1,1]:
    line(Vector3(7.66,1.94,z+s*.13),Vector3(7.56,1.34,z+s*.21),.13,PAPER)
    line(Vector3(7.68,1.99,z+s*.12),Vector3(7.68,1.75,z),.04,"82a9bd","box")
   b(7.68,1.56,z,.04,.11,.013,"283659")
   b(7.68,1.73,z+.09,.025,.09,.11,"4784ae")
 finish()

func bay():
 # A second room with depth, mullions and a backlit instrument bank.
 b(5.44,1.94,-6.26,4.22,3.88,.15,"+4e7892")
 b(5.44,1,-5.25,4.32,.1,2.3,"677899")
 for s in [-1,1]:
  b(5.44+s*2.14,1.9,-5.22,.12,3.8,2.26,PANEL)
 for i in 3:
  var x=4.15+i*1.32
  b(x,2.04,-5.8,.85,2.04,.56,BLACK)
  b(x,2.05,-5.5,.62,1.4,.06,"+54a5b8")
  b(x,2.31,-5.46,.46,.7,.05,"+49b4ec")
  for j in 5:b(x-.21+j*.105,1.61,-5.44,.06,.07,.04,ICE if j%2 else GOLD)
  b(x,2.94,-4.26,1.09,.055,.62,"+98f2ff")
 for y in [.56,3.58]:b(5.44,y,-4.05,4.4,1.1 if y<1 else 1.04,.22,PANEL)
 for x in [3.32,4.82,6.06,7.57]:b(x,2,-4.05,.095,2.14,.14,BLACK)
 for y in [1.1,3.06]:b(5.44,y,-4,4.39,.09,.29,STEEL)
 for y in [1.18,2.99]:b(5.44,y,-3.94,4.36,.047,.08,ICE)
 b(5.44,.88,-3.925,4.35,.12,.04,GOLD)
 b(4.2,.52,-3.925,1.08,.38,.04,BLACK)
 var warning=Label3D.new()
 add_child(warning)
 warning.position=Vector3(4.2,.52,-3.89)
 warning.text="HIGH VOLTAGE"
 warning.modulate=Color(GOLD)
 warning.pixel_size=.0024
 box_hit(5.44,2,-5.16,4.4,4,2.54)

func alarm():
 if alarm_time<0:alarm_time=0.

func _process(dt):
 elapsed+=dt
 rotor.rotation.y=elapsed*.66
 scanner.position.y=1.72+sin(elapsed*1.8)*.82
 scanner.visible=fmod(elapsed,1.8)<1.67
 if alarm_time>=0. and is_instance_valid(screen):
  alarm_time+=dt
  screen.text="CONTAINMENT   %d%%"%[90,60,11][mini(2,int(alarm_time/.84))]
