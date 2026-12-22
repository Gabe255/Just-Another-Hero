extends "res://place_kit.gd"
## Each room owns its detail batches. Wall art follows the same cutaway
## nodes as the walls. No extra light sources or persistent rooms.
const Detail=preload("res://place_kit.gd")
const WOOD="753822"
const MINT="47c7b6"
const RED="e54146"
const BLUE="203655"
const SWATCH=[GOLD,"ff8255","208f91","d8365e","635593",PAPER]
var half
var accent

func dress(r):
 mount(r)
 half=r.PLACES[r.place][3]
 accent=r.mood[6]
 # Wall-mounted meshes have local coordinates. Their contact shadows
 # would otherwise land in the middle of the floor.
 r.shade=r.shade.filter(func(p):return absf(p.origin.z)>.2 or absf(p.origin.x)>.2)
 var back=Detail.new().mount(r.north)
 match r.place:
  "market","corner":grocer(r,back)
  "coffee":coffee(r,back)
  "apartment":home(r,back)
  "arcade":arcade(r,back)
  "pharmacy":pharmacy(r,back)
  "police":precinct(r,back)
  "books":books(r,back)
 back.finish()
 finish()

func beams(warm=false):
 var trim=WOOD if warm else "778897"
 var n=6 if warm else 10
 for i in n:
  var x=(i-(n-1)*.5)*half.x*1.84/n
  b(x,3.45,0,.16 if warm else .038,.16 if warm else .05,2*half.y,trim)
 for s in [-1,1]:
  b(0,3.37,half.y*s*.7,half.x*2,.16 if warm else .06,.17,trim)
  if not warm:
   b(s*(half.x-1.24),3.41,0,.54,.18,2*half.y,"c1cbd2")
   for j in 6:
    b(s*(half.x-1.24),3.303,-.8*half.y+j*half.y*.31,.61,.04,.12,BLUE)

func counter(x,z,width,tone):
 # Suspended pelmet. The open space below stays clear of head height.
 b(x,2.93,z,width,.23,.86,BLACK)
 b(x,2.97,z,width+.02,.22,.89,tone)
 b(x,2.79,z,width-.1,.04,.76,"+ffe3a6")
 for s in [-1,1]:
  b(x+s*(width*.5-.22),3.25,z,.052,.48,.052,BLACK,"cyl")

func mug(x,y,z,tone):
 b(x,y+.095,z,.154,.19,.154,tone,"cyl")
 b(x,y+.19,z,.138,.01,.138,"411e19","cyl")
 b(x+.09,y+.105,z,.086,.1,.05,tone,"cyl")

func vine(k,x,y,z,drop=5):
 k.b(x,y,z,.37,.27,.37,"bb5336","cyl")
 k.b(x,y+.12,z,.41,.08,.41,WOOD,"cyl")
 for i in drop:
  k.b(x+.12*sin(i*3.),y+.23-.127*i,z+.21,.29-i*.014,.24,.14,["268450","74ab39","44652c"][i%3],"sphere")

func grocer(r,k):
 beams()
 var big=r.place=="market"
 var till=-5.4 if big else -3.7
 var z=3.4 if big else 1.9
 var span=11 if big else 8
 counter(till,z,3.2,accent)
 # Canvas valance over the coolers with a contrasting scalloped edge.
 for j in span*2:
  var x=-.5*span+j*.5+.02
  var c=accent if j%2 else PAPER
  k.b(x,2.49,.56,.506,.29,1.12,c)
  k.b(x,2.34,1.06,.5,.36,.14,c,"sphere")
 k.b(-.23,2.68,.4,span+.12,.055,.82,BLACK)
 # A hanging bag rail, twine and ticket rolls behind the register.
 for s in [-1,1]:b(till+s*1.3,1.28,z-.36,.066,.46,.065,BLUE)
 for i in 4:
  b(till+1.17,1.08+i*.053,z-.22,.21,.049,.22,PAPER,"cyl")
 if big:
  counter(5.2,2.2,5.1,"32744a")
  for i in 7:
   var x=3.2+i*.68
   b(x,2.47,2.22,.035,.65,.035,BLACK)
   b(x,2.16,2.22,.31,.42,.31,[RED,GOLD,"93bc27"][i%3],"sphere")
   b(x+.095,2.37,2.22,.18,.09,.1,"379555","sphere")
  # The herb shelf is behind Rosa and high enough to see over the till.
  b(-5.4,2.35,1.85,2.57,.078,.39,WOOD)
  for side in [-1,1]:b(-5.4+side*1.22,2.89,1.85,.05,1.08,.06,BLACK)
  for i in 5:vine(self,-6.34+i*.46,2.51,1.85,3)
 else:
  for j in 9:
   k.b(-2.62+j*.61,3.04,.21,.45,.41,.12,SWATCH[j%6])
   k.b(-2.62+j*.61,3.04,.28,.28,.23,.05,PAPER)
  # A hanging spice rack behind the till.
  b(-3.7,2.31,.43,2.41,.06,.37,WOOD)
  for side in [-1,1]:b(-3.7+side*1.17,2.9,.43,.05,1.2,.06,BLUE)
  for i in 8:
   b(-4.68+i*.28,2.51,.43,.21,.34,.21,SWATCH[i%6],"cyl")
   b(-4.68+i*.28,2.69,.43,.22,.04,.22,BLUE,"cyl")
  mug(-2.56,1.05,1.71,"217470")
 for wall in [r.east,r.west]:
  var rail=Detail.new().mount(wall)
  rail.b(0,2.73,.11,half.y*1.83,.15,.16,accent)
  for i in 5:
   var x=-.64*half.y+i*half.y*.32
   rail.b(x,2.64,.18,.36,.36,.12,SWATCH[(i+2)%6],"sphere")
   rail.b(x+.12,2.84,.18,.22,.11,.1,"5d9d37","sphere")
  rail.finish()

func coffee(r,k):
 beams(true)
 # Copper roaster flues and ribbed tile under the mug racks.
 for s in [-1,1]:
  for i in 13:k.b(s*(1.36+i*.25),.78,.055,.227,1.5,.06,"12564e" if i%2 else "226e60")
  k.b(s*4.75,1.98,.24,.47,2.97,.47,"b4552f","cyl")
  for y in [.6,2.52,3.06]:k.b(s*4.75,y,.24,.53,.1,.53,GOLD,"cyl")
  k.box_hit(s*4.75,1.55,.24,.47,3.1,.47)
  k.b(s*2.86,2.67,.17,2.84,.09,.38,WOOD)
  vine(k,s*3.76,2.84,.28)
  b(s*2.37,2.87,-3.2,.36,.34,.36,"bd5825","cyl")
  b(s*2.37,3.24,-3.2,.07,.47,.07,BLACK,"cyl")
  b(s*2.37,2.69,-3.2,.29,.07,.29,"+ffcd72","sphere")
 for i in 7:
  var h=.42+.42*sin(i*.59)
  k.b(5.15+i*.29,2.04,.1,.13,h+.16,.1,"+ee6d49")
 for i in 3:
  b(-.56+i*.21,1.27,-3.41,.15,.22,.16,SWATCH[i])
  b(-.56+i*.21,1.38,-3.41,.14,.046,.15,BLACK)
 if not lite:
  for x in [-4.3,4.5]:
   r.put("PlantSmall",x,.2,0,"dd7040",2.48,r.west if x<0 else r.east,false)
   r.box(Vector3(x,2.43,.16),Vector3(1.1,.1,.31),WOOD,false,r.west if x<0 else r.east)

func home(r,k):
 # Acoustic panels in Jordan's studio, a line of instant photos in the
 # living room, kitchen herbs and the remains of a late-night study session.
 for i in 8:
  var x=.63+i*.56
  k.b(x,2.94,.076,.47,.59,.09,BLUE if i%2 else BLACK)
  k.b(x,2.94,.14,.08,.28+.2*sin(i),.04,"+ff933b")
 for i in 4:
  k.b(-3.32+i*.43,1.79,.08,.39,.48,.06,PAPER)
  k.b(-3.32+i*.43,1.94,.12,.1,.05,.02,SWATCH[i])
 var wall=Detail.new().mount(r.tall[1][0])
 wall.b(0,2.89,.24,4.76,.1,.33,WOOD)
 for s in [-1,1]:
  vine(wall,s*2.05,3.06,.28,6)
  for j in 6:wall.b(s*(.98+j*.106),3.11,.26,.096,.32+.07*cos(j),.19,SWATCH[j])
 wall.finish()
 var photos=Detail.new().mount(r.tall[2][0])
 for j in 11:
  var x=-2+j*.4
  var y=2.72-.49*sin(j*PI/10)
  photos.b(x,y,.17,.414,.034,.04,BLACK)
  photos.b(x,y-.039,.21,.08,.09,.082,"+ffbd60","sphere")
  if j%2:
   photos.b(x,y-.25,.18,.32,.39,.04,PAPER)
   photos.b(x,y-.226,.21,.267,.246,.03,SWATCH[j%6])
   photos.b(x,y-.225,.23,.105,.105,.02,BLUE,"sphere")
 photos.finish()
 for j in 7:b(-5.4+j*.4,3.4,2.39,.24,.13,4.4,"c28456")
 b(1.5,3.44,2.6,2.25,.06,2.25,WOOD,"cyl")
 b(1.5,3.39,2.6,2.09,.05,2.09,PAPER,"cyl")
 mug(-5.43,.985,3.25,RED)
 for j in 3:b(-5.18,1.01+j*.048,2.01,.33,.045,.47,[BLUE,GOLD,PAPER][j],"box",.14*j)
 r.put("PlantSmall",-5.64,1.65,0,"e37138",.991,r,false,.76)
 # A spare gamepad sits on the coffee table.
 b(1.05,.475,2.78,.34,.08,.16,BLACK,"sphere")
 for s in [-1,1]:b(1.05+s*.09,.517,2.78,.047,.031,.047,MINT,"cyl")

func arcade(r,k):
 # The arcade ceiling echoes the racing game's track. Prize plush are
 # mounted on a rack behind Dot, not in the walking lane.
 for j in 5:
  for i in 24:
   var a=TAU*i/24
   var radius=1.04+j*.92
   b(cos(a)*radius,3.39,sin(a)*radius,.095,.066,radius*.27,["+ff469c","+4ddfff","+7f54e8"][j%3],"box",-a)
  if lite:break
 counter(-5.2,3.3,3.55,"8d3ab3")
 for y in [2.18,2.68]:
  b(-5.2,y,1.91,3.38,.06,.4,BLUE)
  for i in range(0,7,2 if lite else 1):r.put("Plush",-6.56+i*.45,1.91,0,SWATCH[i%6],y+.03,r,false,.92)
 for s in [-1,1]:
  b(-5.2+s*1.62,2.76,1.91,.066,1.48,.07,"+fa6dc9")
  for j in 3:
   var x=s*(4.54+j*.99)
   k.line(Vector3(x-.39,1.11,.12),Vector3(x,1.56,.12),.104,"+ff469c")
   k.line(Vector3(x,1.56,.12),Vector3(x+.39,1.11,.12),.104,"+39c6f0")
 box_hit(-5.2,2.42,1.91,3.38,.56,.4)

func pharmacy(r,k):
 beams()
 counter(0,-2.43,4.44,"0b8385")
 for s in [-1,1]:
  k.b(s*4.41,1.6,.12,1.45,3,.2,"197576")
  for j in 14:
   var x=s*(4.08+(j%2)*.69)
   var y=.37+floori(j/2.)*.404
   k.b(x,y,.27,.65,.36,.13,"cbf1e8")
   k.b(x,y,.355,.24,.08,.04,BLUE)
  k.box_hit(s*4.41,1.56,.18,1.45,3.12,.36)
  k.b(s*2.69,2.5,.12,1.24,1.24,.12,MINT,"sphere")
  for d in [.27,.89]:k.b(s*2.69,2.5,.22,d,1.16-d,.06,"+fffef2")
 for i in 8:
  var x=-1.3+i*.37
  k.b(x,2.64,.14,.32,.37,.29,SWATCH[i%4])
  k.b(x,2.65,.29,.25,.26,.03,PAPER)
 k.b(0,2.44,.21,3.2,.08,.42,BLUE)
 for j in 4:
  b(-.79,1.184+j*.052,-2.54,.39,.045,.29,PAPER if j%2 else MINT)
 vine(k,1.45,2.62,.27,4)

func precinct(r,k):
 beams()
 # Service slots, incoming files and the daily shift clock.
 for s in [-1,1]:
  for j in 6:
   var x=s*(.32+(j%3)*.64)
   var y=.89+floori(j/3.)*.44
   k.b(x,y,.28,.61,.41,.43,BLUE)
   k.b(x,y,.51,.53,.34,.055,BLACK)
   for i in (j%3)+1:k.b(x,y-.12+i*.055,.57,.45,.05,.14,PAPER if i%2 else GOLD)
 k.box_hit(0,.91,.31,3.84,1.12,.56)
 k.b(0,.34,.29,3.85,.68,.52,"8d6346")
 var clock=Detail.new().mount(r.west)
 for t in [[.84,.1,BLACK],[.74,.18,PAPER]]:clock.line(Vector3(1.68,2.42,.02),Vector3(1.68,2.42,t[1]),t[0],t[2])
 for v in [Vector2(-.21,.17),Vector2(.06,.3)]:clock.line(Vector3(1.68,2.42,.2),Vector3(1.68+v.x,2.42+v.y,.2),.047,BLACK)
 clock.finish()
 for i in 4:b(.85,1.362+i*.048,-.49,.34,.048,.23,[BLUE,PAPER,GOLD,PAPER][i],"box",.15*i)
 mug(-.48,1.27,-.54,BLUE)
 for s in [-1,1]:
  b(s*2.03,2.92,-.5,.9,.09,.9,BLUE,"cyl")
  b(s*2.03,3.2,-.5,.06,.52,.06,BLACK,"cyl")
  b(s*2.03,2.86,-.5,.79,.033,.79,"+fff7bd","cyl")

func books(r,k):
 beams(true)
 counter(-4.7,3.14,3.18,WOOD)
 for j in 7:
  var x=-5.4+j*1.8
  k.b(x,2.8,.45,1.62,.09,.33,WOOD)
  if j%2:vine(k,x,2.98,.48,6)
  else:
   for i in 4:k.b(x,2.89+i*.092,.42,.61,.084,.25,SWATCH[i],"box",.11*i)
 # Constellations over the reading corner. Lamps hang on dark threads.
 for j in 10:
  var x=3.28+.32*j
  var y=2.41+.47*sin(j*2.57)
  b(x,(3.5+y)/2,1.78,.022,3.5-y,.022,WOOD)
  b(x,y,1.78,.17,.25,.17,"+ffd23c","sphere")
 # Returns stacked behind Ines, clear of the central aisle.
 b(-4.72,.6,1.29,2.2,1.2,.47,WOOD)
 box_hit(-4.72,.6,1.29,2.2,1.2,.47)
 for j in 4:
  for i in 3+j:b(-5.48+j*.51,1.24+i*.084,1.29,.43,.081,.33,SWATCH[(i+j)%6],"box",sin(i*13)*.21)
 mug(-5.83,1.05,3.4,MINT)
 for i in 5:b(-3.68,1.095+i*.068,3.51,.37,.066,.26,SWATCH[i],"box",-.14*i)
