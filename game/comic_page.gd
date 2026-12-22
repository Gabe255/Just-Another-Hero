extends Control
## Turns the cutscene screen into a comic page: paper gutters, ink borders, halftone corners, live slanted panels,
## speech balloons whose tails follow the speaker, and a paper wipe between pages.
const HEAD=preload("res://assets/fonts/OpenSans-ExtraBoldItalic.ttf")
const BODY=preload("res://assets/fonts/OpenSans-Semibold.ttf")
const INK=Color("0d0f1a")
const PAPER=Color("fbf4e2")
const GOLD=Color("ffd23c")
var panels=[] # [{poly, port, cam, age}]
var words=""
var loud=false
var tail=null # screen point of the speaker's mouth, or null when they are off-panel
var age=0.0
var keep_below=0.0 # the caption box owns the top-left corner
var keep_above=0.0 # answer buttons own the bottom right; 0 = none
var side=0.0 # which side of the speaker this balloon sits on. Picked once: re-deciding every frame made it flicker.
var rest=null # where the balloon is; it glides there, it never jumps
var mouth=Vector2.ZERO
var glide=1.0
var hold=0.0 # 0..1 while somebody holds to skip
var wipe=0.0 # 0..1 covers the page, 1..2 uncovers it, 0 = nothing

func _ready():
 mouse_filter=MOUSE_FILTER_IGNORE
 set_anchors_preset(PRESET_FULL_RECT)

func speak(text,shout=false):
 words=text.to_upper()
 loud=shout
 age=0
 side=0.0
 rest=null

# specs: list of polygons in 0..1 page space. Each gets its own live camera into the same world.
func open_panels(polys):
 close_panels()
 var page=size
 for shape in polys:
  var poly=PackedVector2Array()
  for p in shape:poly.append(p*page)
  var r=Rect2(poly[0],Vector2.ZERO)
  for p in poly:r=r.expand(p)
  var port=SubViewport.new()
  port.size=Vector2i(r.size)
  port.msaa_3d=get_viewport().msaa_3d
  port.render_target_update_mode=SubViewport.UPDATE_ALWAYS
  add_child(port)
  var c=Camera3D.new()
  port.add_child(c)
  c.current=true
  panels.append({"poly":poly,"rect":r,"port":port,"cam":c,"age":-1.0})
 get_viewport().disable_3d=true # the panels are the picture; do not render the page behind them

func close_panels():
 for p in panels:p.port.queue_free()
 panels.clear()
 if is_inside_tree():get_viewport().disable_3d=false

func _process(dt):
 if not is_visible_in_tree():return
 age+=dt
 glide=1-exp(-dt*9)
 for p in panels:p.age+=dt
 queue_redraw()

func ink_line(points,width):
 var loop=points.duplicate()
 loop.append(points[0])
 loop.append(points[1])
 draw_polyline(loop,INK,width,true)

func dots(corner,dir):
 for i in 9:
  for j in 9-i:
   var r=5.6*(1.0-(i+j)/9.0)
   if r>.6:draw_circle(corner+Vector2(i*13+(j%2)*6.5,j*11)*dir,r,Color(INK,.34))

func _draw():
 var s=size
 if panels.is_empty():
  var m=16.0
  for r in [Rect2(0,0,s.x,m),Rect2(0,s.y-m,s.x,m),Rect2(0,0,m,s.y),Rect2(s.x-m,0,m,s.y)]:draw_rect(r,PAPER)
  draw_rect(Rect2(m,m,s.x-m*2,s.y-m*2),INK,false,6)
  dots(Vector2(m+4,s.y-m-4),Vector2(1,-1))
  dots(Vector2(s.x-m-4,m+4),Vector2(-1,1))
 else:
  draw_rect(Rect2(Vector2.ZERO,s),PAPER)
  for p in panels:
   if p.age<0:continue
   # Slam in: oversized for a beat, then locks to the page.
   var k=1.0+.16*pow(1.0-clampf(p.age/.16,0,1),2)
   var mid=p.rect.get_center()
   var shape=PackedVector2Array()
   var uv=PackedVector2Array()
   for v in p.poly:
    shape.append(mid+(v-mid)*k)
    uv.append((v-p.rect.position)/p.rect.size)
   var drop=PackedVector2Array()
   for v in shape:drop.append(v+Vector2(7,8))
   draw_colored_polygon(drop,Color(INK,.35))
   draw_polygon(shape,PackedColorArray([Color.WHITE]),uv,p.port.get_texture())
   ink_line(shape,7)
 if words!="":balloon()
 if hold>.1:draw_arc(Vector2(s.x-52,s.y-86),17,-PI/2,-PI/2+TAU*minf(hold,1),32,GOLD,7,true)
 if wipe>0:
  var slant=s.y*.34
  var x0=-slant-40.0
  var x1=s.x+slant+40.0
  if wipe<=1:x1=lerpf(-slant-40,s.x+slant+40,wipe)
  else:x0=lerpf(-slant-40,s.x+slant+40,wipe-1)
  var q=PackedVector2Array([Vector2(x0+slant,0),Vector2(x1+slant,0),Vector2(x1-slant,s.y),Vector2(x0-slant,s.y)])
  if x1-x0>4:
   draw_colored_polygon(q,GOLD)
   var e=x1 if wipe<=1 else x0
   draw_line(Vector2(e+slant,0),Vector2(e-slant,s.y),INK,16,true)

func balloon():
 var s=size
 var width=340.0
 var fs=21
 var text=BODY.get_multiline_string_size(words,HORIZONTAL_ALIGNMENT_CENTER,width,fs)
 var half=Vector2(minf(text.x,width)*.5+42,text.y*.5+26)
 var at=Vector2(s.x*.5,s.y-half.y-44)
 if tail!=null:
  mouth=tail if side==0 else mouth.lerp(tail,glide)
  if side==0:side=1.0 if tail.x<s.x*.5 else -1.0
  at=mouth+Vector2(side*(half.x+70),-half.y-46)
 elif rest!=null and side!=0:at=rest # out of the picture for a moment: stay put
 elif keep_above>0:at=Vector2.ZERO # nobody to point at: top corner, clear of faces and answers
 at.x=clampf(at.x,half.x+34,s.x-half.x-34)
 at.y=clampf(at.y,half.y+34,s.y-half.y-40)
 if at.x-half.x<480:at.y=maxf(at.y,keep_below+half.y+12)
 if keep_above>0:at.y=minf(at.y,keep_above-half.y-16)
 rest=at if rest==null else rest.lerp(at,glide)
 at=rest
 var pop=1.0-.35*pow(1.0-clampf(age/.13,0,1),2)
 half*=pop
 var shape=PackedVector2Array()
 for i in 48:
  var a=TAU*i/48.0
  var c=Vector2(cos(a),sin(a))
  var r=1.0
  if loud:r=1.18 if i%4==0 else (.98 if i%2==0 else 1.06)
  shape.append(at+Vector2(signf(c.x)*pow(absf(c.x),.72),signf(c.y)*pow(absf(c.y),.72))*half*r)
 var beak=null
 if side!=0:
  var d=mouth-at
  var tip=at+d*(1.0-minf(56.0/maxf(d.length(),1),.5))
  var n=d.normalized().orthogonal()*15
  beak=PackedVector2Array([at+n,tip,at-n])
 # Ink first, paper on top, so the tail joins the balloon without a seam.
 ink_line(shape,9)
 if beak:
  draw_polyline(PackedVector2Array([beak[0],beak[1],beak[2]]),INK,9,true)
  draw_colored_polygon(beak,Color.WHITE)
 draw_colored_polygon(shape,Color.WHITE)
 if pop>.98:
  var top=at-Vector2(width*.5,text.y*.5-BODY.get_ascent(fs))
  draw_multiline_string(BODY,top,words,HORIZONTAL_ALIGNMENT_CENTER,width,fs,-1,INK)
