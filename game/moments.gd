extends Control
## The fight as a comic. Five cameras catch the big beats from dramatic angles, the last hit slams three panels
## over the screen, and the whole fight is printed as a page the player keeps.
const HEAD=preload("res://assets/fonts/OpenSans-ExtraBoldItalic.ttf")
const BODY=preload("res://assets/fonts/OpenSans-Semibold.ttf")
const INK=Color("0d0f1a")
const PAPER=Color("fbf4e2")
const GOLD=Color("ffd23c")
const RED=Color("ff4152")
const SHOT=Vector2i(560,350)
const PAGE=Vector2i(720,1060)
const DIR="user://comics"
const KEEP=12
const HOLD=1.15
const STAR_HOLD=1.7
const WIDE=Vector2i(1200,360)
# Finisher layout in 0..1 screen space: a tall slanted panel and two stacked beside it.
const PANELS=[[[.02,.03],[.60,.03],[.53,.97],[.02,.97]],[[.62,.03],[.98,.03],[.98,.47],[.587,.47]],[[.583,.51],[.98,.51],[.98,.97],[.55,.97]]]
var game
var slots=[] # {port, cam, weight, fresh}
var rest=0.0
var show_age=-1.0 # finisher clock in real seconds
var last_tick=0
var picks=[]
var viewing=null # a saved page on the phone
var printing=false
var star # who the entrance card is about: {node, name, line, color}
var star_age=-1.0

func setup(g):
 game=g
 mouse_filter=MOUSE_FILTER_IGNORE
 set_anchors_and_offsets_preset(PRESET_FULL_RECT)
 for i in 5:
  var port=SubViewport.new()
  port.size=SHOT
  port.render_target_update_mode=SubViewport.UPDATE_DISABLED
  add_child(port)
  var cam=Camera3D.new()
  port.add_child(cam)
  slots.append({"port":port,"cam":cam,"weight":0.0})

func enabled():return game.profile.data.get("effects",true)

func clear():
 for s in slots:s.weight=0.0
 rest=0
 if star:end_entrance()

# Low and close, off to one side of the line between the hero and the hit. First clear view wins.
func angle(at,style):
 var hero=game.hero
 var me=hero.position+Vector3.UP*1.15
 var line=at-me
 line.y=0
 line=line.normalized() if line.length()>.2 else -hero.visual.global_basis.z
 var side=line.cross(Vector3.UP)
 var mid=me.lerp(at,.5)
 var gap=me.distance_to(at)
 var options={
  "side":[side*(2.6+gap*.6)+Vector3.DOWN*.55,-side*(2.6+gap*.6)+Vector3.DOWN*.55],
  "face":[line*(gap*.5+1.9)+side*.9+Vector3.UP*.1,line*(gap*.5+1.9)-side*.9+Vector3.UP*.1],
  "back":[-line*(gap*.5+1.5)+side*1.1+Vector3.UP*.5,-line*(gap*.5+1.5)-side*1.1+Vector3.UP*.5],
  "high":[Vector3.UP*5.2-line*2.6,Vector3.UP*4.6+side*3.0]}[style]
 options.append(Vector3.UP*2.4-line*3.4)
 for o in options:
  var eye=mid+o
  eye.y=maxf(eye.y,.32)
  if hero.ray(mid,eye).is_empty():return [eye,at if style=="face" and gap>5 else mid]
 return [mid+Vector3.UP*3-line*2.2,mid]

func aim(s,at,style,tilt,weight):
 var view=angle(at,style)
 if style=="face":view[1]=game.hero.position+Vector3.UP*1.45
 s.cam.look_at_from_position(view[0],view[1]+Vector3(.001,0,0))
 s.cam.rotate_object_local(Vector3.BACK,tilt)
 s.cam.fov={"side":58.0,"face":44.0,"back":62.0,"high":56.0}[style]
 s.weight=weight
 s.port.render_target_update_mode=SubViewport.UPDATE_ONCE

# Something worth printing happened. The dullest shot of the fight makes room for it.
func moment(at,weight,style="side"):
 if not enabled() or rest>0 or show_age>=0 or printing:return false
 var slot=slots[0]
 for s in slots:if s.weight<slot.weight:slot=s
 if slot.weight>=weight:return false
 rest=.9
 aim(slot,at,style,randf_range(-.12,.12),weight)
 return true

# The last enemy goes down.
func finisher(at,forced=false):
 if not enabled() or show_age>=0 or (game.testing and not forced):return
 var list=slots.duplicate()
 list.sort_custom(func(a,b):return a.weight<b.weight)
 picks=list.slice(0,3)
 var styles=["side","face","high"]
 for i in 3:aim(picks[i],at,styles[i],[-.09,.07,-.05][i],20.0-i)
 show_age=0
 last_tick=Time.get_ticks_msec()
 game.impact_id+=1 # an older hit-stop must not end this one
 Engine.time_scale=.07
 game.sfx.play("page",1,-2)

func end_finisher():
 show_age=-1
 Engine.time_scale=1.0
 queue_redraw()

func _process(dt):
 rest-=dt
 if star:star_tick()
 if show_age<0:return
 var now=Time.get_ticks_msec()
 var before=show_age
 show_age+=minf((now-last_tick)*.001,.05)
 last_tick=now
 for t in [.11,.22]:if before<t and show_age>=t:game.sfx.play("page",1.0+t,-2)
 if show_age>HOLD or game.page!="":end_finisher()
 queue_redraw()

# A supervillain walks on: one wide panel, their name across it.
func entrance(node,title,line,color,forced=false):
 if not enabled() or show_age>=0 or (game.testing and not forced):return
 star={"node":node,"name":title.to_upper(),"line":line,"color":color}
 star_age=0
 slots[4].port.size=WIDE
 last_tick=Time.get_ticks_msec()
 game.impact_id+=1
 Engine.time_scale=.12
 game.sfx.play("page",.8,0)

func end_entrance():
 star=null
 star_age=-1
 slots[4].port.size=SHOT
 Engine.time_scale=1.0
 queue_redraw()

func star_tick():
 var now=Time.get_ticks_msec()
 var before=star_age
 star_age+=minf((now-last_tick)*.001,.05)
 last_tick=now
 if star_age>STAR_HOLD or game.page!="" or not is_instance_valid(star.node):
  end_entrance()
  return
 if before<.16 and star_age>=.16:game.sfx.play("slam",.8,-4)
 # Low, close and slowly pushing in.
 var s=slots[4]
 s.weight=0
 var n=star.node
 var f=-n.global_basis.z
 var bone=n.rig.find_bone("Head")
 var chest=(n.rig.to_global(n.rig.get_bone_global_pose(bone).origin) if bone>=0 else n.global_position+Vector3.UP*.7)+Vector3.DOWN*.12
 s.cam.look_at_from_position(chest+f*(2.7-.35*star_age)+f.cross(Vector3.UP)*.75+Vector3.DOWN*.55,chest+f.cross(Vector3.UP)*-.62)
 s.cam.rotate_object_local(Vector3.BACK,-.07)
 s.cam.fov=25
 s.port.render_target_update_mode=SubViewport.UPDATE_ONCE
 queue_redraw()

func draw_star():
 var inn=1.0-pow(1.0-clampf(star_age/.16,0,1),3)
 var out=pow(clampf((star_age-STAR_HOLD+.14)/.14,0,1),2)
 var x=size.x*((inn-1.0)+out)
 var a=size.y*.27
 var b=size.y*.73
 var lean=size.y*.07
 var poly=PackedVector2Array([Vector2(x-30,a+lean),Vector2(x+size.x+30,a-lean),Vector2(x+size.x+30,b-lean*.4),Vector2(x-30,b+lean*.4)])
 var rim=PackedVector2Array([poly[0]+Vector2(0,-15),poly[1]+Vector2(0,-15),poly[2]+Vector2(0,15),poly[3]+Vector2(0,15)])
 draw_colored_polygon(rim,PAPER)
 panel(self,poly,slots[4].port.get_texture(),Vector2.ZERO,8,WIDE)
 # Halftone runs in from the side the name sits on.
 for i in 26:
  for j in 14:
   var at=Vector2(size.x*(1.02-i*.02)+(j%2)*size.x*.01,a+(j+.5)*(b-a)/14.0)
   var r=(1.0-i/26.0)*size.x*.0092
   if r>.8:draw_circle(at+Vector2(x,0),r,Color(INK,.86))
 var fs=int(minf(size.y*.145,size.x*.5/maxf(1.0,HEAD.get_string_size(star.name,HORIZONTAL_ALIGNMENT_LEFT,-1,100).x/100.0)))
 var w=HEAD.get_string_size(star.name,HORIZONTAL_ALIGNMENT_LEFT,-1,fs).x
 var slide=(1.0-clampf((star_age-.1)/.14,0,1))*size.x*.5
 var p=Vector2(size.x-w-size.x*.045+slide+x,size.y*.52)
 draw_set_transform(p,-.045)
 draw_string_outline(HEAD,Vector2(6,7),star.name,HORIZONTAL_ALIGNMENT_LEFT,-1,fs,18,INK)
 draw_string_outline(HEAD,Vector2.ZERO,star.name,HORIZONTAL_ALIGNMENT_LEFT,-1,fs,18,INK)
 draw_string(HEAD,Vector2.ZERO,star.name,HORIZONTAL_ALIGNMENT_LEFT,-1,fs,star.color)
 var lw=BODY.get_string_size(star.line,HORIZONTAL_ALIGNMENT_LEFT,-1,24).x
 var q=Vector2(w-lw-14,fs*.2)
 draw_colored_polygon(PackedVector2Array([q+Vector2(-16,0),q+Vector2(lw+22,0),q+Vector2(lw+14,38),q+Vector2(-24,38)]),PAPER)
 draw_string(BODY,q+Vector2(0,28),star.line,HORIZONTAL_ALIGNMENT_LEFT,-1,24,INK)
 draw_set_transform(Vector2.ZERO)

func ink_line(c,points,width):
 var loop=points.duplicate()
 loop.append(points[0])
 loop.append(points[1])
 c.draw_polyline(loop,INK,width,true)

func panel(c,poly,tex,drop,width,shot=SHOT):
 var r=Rect2(poly[0],Vector2.ZERO)
 for p in poly:r=r.expand(p)
 # Fill the panel without stretching the picture.
 var want=r.size.x/r.size.y
 var have=float(shot.x)/shot.y
 var span=Vector2(want/have,1) if want<have else Vector2(1,have/want)
 var uv=PackedVector2Array()
 var shade=PackedVector2Array()
 for p in poly:
  uv.append(((p-r.position)/r.size-Vector2.ONE*.5)*span+Vector2.ONE*.5)
  shade.append(p+drop)
 c.draw_colored_polygon(shade,Color(INK,.4))
 c.draw_polygon(poly,PackedColorArray([Color.WHITE]),uv,tex)
 ink_line(c,poly,width)

func _draw():
 if viewing:
  var h=minf(size.y*.94,(size.x-540)*viewing.get_height()/viewing.get_width()) # photos are wide, pages are tall
  var w=h*viewing.get_width()/viewing.get_height()
  var at=Vector2(maxf(18,size.x*.5-w-70),(size.y-h)*.5)
  draw_rect(Rect2(at+Vector2(8,9),Vector2(w,h)),Color(0,0,0,.5))
  draw_texture_rect(viewing,Rect2(at,Vector2(w,h)),false)
  return
 if star:draw_star()
 if show_age<0:return
 var out=clampf((show_age-HOLD+.16)/.16,0,1)
 for i in 3:
  var t=show_age-i*.11
  if t<0:continue
  var k=1.0+.2*pow(1.0-clampf(t/.09,0,1),2)
  var drift=Vector2([-1,1,1][i]*size.x*.8*out*out,0)
  var poly=PackedVector2Array()
  var mid=Vector2.ZERO
  for p in PANELS[i]:mid+=Vector2(p[0],p[1])*size/4.0
  for p in PANELS[i]:poly.append(mid+(Vector2(p[0],p[1])*size-mid)*k+drift)
  var rim=PackedVector2Array()
  for p in poly:rim.append(mid+drift+(p-mid-drift)*1.035)
  draw_colored_polygon(rim,PAPER)
  panel(self,poly,picks[i].port.get_texture(),Vector2.ZERO,8)

# ---------- the printed page ----------
func count():return int(game.profile.data.get("comics",0))

func file(n):return "%s/%d.png"%[DIR,n]

func shelf():
 var out=[]
 for n in range(count(),0,-1):if FileAccess.file_exists(file(n)):out.append(n)
 return out

func print_page(title,place):
 var best=slots.filter(func(s):return s.weight>0)
 if best.size()<3 or printing or not enabled():
  clear()
  return
 best.sort_custom(func(a,b):return a.weight<b.weight) # the finisher closes the page
 printing=true
 while show_age>=0:await get_tree().process_frame
 var port=SubViewport.new()
 port.size=PAGE
 port.disable_3d=true
 port.render_target_update_mode=SubViewport.UPDATE_ONCE
 add_child(port)
 var paper=Control.new()
 paper.size=Vector2(PAGE)
 port.add_child(paper)
 var n=count()+1
 var picked=best
 paper.draw.connect(func():compose(paper,picked,title,place,n))
 if DisplayServer.get_name()!="headless":
  await RenderingServer.frame_post_draw
  await RenderingServer.frame_post_draw
  keep(port.get_texture().get_image())
 port.queue_free()
 clear()
 printing=false

func keep(img):
 var n=count()+1
 DirAccess.make_dir_recursive_absolute(DIR)
 if img.save_png(file(n))!=OK:return
 game.profile.data.comics=n
 if n>KEEP:DirAccess.remove_absolute(file(n-KEEP))
 game.save()

func compose(c,shots,title,place,n):
 var w=float(PAGE.x)
 var h=float(PAGE.y)
 c.draw_rect(Rect2(0,0,w,h),PAPER)
 for i in 10:
  for j in 10-i:c.draw_circle(Vector2(w-8-i*17-(j%2)*8,h-8-j*15),7.5*(1-(i+j)/10.0),Color(INK,.16))
 c.draw_rect(Rect2(0,0,w,108),INK)
 c.draw_colored_polygon(PackedVector2Array([Vector2(0,108),Vector2(w,92),Vector2(w,108)]),INK)
 c.draw_colored_polygon(PackedVector2Array([Vector2(w-150,0),Vector2(w,0),Vector2(w,108),Vector2(w-184,108)]),GOLD)
 c.draw_string(HEAD,Vector2(26,44),"JUST ANOTHER HERO",HORIZONTAL_ALIGNMENT_LEFT,-1,30,GOLD)
 c.draw_string(HEAD,Vector2(26,90),title,HORIZONTAL_ALIGNMENT_LEFT,480,36,Color.WHITE)
 c.draw_string(BODY,Vector2(w-140,40),"PAGE",HORIZONTAL_ALIGNMENT_LEFT,-1,20,INK)
 c.draw_string(HEAD,Vector2(w-146,92),"#%d"%n,HORIZONTAL_ALIGNMENT_LEFT,140,50,INK)
 # Rows of slanted panels. The last shot is always the big one.
 var layouts={3:[[0,1],[2]],4:[[0],[1,2],[3]],5:[[0,1],[2,3],[4]]}
 var rows=layouts[shots.size()]
 var top=128.0
 var room=h-top-58
 var tall=[]
 for r in rows:tall.append(1.55 if r==rows[-1] else 1.0)
 var total=0.0
 for t in tall:total+=t
 for ri in rows.size():
  var height=room*tall[ri]/total-14
  var x=24.0
  var wide=(w-48-(rows[ri].size()-1)*14)/rows[ri].size()
  for k in rows[ri].size():
   var lean=22.0
   var l0=x+(lean if k>0 else 0.0)
   var l1=x-(lean if k>0 else 0.0)
   var last=k==rows[ri].size()-1
   var poly=PackedVector2Array([Vector2(l0,top),Vector2(x+wide+(0.0 if last else lean),top),Vector2(x+wide-(0.0 if last else lean),top+height),Vector2(l1,top+height)])
   panel(c,poly,shots[rows[ri][k]].port.get_texture(),Vector2(5,6),6)
   x+=wide+14
  top+=height+14
 var text=place.to_upper()
 var tw=BODY.get_string_size(text,HORIZONTAL_ALIGNMENT_LEFT,-1,19).x
 c.draw_rect(Rect2(34,138,tw+24,34),INK)
 c.draw_rect(Rect2(36,140,tw+20,30),GOLD)
 c.draw_string(BODY,Vector2(46,162),text,HORIZONTAL_ALIGNMENT_LEFT,-1,19,INK)
 c.draw_string(BODY,Vector2(26,h-20),"WESTBROOK  /  "+("THE POWERED HERO" if game.hero.origin==0 else "THE ARMORED HERO"),HORIZONTAL_ALIGNMENT_LEFT,-1,18,Color(INK,.75))

# Phone: one page at a time, newest first.
func open(i=0):
 var all=shelf()
 if all.is_empty():
  game.dialog("MY COMICS",["Nothing printed yet. Win a big fight and the page shows up here."],["Back to CityWatch"],func(_i,_a):game.menu("phone"))
  return
 i=posmod(i,all.size())
 game.dialog("MY COMICS",["Page #%d     (%d of %d)"%[all[i],i+1,all.size()]],["Older page","Newer page","Back to CityWatch"],func(pick,_a):
  if pick==2:game.menu("phone")
  else:open(i+(1 if pick==0 else -1)))
 var img=Image.load_from_file(file(all[i]))
 if img:viewing=ImageTexture.create_from_image(img)
 queue_redraw()
