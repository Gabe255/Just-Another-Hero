extends TouchScreenButton
## Round comic-style touch button: ink ring, accent rim, caption, pressed and highlighted states.
var radius=36.0
var accent=Color("59e9ff")
var caption=""
var lit=false
var down=false
var symbol=""

func setup(act,text,at,r,color):
 action=act
 caption=text
 position=at
 radius=r
 accent=Color(color)
 shape=CircleShape2D.new()
 shape.radius=r+6
 symbol=act
 pressed.connect(func():
  down=true
  queue_redraw())
 released.connect(func():
  down=false
  queue_redraw())

func set_lit(on):
 if on==lit:return
 lit=on
 queue_redraw()

func stroke(coords,c,w=2.4):
 var points=PackedVector2Array()
 for i in range(0,coords.size(),2):points.append(Vector2(coords[i],coords[i+1]))
 draw_polyline(points,c,w,true)

func _draw():
 var ink=Color("080e21")
 var c=ink if down or lit else Color("ebf7ff")
 var fill=accent if down or lit else Color("091427cc")
 draw_circle(Vector2(1,3),radius+1,Color("05081899"))
 draw_circle(Vector2.ZERO,radius,fill)
 draw_arc(Vector2.ZERO,radius-1,0,TAU,48,ink,3,true)
 draw_arc(Vector2.ZERO,radius-3,0,TAU,48,Color(accent,.64),1.4,true)
 draw_arc(Vector2.ZERO,radius-3,-2.7,-1.4,15,accent,3,true)
 if lit:draw_arc(Vector2.ZERO,radius+3,0,TAU,48,Color(accent,.62),2,true)
 draw_set_transform(Vector2.ZERO,0,Vector2.ONE*radius/28)
 match symbol:
  "pause":
   for x in [-5,5]:draw_line(Vector2(x,-9),Vector2(x,9),c,4,true)
  "phone":
   stroke([-7,-12,7,-12,7,12,-7,12,-7,-12],c)
   draw_line(Vector2(-3,8),Vector2(3,8),c,2)
  "guard":
   stroke([0,-13,11,-8,10,3,7,8,0,13,-7,8,-10,3,-11,-8,0,-13],c)
   stroke([0,-8,0,8,6,2,7,-5,0,-8],accent,2)
  "dash":
   for x in [-7,1]:stroke([x,-9,x+9,0,x,9],c,3)
   stroke([-15,0,-6,0],accent)
  "boost":
   draw_colored_polygon(PackedVector2Array([Vector2(1,-14),Vector2(11,-14),Vector2(3,-3),Vector2(11,-3),Vector2(-6,15),Vector2(-2,3),Vector2(-12,3)]),c)
  "jump","descend":
   var s=1 if symbol=="jump" else -1
   stroke([-10,-2*s,0,-12*s,10,-2*s],c,3)
   stroke([0,-11*s,0,8*s],c,3)
   stroke([-8,12*s,8,12*s],c,2)
  "fly":
   if caption=="LAND":
    stroke([-10,11,10,11],c)
    stroke([-12,-8,-1,-3,10,-7,2,-1,0,6,-3,6,-4,0,-12,-8],c)
    stroke([-8,5,7,5],c,1.6)
   else:
    stroke([-13,9,0,-13,13,9,0,3,-13,9],c)
    stroke([-5,12,0,9,5,12],c,2)
  "strike":
   stroke([-9,11,-13,1,-12,-6,-7,-7,-6,-10,-1,-10,1,-12,5,-11,6,-8,10,-8,11,-2,8,6,4,11,-9,11],c,2)
   stroke([-12,0,-5,-2,0,0,-3,4,-7,4],c,2)
   for i in 3:stroke([-7+i*6,-7,-6+i*6,-3],c,1.7)
  "blast":
   draw_circle(Vector2(4,-3),6,c)
   draw_arc(Vector2(4,-3),10,-2.7,1.1,18,c,2,true)
   for i in 3:stroke([-15+i*5,5+i*4,-6+i*5,-4+i*4],c,2)
  "super":
   var star=PackedVector2Array()
   for i in 10:star.append(Vector2.UP.rotated(i*TAU/10)*(15 if i%2==0 else 6.5))
   draw_colored_polygon(star,c)
  "use":
   stroke([-11,0,-11,-5,-7,-4,-5,0,-5,-12,-1,-12,-1,-4,4,-5,10,-2,10,5,6,12,-5,12,-11,0],c,2)
 draw_set_transform(Vector2.ZERO)
 if caption!="" and not symbol in ["pause","phone"]:
  # Label under the button so new players know what each icon does.
  var font=ThemeDB.fallback_font
  var size=12
  var at=Vector2(-font.get_string_size(caption,HORIZONTAL_ALIGNMENT_LEFT,-1,size).x/2,radius+13)
  draw_string_outline(font,at,caption,HORIZONTAL_ALIGNMENT_LEFT,-1,size,4,Color("05081ae6"))
  draw_string(font,at,caption,HORIZONTAL_ALIGNMENT_LEFT,-1,size,Color(accent,1.0) if down or lit else Color("ebf7ff"))
