extends Control
## Rocket Derby 3, the cabinet everybody in Westbrook lies about their score on. Steer, dodge rocks, grab stars.
const HEAD=preload("res://assets/fonts/OpenSans-ExtraBoldItalic.ttf")
const RIVALS=[["DOT",6800],["JOR",4200],["KEV",150]]
const FIELD=Vector2(360,480) # the machine's own screen, scaled to fit
var game
var after=Callable()
var state="attract" # attract, play, over
var x=180.0
var goal=null
var speed=170.0
var score=0.0
var lives=3
var hurt=0.0
var clock=0.0
var things=[] # {p, r, star, spin}
var next=0.0
var stars=[]
var sparks=[]

func setup(g):
 game=g
 set_anchors_and_offsets_preset(PRESET_FULL_RECT)
 mouse_filter=MOUSE_FILTER_IGNORE
 for i in 46:stars.append(Vector3(randf()*FIELD.x,randf()*FIELD.y,randf_range(.3,1)))
 hide()
 set_process(false)

func best():return int(game.city.data.get("derby",0))

func open(then=Callable()):
 after=then
 game.menu("derby")
 game.panel.hide()
 game.dim.hide()
 state="attract"
 show()
 set_process(true)

func start():
 state="play"
 x=FIELD.x/2
 goal=null
 speed=170.0
 score=0.0
 lives=3
 hurt=1.0
 things=[]
 next=.6
 game.sfx.play("success",1.4)

func close():
 hide()
 set_process(false)
 game.save()
 if after.is_valid():after.call()
 else:game.menu("")

func _process(dt):
 clock+=dt
 queue_redraw()
 for i in stars.size():
  stars[i].y=fmod(stars[i].y+speed*stars[i].z*dt,FIELD.y)
 for s in sparks.duplicate():
  s.t-=dt
  s.p+=s.v*dt
  if s.t<=0:sparks.erase(s)
 if state!="play":return
 speed=minf(470,speed+dt*7.5)
 score+=speed*dt*.12
 hurt=maxf(0,hurt-dt)
 var push=Input.get_axis("left","right")
 if absf(push)>.12:
  goal=null
  x+=push*dt*330
 elif goal!=null:x=move_toward(x,goal,dt*560)
 x=clampf(x,22,FIELD.x-22)
 next-=dt
 if next<=0:
  next=randf_range(.34,.62)*170/speed+.12
  var star=randf()<.3
  things.append({"p":Vector2(randf_range(24,FIELD.x-24),-40),"r":13.0 if star else randf_range(15,31),"star":star,"spin":randf()*TAU,"v":randf_range(.85,1.25),"d":randf_range(-26,26)})
 for t in things.duplicate():
  t.p+=Vector2(0 if t.star else t.d,speed*t.v)*dt
  t.spin+=dt*2
  if t.p.y>FIELD.y+50:things.erase(t)
  elif t.p.distance_to(Vector2(x,FIELD.y-74))<t.r+(20 if t.star else 11):
   if t.star:
    score+=100
    burst(t.p,Color("ffd23c"),8)
    game.sfx.play("click",1.6)
    things.erase(t)
   elif hurt<=0:
    lives-=1
    hurt=1.5
    burst(t.p,Color("ff6a4a"),18)
    game.sfx.play("hit",.8)
    game.controls.vibrate()
    things.erase(t)
    if lives<=0:finish()

func burst(p,c,n):for i in n:sparks.append({"p":p,"v":Vector2.from_angle(randf()*TAU)*randf_range(40,190),"t":randf_range(.2,.6),"c":c})

func finish():
 state="over"
 clock=0
 var d=game.city.data
 var mine=int(score)
 if mine>best():
  if best()<RIVALS[0][1] and mine>=RIVALS[0][1]:
   d.money+=100
   game.notify("Top score! Dot pays out $100 and pretends to be happy for you.")
  d["derby"]=mine

func frame():
 var h=minf(size.y-56,size.x*.8)
 var s=h/FIELD.y
 return Transform2D(0,Vector2.ONE*s,0,Vector2(size.x/2-FIELD.x*s/2,size.y/2-h/2))

func say(p,t,s,c,mid=true):
 var w=HEAD.get_string_size(t,HORIZONTAL_ALIGNMENT_LEFT,-1,s).x
 draw_string_outline(HEAD,p-Vector2(w/2 if mid else 0.0,0),t,HORIZONTAL_ALIGNMENT_LEFT,-1,s,7,Color("0b0a22"))
 draw_string(HEAD,p-Vector2(w/2 if mid else 0.0,0),t,HORIZONTAL_ALIGNMENT_LEFT,-1,s,c)

func rocket(p,s):
 var f=randf_range(.7,1.2)
 draw_colored_polygon([p+Vector2(-7,18)*s,p+Vector2(7,18)*s,p+Vector2(0,18+22*f)*s],Color("ff8a2c"))
 draw_colored_polygon([p+Vector2(-4,18)*s,p+Vector2(4,18)*s,p+Vector2(0,18+12*f)*s],Color("fff0a0"))
 for e in [-1,1]:draw_colored_polygon([p+Vector2(e*8,2)*s,p+Vector2(e*18,20)*s,p+Vector2(e*8,18)*s],Color("e8434a"))
 draw_colored_polygon([p+Vector2(0,-28)*s,p+Vector2(10,-8)*s,p+Vector2(9,18)*s,p+Vector2(-9,18)*s,p+Vector2(-10,-8)*s],Color("fff4df"))
 draw_colored_polygon([p+Vector2(0,-28)*s,p+Vector2(8,-13)*s,p+Vector2(-8,-13)*s],Color("e8434a"))
 draw_circle(p+Vector2(0,-1)*s,5*s,Color("2a62d8"))

func _draw():
 draw_rect(Rect2(Vector2.ZERO,size),Color(.03,.02,.1,.93))
 var at=frame()
 var glow=Color.from_hsv(fmod(clock*.08,1),.6,1)
 for k in 3:draw_rect(Rect2(at.origin-Vector2.ONE*(10+k*8),FIELD*at.get_scale()+Vector2.ONE*(20+k*16)),Color(glow,.5-.15*k),false,4)
 draw_set_transform_matrix(at)
 draw_rect(Rect2(Vector2.ZERO,FIELD),Color("0d0b2b"))
 for s in stars:draw_rect(Rect2(s.x,s.y,2,2+7*s.z*speed/470),Color(1,1,1,.25+.5*s.z))
 for t in things:
  if t.star:
   var pts=[]
   for k in 10:pts.append(t.p+Vector2.from_angle(t.spin+k*PI/5)*(t.r if k%2==0 else t.r*.45))
   draw_colored_polygon(pts,Color("ffd23c"))
  else:
   var pts=[]
   for k in 9:pts.append(t.p+Vector2.from_angle(t.spin*.5+k*TAU/9)*t.r*(1+.16*sin(k*2.7+t.r)))
   draw_colored_polygon(pts,Color("6a5fa8"))
   draw_circle(t.p+Vector2(-t.r,-t.r)*.25,t.r*.28,Color("8f84cf"))
   draw_circle(t.p+Vector2(t.r,t.r)*.3,t.r*.16,Color("4a417f"))
 for s in sparks:draw_rect(Rect2(s.p,Vector2(5,5)),Color(s.c,minf(1,s.t*4)))
 if state=="play" and (hurt<=0 or fmod(clock,.16)<.09):rocket(Vector2(x,FIELD.y-74),1.0)
 for y in range(0,int(FIELD.y),4):draw_rect(Rect2(0,y,FIELD.x,1),Color(0,0,0,.16))
 if state!="attract":
  say(Vector2(12,26),"%05d"%int(score),20,Color("fff4d8"),false)
  for k in lives:rocket(Vector2(FIELD.x-20-k*26,20),.42)
 var pulse=fmod(clock,1.0)<.65
 if state=="attract":
  say(Vector2(180,120),"ROCKET",58,Color("ffd23c"))
  say(Vector2(180,172),"DERBY 3",50,Color("ff6aa8"))
  rocket(Vector2(180,250+sin(clock*3)*7),1.7)
  if pulse:say(Vector2(180,346),"PRESS START",22,Color("ffffff"))
  table(376)
 elif state=="over":
  say(Vector2(180,150),"GAME OVER",44,Color("ff5a5a"))
  say(Vector2(180,196),"%d"%int(score),40,Color("ffd23c"))
  table(250)
  if pulse and clock>.8:say(Vector2(180,410),"AGAIN?",24,Color("ffffff"))
 draw_set_transform_matrix(Transform2D.IDENTITY)
 var r=leave_spot()
 draw_rect(r,Color("fbf4e2"))
 draw_rect(r,Color("0d0f1a"),false,3)
 draw_string(game.moments.BODY,r.position+Vector2(0,32),"Leave",HORIZONTAL_ALIGNMENT_CENTER,r.size.x,18,Color("0d0f1a"))

func table(y):
 var rows=RIVALS.duplicate()
 rows.append(["YOU",best()])
 rows.sort_custom(func(a,b):return a[1]>b[1])
 for k in rows.size():say(Vector2(180,y+k*25),"%d.  %s   %05d"%[k+1,rows[k][0],rows[k][1]],18,Color("ffd23c") if rows[k][0]=="YOU" else Color("a9a0e8"))

func leave_spot():return Rect2(size.x-150,22,126,48)

func press():
 if state=="attract" or (state=="over" and clock>.8):start()

func steer(p):
 if state=="play":goal=(at_inverse()*p).x
func at_inverse():return frame().affine_inverse()

func input(e):
 if e.is_action_pressed("pause") or (e is InputEventJoypadButton and e.pressed and e.button_index==JOY_BUTTON_B):
  close()
  return
 if e is InputEventScreenTouch or (e is InputEventMouseButton and e.button_index==MOUSE_BUTTON_LEFT and e.device!=InputEvent.DEVICE_ID_EMULATION):
  if not e.pressed:return
  if leave_spot().grow(10).has_point(e.position):close()
  elif state!="play":press()
  else:steer(e.position)
 elif e is InputEventScreenDrag:steer(e.position)
 elif e is InputEventMouseMotion and e.device!=InputEvent.DEVICE_ID_EMULATION and e.relative.length()>0:steer(e.position)
 elif e.is_pressed() and not e.is_echo() and (e is InputEventKey or e is InputEventJoypadButton):press()
