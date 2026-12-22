extends Control
## Screen-space artwork, drawn in the 1152 x 648 design viewport.
const HEAD=preload("res://assets/fonts/OpenSans-ExtraBoldItalic.ttf")
const BODY=preload("res://assets/fonts/OpenSans-Semibold.ttf")
const INK=Color("090f22")
const BLUE=Color("142344")
const ICE=Color("4df4ff")
const GOLD=Color("ffda45")
const RED=Color("ff5264")
var view=Vector2(1152,648)
var boss=""
var max_pips=4
var hp=100
var echo=100.0
var area=""
var goal=""
var title=""
var meters=""
var clock=0.0
var marks=[] # [screen point, name, is a crook] while Jordan scans
var caller=Rect2() # where his picture goes while he talks
var mood=0
var pin=Vector2.ZERO
var arrow=Vector2.ZERO
var opacity=0.0
var alert_dir=Vector2.ZERO
var power=0.0
var civil=false
var super_key=""
var tags=[] # [screen point, name]
var sights=[] # [screen point, how noticed, 0 none / 1 clear / 2 watched]
var warning=1.0
var target=Vector2.ZERO
var pips=0
var flash=0.0
var hit_at=Vector2.ZERO
var active=true
var follow_up=""
var expires=0.0
var crime=false # crimes get a red alert pin, the story gets the gold diamond

func _ready():
 mouse_filter=MOUSE_FILTER_IGNORE

func slant(x,y,w,h,c,cut=9.0):
 draw_colored_polygon(PackedVector2Array([Vector2(x+cut,y),Vector2(x+w+cut,y),Vector2(x+w,y+h),Vector2(x,y+h)]),c)

func diamond(p,r,color):
 draw_colored_polygon(PackedVector2Array([p+Vector2.UP*r,p+Vector2.RIGHT*r,p+Vector2.DOWN*r,p+Vector2.LEFT*r]),color)

func type_line(font,x,y,value,size,color,limit=360):
 while size>12 and font.get_string_size(value,HORIZONTAL_ALIGNMENT_LEFT,-1,size).x>limit:size-=1
 draw_string(font,Vector2(x,y),value,HORIZONTAL_ALIGNMENT_LEFT,limit,size,color)

func navigate(h,point,visible_pin):
 meters=""
 opacity=0
 arrow=Vector2.ZERO
 if not visible_pin:return
 var camera=h.camera
 var dist=h.position.distance_to(point)
 meters="%d m"%roundi(dist)
 opacity=smoothstep(2.8,6.0,dist)
 var local=camera.to_local(point)
 var behind=local.z>=-.05
 var center=view*.5
 var delta=Vector2(local.x,-local.y) if behind else camera.unproject_position(point)-center
 if behind:
  delta=Vector2(local.x,absf(local.z)+1)
 # Keep off-screen cues clear of the thumb arcs and objective.
 var extent=center-Vector2(108,116)
 if delta.y>0:extent.x=center.x-330
 if delta.x < -210:extent.y=center.y-178
 var ratio=maxf(absf(delta.x)/extent.x,absf(delta.y)/extent.y)
 if behind or ratio>1:
  arrow=delta.normalized()
  pin=center+delta/maxf(.0001,ratio)
 else:
  pin=center+delta
  if absf(pin.x-center.x)<60 and absf(pin.y-center.y)<138:pin.y=center.y-104

func contact(camera,at):
 if not camera.is_position_behind(at):
  hit_at=camera.unproject_position(at)
  flash=.16

func update_state(game,objective,point,show_pin,dt):
 var h=game.hero
 view=game.screen()
 clock+=dt
 flash=maxf(0,flash-dt)
 hp=h.hp
 civil=h.civilian
 super_key=game.controls.hint("super") if game.touch_buttons.is_empty() or game.controls.pad>=0 else ""
 echo=move_toward(maxf(hp,echo),hp,dt*27)
 area=game.zone_name
 goal=objective
 title="FIRST PATROL"
 if game.incident==null:title="CHAPTER ONE" # civilian prologue runs before the patrol exists
 elif game.incident.info.closed:
  title="PATROL"
  if game.story.tracking():title="STORY"
  if game.city.events.active!="":title="CRIME ALERT" if game.city.events.active in ["robbery","villain","ambush","deal","chase","parade","standoff","hideout","snatch","streetrace","skyheist","turfwar","rampage","bank"] else ("STORY" if game.city.events.active=="story" else "EMERGENCY")
  if game.city.events.thanked():title="A FAN"
 crime=game.crime and game.incident!=null
 if goal=="Patrol complete":goal=""
 active=game.hud_time>0 or hp<100 or goal!=""
 var stalking=game.incident!=null and game.city.events.gang and game.city.events.gang.quiet and h.position.distance_to(game.city.events.gang.center)<32
 navigate(h,point,show_pin and not stalking) # the guards' eyes are the only thing to watch
 follow_up=""
 if h.combat.counter_time>0 or h.combat.pulse_time>0 and (game.combo%3==0 or game.combo<2): # every third hit is the natural opening
  var counter=h.combat.counter_time>0
  var input="strike" if counter else "blast"
  var button=game.controls.hint(input) if game.touch_buttons.is_empty() or game.controls.pad>=0 else input.to_upper()
  follow_up=button+"   /   "+("COUNTER" if counter else "PULSE")
  expires=h.combat.counter_time/.88 if counter else h.combat.pulse_time/.62
 warning=1
 pips=0
 sights.clear()
 tags.clear()
 marks.clear()
 caller=Rect2()
 if game.incident:
  for m in game.link.marks():
   if not h.camera.is_position_behind(m[0]):marks.append([h.camera.unproject_position(m[0]),m[1],m[2]])
  if game.speech.visible and not civil and game.spoken.text.begins_with("JORDAN"):
   caller=Rect2(game.speech.position+Vector2(-92,-30),Vector2(88,88))
   mood=2 if hp<35 else int(fmod(clock,.34)<.17)
 power=lerpf(power,game.super_meter,1-exp(-dt*9))
 if power>99:power=100
 var crew=game.city.events.gang if game.incident else null
 if crew and crew.quiet and game.city.inside.place=="":
  var chosen=crew.pick()
  for t in crew.standing():
   var over=crew.eyes(t)+Vector3.UP*.75
   if over.distance_to(h.position)>42 or h.camera.is_position_behind(over):continue
   var mark=0 if chosen.is_empty() or chosen.t!=t else (1 if chosen.safe else 2)
   sights.append([h.camera.unproject_position(over),clampf(t.eye,0,1),mark])
 if crew and not crew.quiet:
  for t in crew.standing():
   if t.has("tag") and not h.camera.is_position_behind(crew.eyes(t)):tags.append([h.camera.unproject_position(crew.eyes(t)+Vector3.UP*.7),t.tag])
 var battle=game.incident
 boss=""
 if battle==null or battle.info.closed:
  battle=null
  var event=game.city.events
  if event.villain and event.villain.visible and game.city.inside.place=="":
   boss=event.display_name().to_upper()
   max_pips=event.villain_full
   pips=event.villain_hp
   var delta=event.villain.position-h.position
   if delta.length()<16 and event.clear_shot():
    if not h.camera.is_position_behind(event.villain.position):opacity=0
    if event.villain_timer<=.65 and event.villain_mode=="ready":
     warning=event.villain_timer
     var d=delta.rotated(Vector3.UP,-h.pivot.rotation.y)
     alert_dir=Vector2(d.x,d.z).normalized()
  if event.gang and game.city.inside.place=="":
   var cue=event.gang.threat()
   if cue and cue[1]<=.65:
    warning=cue[1]
    var d=(cue[0]-h.position).rotated(Vector3.UP,-h.pivot.rotation.y)
    alert_dir=Vector2(d.x,d.z).normalized()
 if battle and game.city.inside.place=="":
  var i=battle.nearest(18) if not h.civilian else -1
  if i>=0 and not h.camera.is_position_behind(battle.drones[i].position):
   target=h.camera.unproject_position(battle.drones[i].position)
   pips=int(battle.info.hp[i])
   opacity=0
  for j in 2:
   if not battle.threat(j) or battle.timers[j]>=warning:continue
   warning=battle.timers[j]
   var dir=(battle.drones[j].position-h.position).rotated(Vector3.UP,-h.pivot.rotation.y)
   alert_dir=Vector2(dir.x,dir.z).normalized()
 queue_redraw()

# A watchful eye over each guard: it fills as he notices you. The one in reach gets a ring:
# blue when nobody would see it, red and broken when somebody would.
func draw_sights():
 for s in sights:
  var p=s[0]
  var tint=GOLD.lerp(RED,smoothstep(.45,.95,s[1]))
  var lens=PackedVector2Array()
  for i in 17:lens.append(p+Vector2(lerpf(-13,13,i/16.0),-7*sin(PI*i/16.0)))
  for i in range(1,16):lens.append(p+Vector2(lerpf(13,-13,i/16.0),7*sin(PI*i/16.0)))
  draw_circle(p,16,Color(INK,.82))
  if s[1]>.02:draw_arc(p,18,-PI/2,-PI/2+TAU*s[1],32,tint,4,true)
  draw_colored_polygon(lens,tint if s[1]>.02 else Color("c4d5ef"))
  draw_circle(p,4.2,INK)
  if s[2]==1:draw_arc(p,25,0,TAU,40,ICE,3,true)
  if s[2]==2:
   for k in 6:draw_arc(p,25,k*TAU/6,k*TAU/6+.62,8,RED,3,true)

# Jordan's window: his webcam on your visor, tied to the speech bar he is talking in.
func draw_caller():
 if caller.size.x<=0:return
 var p=caller.position
 slant(p.x-3,p.y-3,94,94,INK,8)
 slant(p.x,p.y,88,88,ICE,8)
 slant(p.x+3,p.y+3,82,82,BLUE,8)
 draw_texture_rect_region(preload("res://link.gd").FACE,Rect2(p.x+6,p.y+5,76,79),Rect2(mood*200,0,200,208))
 for i in 5: # voice meter
  var tall=3+9*absf(sin(clock*(9+i*1.7)+i))
  draw_rect(Rect2(p.x+9+i*5,p.y+80-tall,3,tall),ICE)

func draw_marks():
 for m in marks:
  var c=RED if m[2] else GOLD
  diamond(m[0],11,INK)
  diamond(m[0],7.5,c)
  if m[1]=="":continue
  var w=HEAD.get_string_size(m[1],HORIZONTAL_ALIGNMENT_LEFT,-1,14).x
  slant(m[0].x-w*.5-10,m[0].y+14,w+18,22,INK,6)
  type_line(HEAD,m[0].x-w*.5,m[0].y+30,m[1],14,Color.WHITE,220)

func _draw():
 draw_sights()
 draw_marks()
 draw_caller()
 for t in tags:
  var w=HEAD.get_string_size(t[1].to_upper(),HORIZONTAL_ALIGNMENT_LEFT,-1,15).x
  slant(t[0].x-w*.5-12,t[0].y-17,w+20,23,INK,6)
  slant(t[0].x-w*.5-9,t[0].y+4,w+14,3,RED,2)
  type_line(HEAD,t[0].x-w*.5,t[0].y-1,t[1].to_upper(),15,Color.WHITE,200)
 if active:
  slant(21,22,281,51,INK,15)
  slant(25,20,276,46,BLUE,14)
  for x in 17:
   for y in 4: draw_circle(Vector2(219+x*5-y,24+y*5),.55+x*.048,Color("2d4774"))
  type_line(HEAD,68,42,area,18,Color.WHITE,179)
  type_line(HEAD,252,42,str(hp),17,ICE if hp>25 else RED,38)
  slant(60,48,223,13,INK,4)
  var bar=ICE if hp>50 else (GOLD if hp>25 else RED)
  for i in 10:
   var x=64+i*21.9
   slant(x,50,19.9,9,Color("354469"),3)
   for meter in [[echo,Color.WHITE],[hp,bar]]:
    var t=clampf(meter[0]*.1-i,0,1)
    if t>0:slant(x,50,19.9*t,9,meter[1],3)
  # Super meter: gold is earned, and a full bar flashes with the button that spends it.
  if not civil:
   slant(57,60,223,8,INK,3)
   if power>2:slant(60,61,2.18*power,5,GOLD if power<100 or fmod(clock,.5)<.36 else Color.WHITE,3)
   if power>=100 and super_key!="": # touch players get the button itself
    var low=view.y-74+2*sin(clock*6)
    slant(24,low,176,38,INK,12)
    slant(29,low+3,166,32,GOLD,11)
    type_line(HEAD,49,low+26,"SUPER   "+super_key,20,INK,140)
  diamond(Vector2(42,45),31,INK)
  diamond(Vector2(42,43),26,ICE)
  diamond(Vector2(42,43),22,INK)
  draw_colored_polygon(PackedVector2Array([Vector2(44,28),Vector2(31,46),Vector2(41,46),Vector2(36,59),Vector2(54,40),Vector2(44,40),Vector2(51,28)]),ICE)
 if goal!="":
  var w=clampf(BODY.get_string_size(goal,HORIZONTAL_ALIGNMENT_LEFT,-1,16).x+29,194,369)
  slant(20,94,w,33,Color("080f23ed"))
  slant(23,79,124,20,RED if crime else GOLD,6)
  type_line(HEAD,35,94,title,13,INK,108)
  if meters!="":
   slant(150,79,62,20,INK,6)
   type_line(HEAD,161,94,meters,13,GOLD,48)
  type_line(BODY,34,117,goal,16,Color.WHITE,w-21)
 if opacity>0:
  var p=pin+Vector2.UP*2*sin(clock*3)
  var tint=RED if crime else GOLD
  if crime:
   draw_arc(p,21+7*fposmod(clock,1.0),0,TAU,28,Color(RED,opacity*(1-fposmod(clock,1.0))),3,true)
   draw_circle(p,19,Color(INK,opacity))
   draw_circle(p,16,Color(RED,opacity))
   draw_string(HEAD,p+Vector2(-5,9),"!",HORIZONTAL_ALIGNMENT_LEFT,-1,25,Color(Color.WHITE,opacity))
  else:
   diamond(p+Vector2.DOWN*2,18,Color(INK,opacity))
   diamond(p,15,Color(GOLD,opacity))
   diamond(p,10,Color(INK,opacity))
   diamond(p,5,Color(GOLD,opacity))
  if arrow!=Vector2.ZERO:
   var side=arrow.orthogonal()*7
   var tip=p+arrow*30
   var tri=PackedVector2Array([tip,p+arrow*19+side,p+arrow*19-side,tip])
   draw_polyline(tri,Color(INK,opacity),4,true)
   draw_colored_polygon(tri.slice(0,3),Color(tint,opacity))
 if boss!="":
  var x=view.x*.5-134
  slant(x,15,260,49,INK,14)
  type_line(HEAD,x+26,37,boss,17,Color.WHITE,217)
  for j in max_pips:
   var w=224.0/max_pips
   slant(x+19+w*j,44,w-3,10,RED if j<pips else BLUE,4)
 elif pips>0 and target.x>0 and target.x<view.x and target.y>0 and target.y<view.y:
  for s in [-1,1]:
   var a=0 if s>0 else PI
   draw_arc(target,33,a-.54,a+.54,14,INK,5,true)
   draw_arc(target,33,a-.54,a+.54,14,ICE,2,true)
  for i in 4:
   slant(target.x-22+i*11,target.y-37,11,7,INK,2)
   slant(target.x-21+i*11,target.y-36,9,5,RED if i<pips else BLUE,2)
 if follow_up!="":
  var left=view.x*.5-78.
  var top=view.y*.5+90.
  slant(left,top,150,29,INK,9)
  type_line(HEAD,left+15,top+20,follow_up,15,ICE,132)
  slant(left,top+27,149*expires,3,ICE,2)
 if warning<.66:
  var a=alert_dir.angle()
  var center=view*.5
  var r=61+warning*49
  var c=ICE if warning<=.2 else RED
  draw_arc(center,r,a-.49,a+.49,32,INK,10,true)
  draw_arc(center,r,a-.46,a+.46,32,c,5,true)
  diamond(center+alert_dir*(r+2),10,INK)
  diamond(center+alert_dir*(r+2),6,c)
 if flash>0:
  for i in 4:
   var d=Vector2.RIGHT.rotated(PI*.25+i*PI*.5)
   draw_line(hit_at+d*(22-flash*80),hit_at+d*30,Color(Color.WHITE,flash*6),4,true)
