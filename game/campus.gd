extends "res://place_kit.gd"
const Detail=preload("res://place_kit.gd")
const TEAL="117572"
const BRICK="c44338"
const BLUE="203450"
const FRONT=Vector3(-104,0,82)
const DOOR=["WESTBROOK UNIVERSITY  •  ENGINEERING",FRONT+Vector3(.65,0,0),-1,Vector2(8,7)]
const LOOK=[2,"e4caa0","967055",6,"f3dfba","b97853",TEAL,"f6edcf","fff3da","899bd1","ffedbc"]

func build(d):
 mount(d,FRONT,PI/2)
 # Local +Z faces the quad. Noah's straight path runs down the middle.
 b(0,2.9,.26,9,5.8,.34,BLUE)
 b(0,3.48,1.36,10.5,.38,2.7,BLACK)
 b(0,3.61,1.39,10.56,.24,2.78,TEAL)
 b(0,3.46,2.79,10.47,.064,.04,"+ffd23c")
 box_hit(0,3.49,1.38,10.5,.43,2.76,1)
 for i in 11:
  b(-4.5+i*.9,4.79,.49,.82,1.83,.12,"5faecb")
  b(-4.5+i*.9,5.62,.56,.82,.15,.05,BLACK)
  b(-4.5+i*.9,3.25,1.66,.09,.08,1.68,PAPER)
 for s in [-1,1]:
  b(s*.78,1.6,.52,1.5,3.2,.18,BLACK)
  b(s*.78,1.73,.62,1.33,2.64,.04,"328ab1")
  b(s*.78,2.38,.65,1.35,.12,.06,"+b0eced")
  b(s*.22,1.28,.74,.08,.89,.1,GOLD)
  b(s*3.06,1.5,.51,2.9,3,.18,TEAL)
  b(s*3.06,1.62,.63,2.5,1.45,.11,BLACK)
  flyers(self,s*3.06,1.62,.73)
  b(s*4.54,2.94,1,1,5.9,1.86,"eac594")
  for y in [.26,3,5.94]:b(s*4.54,y,1,1.16,.27,2.02,PAPER)
  box_hit(s*4.54,3,1,1.13,6,2.04,1)
  b(s*5.84,4.1,.42,1.26,6,.16,BRICK)
  for y in [2,2.42,6.82]:b(s*5.84,y,.52,1.27,.23,.07,GOLD)
  # Courtyard planters, benches and a pair of bike corrals.
  d.tree(-99.6,82-s*5.8,1.33)
  b(s*5.8,.28,4.4,2.6,.56,2.48,BLUE)
  b(s*5.8,.57,4.4,2.71,.12,2.59,PAPER)
  box_hit(s*5.8,.32,4.4,2.71,.64,2.59,1)
  box_hit(s*5.8,2.1,4.4,.46,3.5,.46,1)
  for j in 10:
   var a=j*TAU/10
   b(s*5.8+cos(a)*.86,.77,4.4+sin(a)*.84,.91,.59,.85,["489651","80bd40","288367"][j%3],"sphere")
  d.bench(-97.1,82-s*4.4,PI if s<0 else 0.)
  box_hit(s*4.4,.41,6.9,.72,.82,2.05,1)
  d.kit.place("Bikes",Vector3(-101.6,0,82-s*10.3),PI/2,Vector3.ONE,54)
  box_hit(s*10.3,.57,2.4,3.38,1.14,1.25,1)
  if not lite:
   for i in 6:
    var x=s*(8.7+i*.66)
    for k in [-1,1]:b(x,.42,2.4+k*.51,.05,.84,.05,BLACK,"cyl")
    b(x,.84,2.4,.07,.07,1.1,GOLD)
 # Reliable hit on the door leaf while keeping the walk-up clear.
 box_hit(0,1.57,.28,8.1,3.14,.58,1)
 b(0,.022,1.66,3.8,.032,1.65,TEAL)
 d.shelter(-47,95,PI/2)
 box_hit(-13,2.65,57,4.15,.2,1.55,1)
 court(d)
 finish(88)

func court(d):
 var k=Detail.new().mount(d,Vector3(-110.5,0,55))
 k.b(0,.007,0,11.8,.016,13.6,TEAL)
 k.b(0,.018,-.6,10.6,.008,11.4,"3674ad")
 k.b(0,.027,-3.8,4,.008,4.8,BRICK)
 for s in [-1,1]:
  k.b(s*5.29,.036,-.6,.07,.009,11.4,PAPER)
  k.b(0,.036,-.6+s*5.67,10.62,.009,.07,PAPER)
  k.b(s*2,.036,-3.8,.07,.009,4.8,PAPER)
 for j in 25:
  var a=j*PI/24
  k.b(4.54*cos(a),.037,-4.83+4.54*sin(a),.065,.012,.62,PAPER,"box",-a)
  k.b(1.68*cos(a),.037,-1.4+1.68*sin(a),.065,.012,.23,PAPER,"box",-a)
 k.b(0,1.66,-6.45,.2,3.32,.2,BLUE)
 k.box_hit(0,1.65,-6.45,.25,3.3,.25,1)
 k.b(0,3.4,-6,.16,.14,1,BLACK)
 k.b(0,3.41,-5.55,2,.98,.12,PAPER)
 k.b(0,3.31,-5.47,.86,.46,.05,BRICK)
 k.box_hit(0,3.4,-5.57,2,1,.21,1)
 for j in 14:
  var a=j*TAU/14
  k.b(.28*cos(a),3.04,-5.15+.28*sin(a),.056,.065,.14,BRICK,"box",-a)
  if not lite:k.line(Vector3(.28*cos(a),3,-5.15+.28*sin(a)),Vector3(.17*cos(a+.45),2.66,-5.15+.17*sin(a+.45)),.025,PAPER)
 k.finish(86)

func flyers(k,x,y,z):
 k.b(x,y,z,2.34,1.32,.04,"a76544")
 for i in 10:
  var px=x-.88+(i%5)*.439
  var py=y-.31+floori(i/5.)*.61+.05*sin(i*7)
  k.b(px,py,z+.035,.36,.51,.02,[PAPER,GOLD,"ed5a4d","65d5d2"][i%4])
  k.b(px,py+.21,z+.064,.05,.05,.02,BLACK)
  if not lite:
   for j in 3:k.b(px,py+.08-.09*j,z+.056,.25-j*.04,.034,.01,BLUE)

func classroom(r):
 mount(r)
 r.shade.clear() # Skip wall-local window and door shadows.
 # Tile corridor, two banks of lockers and a wide, camera-aware opening.
 r.partition(-8,3.2,-1.76,3.2)
 r.partition(1.76,3.2,8,3.2)
 r.surface(r,Vector3(0,.009,5.1),Vector3(-PI/2,0,0),Vector2(16,3.8),1,"ebf3e9","95bcb3")
 for side in [-1,1]:
  var w=r.tall[0 if side<0 else 1][0]
  var bank=Detail.new().mount(w)
  bank.b(0,1.2,.34,5.92,2.4,.55,BLUE)
  bank.box_hit(0,1.2,.34,5.92,2.4,.55)
  for i in 12:
   var x=-2.69+i*.49
   bank.b(x,1.24,.635,.46,2.24,.04,[TEAL,"31998e","237878"][i%3])
   bank.b(x-.13,1.21,.69,.059,.24,.04,BLACK)
   for j in 3:bank.b(x,2.11-.073*j,.67,.24,.034,.03,BLUE)
   if not lite and i%4==1:bank.b(x,1.63,.69,.2,.21,.03,GOLD)
  bank.b(0,1.75,-.15,2.74,1.62,.1,BLUE)
  bank.finish()
  r.put("Bench",side*6.62,5.36,PI/2 if side<0 else -PI/2)
  r.put("PlantBig",side*7.33,3.93,0,TEAL)
  for row in 3:
   var z=1.35-2.29*row
   var x=side*3.88
   b(x,.79,z,4.32,.1,.89,"ad6733")
   b(x,.729,z,4.34,.07,.91,BLUE)
   box_hit(x,.42,z,4.34,.84,.91)
   for j in [-1,1]:
    b(x+j*1.84,.36,z,.14,.72,.72,BLUE)
    r.put("CafeChair",x+j,z+.75,PI,TEAL if row%2 else BRICK)
    b(x+j,.87,z,.44,.055,.32,[GOLD,TEAL,PAPER][row],"box",j*.12)
    if not lite:
     b(x+j,.903,z,.41,.018,.29,PAPER,"box",j*.12)
     b(x+j-.28,.86,z,.038,.04,.31,BLUE,"box",-.42)
  for j in 3:
   var wall=r.east if side>0 else r.west
   var u=side*(-5+j*3)
   r.box(Vector3(u,1.9,.04),Vector3(2.7,2.1,.08),BLUE,false,wall)
   var pane=r.surface(wall,Vector3(u,1.88,.09),Vector3.ZERO,Vector2(2.51,1.91),9,PAPER)
   r.glass.append(pane)
   r.box(Vector3(u,1.9,.11),Vector3(.08,2,.04),BLUE,false,wall)
   r.box(Vector3(u,.86,.14),Vector3(2.8,.11,.31),PAPER,false,wall)
   if not lite:
    for slat in 3:r.box(Vector3(u,2.84-slat*.105,.16),Vector3(2.62,.084,.06),TEAL,false,wall)
  r.lamp(Vector3(3*side,3.45,-1.6),1,9,"")
  for j in 5:
   b(side*3.4,3.37,-5+j*2.65,4.9,.14,.52,BLUE)
   b(side*3.4,3.286,-5+j*2.65,4.73,.03,.38,"+fff6d6")
 r.lamp(Vector3(0,3.4,5.2),.9,7,"")
 r.put("CopDesk",-3.7,-5.45)
 r.put("PlantBig",6.72,-6.32,0,BRICK)
 var board=Detail.new().mount(r.north)
 board.b(0,1.86,.09,10.25,2.31,.14,BLUE)
 board.b(0,1.86,.18,9.96,2.16,.08,"145052")
 board.b(0,.81,.29,10,.08,.24,PAPER)
 for j in 28:
  var t=j*.18
  board.line(Vector3(t-.3,1.86+.67*sin(t*2),.23),Vector3(t-.12,1.86+.67*sin((t+.18)*2),.23),.034,GOLD)
 board.b(2.12,1.86,.235,5.2,.025,.01,PAPER)
 board.b(.05,1.86,.235,.025,1.92,.01,PAPER)
 board.finish()
 var notes=Label3D.new()
 r.north.add_child(notes)
 notes.position=Vector3(-2.55,1.9,.25)
 notes.text="WAVE MOTION\n   v = f λ\nT = 1 / f"
 notes.pixel_size=.012
 notes.outline_size=0
 notes.modulate=Color(PAPER)
 for i in (2 if lite else 5):
  var seat=Vector3([-2.88,4.88,2.88,-4.88,4.88][i],0,[-2.48,-.19,2.1,-.19,-2.48][i])
  r.person(451+i,"Student",seat,"sit",seat+Vector3.FORWARD,1).sit_mix=1.
 r.person(26,"Bennett",Vector3(-1.53,0,-5.34),"talk",Vector3(0,0,1),0)
 r.spot("lecture",Vector3(0,0,-4.89),2.14,"Catch up on class")
 finish()

static func listen(game):
 game.dialog("PROFESSOR BENNETT",["If you can hear the bell from your apartment, sound travels. You, apparently, do not.","Grab a seat. We just started."],["Get the notes"],func(_i,_a):game.menu(""))
