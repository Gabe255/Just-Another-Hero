extends Control
## The suit wardrobe. Every suit is a comic cover: your hero stands on it in 3D, spins, and changes as you flip through.
const INK=Color("0d0f1a")
const PAPER=Color("fbf4e2")
const GOLD=Color("ffd23c")
const BLURB={
 "Original":["Stitched together at 2 a.m. Jordan helped. Jordan will not stop mentioning it.","Built in nine days out of parts you promised to return."],
 "Black & White":"Printed before they could afford color. Still the best look on the page.",
 "Ember":"Runs warm. Smells a little like toast.",
 "Evergreen":"For the parts of the city that still have trees in them.",
 "Ultraviolet":"Glows in places the other suits don't have.",
 "Daylight":"Nothing to hide, and impossible to keep clean.",
 "City's Own":"Five crews gone. The neighborhoods chipped in for the thread.",
 "Storm Coat":"Cut long, hood up, bolt down the back. It snaps when the wind picks up.",
 "Bulwark":"Twice the plate, half the patience. Doors are a suggestion now.",
 "Everyday":"What you had on when it happened.",
 "Campus Green":"You blend right in with the lawn.",
 "Mustard Jacket":"Loud enough that nobody looks at your face.",
 "Burgundy":"Jordan says it makes you look like you read.",
 "Gray Day":"Forgettable on purpose."}
var game
var gear
var port=SubViewport.new()
var stage=Node3D.new()
var cam=Camera3D.new()
var shot=TextureRect.new()
var front=Control.new()
var model
var suits=true
var pick=0
var spin=0.0
var whirl=0.0 # extra turn while the suit changes
var show_off=0.0
var flash=0.0
var pop=0.0
var ground=Color("2a3a66")
var accent=Color("63efff")
var pics={}
var after=Callable()

func setup(g):
 game=g
 gear=g.gear
 set_anchors_and_offsets_preset(PRESET_FULL_RECT)
 mouse_filter=MOUSE_FILTER_IGNORE
 port.own_world_3d=true
 port.transparent_bg=true
 port.size=Vector2i(560,700)
 port.render_target_update_mode=SubViewport.UPDATE_DISABLED
 add_child(port)
 port.add_child(stage)
 var sky=WorldEnvironment.new()
 sky.environment=Environment.new()
 sky.environment.background_mode=Environment.BG_COLOR
 sky.environment.background_color=Color(0,0,0,0)
 sky.environment.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
 sky.environment.ambient_light_color=Color("aab6e6")
 sky.environment.ambient_light_energy=.55
 stage.add_child(sky)
 for l in [[Vector3(-38,-32,0),"fff1d8",1.25],[Vector3(-12,150,0),"7fb4ff",.5]]:
  var sun=DirectionalLight3D.new()
  sun.rotation_degrees=l[0]
  sun.light_color=Color(l[1])
  sun.light_energy=l[2]
  stage.add_child(sun)
 stage.add_child(cam)
 cam.fov=30
 cam.position=Vector3(0,1.02,4.35)
 cam.look_at_from_position(cam.position,Vector3(0,.93,0))
 shot.mouse_filter=MOUSE_FILTER_IGNORE
 shot.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
 shot.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_CENTERED
 add_child(shot)
 front.set_anchors_preset(PRESET_FULL_RECT)
 front.mouse_filter=MOUSE_FILTER_IGNORE
 front.draw.connect(draw_front)
 add_child(front)
 hide()

func list():return gear.closet(suits)
func wearing():return int(gear.mine("look") if suits else game.city.data.clothes)

func open(for_suits=true,then=Callable()):
 after=then
 suits=for_suits
 game.menu("wardrobe")
 game.panel.hide()
 game.dim.hide()
 get_viewport().disable_3d=true # nothing behind this page is visible
 port.msaa_3d=get_viewport().msaa_3d
 port.render_target_update_mode=SubViewport.UPDATE_ALWAYS
 shot.texture=port.get_texture()
 spin=.35
 show()
 choose(wearing(),true)

func close():
 hide()
 get_viewport().disable_3d=false
 port.render_target_update_mode=SubViewport.UPDATE_DISABLED
 if model:model.queue_free()
 model=null
 if after.is_valid():after.call()
 else:game.menu("")

func tab(to):
 if to==suits:return
 suits=to
 choose(wearing(),true)
 game.sfx.play("whoosh",1.2,-6)

func choose(i,fresh=false):
 i=posmod(i,list().size())
 if i==pick and not fresh:return
 pick=i
 var look=list()[pick]
 if model==null:
  model=game.hero.visual.get_script().new()
  stage.add_child(model)
 model.outfit=-1
 model.equip(game.hero.origin if suits else model.CIVILIAN)
 gear.paint(model,look,suits)
 # Cover colors come from the suit itself.
 accent=Color(look[2]) if look.size()>2 else (Color("63efff") if suits else Color("8ea2ff"))
 var cloth=Color(look[3]) if look.size()>3 else Color("27418f")
 ground=Color.from_hsv(accent.h,clampf(accent.s*.9,.0,.72),.62) if accent.s>.12 else Color("59617a")
 if not suits:ground=cloth.lightened(.25)
 whirl=TAU
 flash=1
 pop=1
 show_off=0
 if not fresh:game.sfx.play("click")

func wear():
 if gear.choose(suits,pick):
  show_off=1.5
  flash=1
 else:pop=1

func _process(dt):
 if not visible:return
 var pad=Input.get_vector("cam_l","cam_r","cam_u","cam_d",.2)
 spin+=pad.x*dt*3.2
 whirl=lerpf(whirl,0,1-exp(-dt*7))
 flash=move_toward(flash,0,dt*4)
 pop=move_toward(pop,0,dt*4.5)
 show_off=maxf(0,show_off-dt)
 game.controls.look=Vector2.ZERO
 model.player.advance(dt)
 model.rotation.y=PI+spin+whirl
 if show_off>0:
  var t=1.5-show_off
  model.power(minf(1,minf(t*5,show_off*4)),smoothstep(.45,.6,t))
 var c=cover()
 var grow=1.0+pop*pop*.05
 shot.size=Vector2(c.size.y*.8*1.12,c.size.y*1.12)*grow
 shot.position=c.get_center()-shot.size*.5+Vector2(0,c.size.y*.045)
 queue_redraw()
 front.queue_redraw()

# ---------- layout ----------
func cover():
 var h=minf(size.y-56,size.x*.5)
 return Rect2(maxf(26,size.x*.055),(size.y-h)*.5,h*.72,h)
func side():
 var c=cover()
 return Rect2(c.end.x+58,34,size.x-c.end.x-92,size.y-68)
func card(i):
 var s=side()
 var per=4
 var w=minf(118,(s.size.x-36)/per)
 var h=minf(w*1.32,(s.size.y-300)*.5)
 w=h/1.32
 return Rect2(s.position.x+(i%per)*(w+12),s.position.y+196+(i/per)*(h+12),w,h)
func button(i): # wear, back
 var s=side()
 return Rect2(s.position.x+[0,232][i],s.end.y-58,[218,130][i],54)
func tab_spot(i):
 var s=side()
 return Rect2(s.position.x+i*156,s.position.y,146,40)

func write(on,font,at,text,px,color,align=HORIZONTAL_ALIGNMENT_LEFT,width=-1.0,edge=0):
 if edge>0:on.draw_string_outline(font,at,text,align,width,px,edge,INK)
 on.draw_string(font,at,text,align,width,px,color)

func _draw():
 var head=game.moments.HEAD
 var c=cover()
 draw_rect(Rect2(Vector2.ZERO,size),INK.lightened(.05))
 for i in 9: # quiet halftone falling off from the lower right corner
  for j in 9-i:draw_circle(size-Vector2(i*26+(j%2)*13,j*22),11*(1-(i+j)/9.0),Color(ground,.45))
 # The cover.
 draw_rect(Rect2(c.position+Vector2(10,12),c.size),Color(0,0,0,.45))
 draw_rect(c,PAPER)
 var art=c.grow(-10)
 draw_rect(art,ground)
 var heart=art.get_center()+Vector2(0,-art.size.y*.06)
 for i in 18: # burst behind the hero, turning slowly
  var a=i*TAU/18+Time.get_ticks_msec()*.00006
  var ray=PackedVector2Array([heart,heart+Vector2.from_angle(a)*900,heart+Vector2.from_angle(a+TAU/36)*900])
  for piece in Geometry2D.intersect_polygons(ray,PackedVector2Array([art.position,Vector2(art.end.x,art.position.y),art.end,Vector2(art.position.x,art.end.y)])):
   draw_colored_polygon(piece,Color(ground.lightened(.13),1))
 for i in 12:
  for j in 7:
   var r=6.2*(1-j/7.0)
   draw_circle(Vector2(art.position.x+10+i*(art.size.x-20)/11.0,art.end.y-8-j*13),r,Color(INK,.32))
 var w=art.size.x
 write(self,head,art.position+Vector2(0,34),"JUST ANOTHER",int(w*.072),PAPER,HORIZONTAL_ALIGNMENT_CENTER,w,8)
 write(self,head,art.position+Vector2(0,34+w*.31),"HERO",int(w*.36),accent.lightened(.25) if accent.s<.9 else accent,HORIZONTAL_ALIGNMENT_CENTER,w,18)
 # Standing shadow.
 draw_set_transform(Vector2(art.get_center().x,art.end.y-8),0,Vector2(1,.16))
 draw_circle(Vector2.ZERO,w*.25,Color(INK,.5))
 draw_set_transform(Vector2.ZERO)
 draw_rect(art,INK,false,4)

func state(i):
 var l=list()[i]
 if i==wearing():return "WEARING"
 if gear.has_it(i,l):return "OWNED"
 if l[1]<0:return "%d / 5 HIDEOUTS"%game.city.data.hideouts.size()
 return "$%d"%l[1]

func draw_front():
 var head=game.moments.HEAD
 var body=game.moments.BODY
 var on=front
 var c=cover()
 var s=side()
 var l=list()[pick]
 if flash>0:on.draw_rect(c.grow(-10),Color(1,1,1,flash*.75))
 # Issue box and title strip sit over the art, like a real cover.
 var box=Rect2(c.position+Vector2(20,20),Vector2(58,66))
 on.draw_rect(box,PAPER)
 on.draw_rect(box,INK,false,3)
 write(on,body,box.position+Vector2(0,20),"SUIT" if suits else "LOOK",13,INK,HORIZONTAL_ALIGNMENT_CENTER,58)
 write(on,head,box.position+Vector2(0,52),str(pick+1),30,INK,HORIZONTAL_ALIGNMENT_CENTER,58)
 var strip=Rect2(c.position.x-14,c.end.y-64,c.size.x*.78,46)
 on.draw_colored_polygon(PackedVector2Array([strip.position,strip.position+Vector2(strip.size.x,0),strip.end-Vector2(16,0),strip.position+Vector2(0,46)]),INK)
 write(on,head,strip.position+Vector2(20,33),l[0].to_upper(),25,PAPER)
 # Right side.
 for i in 2:
  var r=tab_spot(i)
  var live=(i==0)==suits
  on.draw_rect(r,PAPER if live else INK.lightened(.14))
  write(on,head,r.position+Vector2(0,28),["SUITS","STREETWEAR"][i],19,INK if live else Color(PAPER,.75),HORIZONTAL_ALIGNMENT_CENTER,r.size.x)
 write(on,head,s.position+Vector2(0,92),l[0],int(minf(42,s.size.x*.085)),PAPER)
 var words=BLURB[l[0]]
 if words is Array:words=words[game.hero.origin]
 on.draw_multiline_string(body,s.position+Vector2(0,120),words,HORIZONTAL_ALIGNMENT_LEFT,s.size.x-10,18,2,Color(PAPER,.86))
 for i in 3 if l.size()>2 else 0:
  var at=s.position+Vector2(8+i*30,170)
  if i+2<l.size() and i+2<5:
   on.draw_circle(at,11,INK)
   on.draw_circle(at,9,Color(l[i+2]))
 write(on,body,s.position+Vector2(s.size.x-160,176),"$%d"%game.city.data.money,18,GOLD,HORIZONTAL_ALIGNMENT_RIGHT,150)
 for i in list().size():
  var r=card(i)
  var q=list()[i]
  var glow=Color(q[2]) if q.size()>2 else (Color("63efff") if suits else Color("8ea2ff"))
  if i==pick:r=r.grow(5)
  on.draw_rect(Rect2(r.position+Vector2(4,5),r.size),Color(0,0,0,.45))
  on.draw_rect(r,PAPER)
  var inner=r.grow(-4)
  on.draw_rect(inner,Color.from_hsv(glow.h,clampf(glow.s*.9,0,.7),.6) if glow.s>.12 else Color("59617a"))
  var pic=portrait(i)
  if pic:on.draw_texture_rect(pic,inner,false,Color.WHITE if gear.has_it(i,q) else Color(.16,.17,.26))
  if i==pick:on.draw_rect(r,GOLD,false,5)
  var tag=Rect2(inner.position+Vector2(0,inner.size.y-20),Vector2(inner.size.x,20))
  on.draw_rect(tag,GOLD if i==wearing() else INK)
  write(on,body,tag.position+Vector2(0,15),state(i),13 if state(i).length()<9 else 10,INK if i==wearing() else PAPER,HORIZONTAL_ALIGNMENT_CENTER,tag.size.x)
 var can=pick==wearing() or gear.has_it(pick,l) or gear.affords(l)
 for i in 2:
  var r=button(i)
  on.draw_rect(Rect2(r.position+Vector2(3,4),r.size),Color(0,0,0,.4))
  on.draw_rect(r,(GOLD if can else Color("6b7087")) if i==0 else PAPER)
  on.draw_rect(r,INK,false,3)
  var t="Back"
  if i==0:t="Wearing it" if pick==wearing() else ("Wear it" if gear.has_it(pick,l) else ("Clear every hideout" if l[1]<0 and not gear.affords(l) else ("Buy   $%d"%l[1] if l[1]>0 else "Claim it")))
  write(on,head,r.position+Vector2(0,35),t,21 if t.length()<14 else 17,INK,HORIZONTAL_ALIGNMENT_CENTER,r.size.x)

func portrait(i):
 var key="%s_%d"%[game.hero.origin if suits else "c",i]
 if not pics.has(key):
  var path="res://assets/ui/suits/%s.png"%key
  pics[key]=load(path) if ResourceLoader.exists(path) else null
 return pics[key]

func input(e):
 if e is InputEventMouseButton and e.pressed and e.button_index==MOUSE_BUTTON_LEFT: # touches arrive here too
  for i in list().size():if card(i).has_point(e.position):choose(i)
  for i in 2:
   if tab_spot(i).has_point(e.position):tab(i==0)
   if button(i).has_point(e.position):[wear,close][i].call()
 elif e is InputEventMouseMotion and e.button_mask&MOUSE_BUTTON_MASK_LEFT:spin+=e.relative.x*.012
 elif e.is_action_pressed("ui_left") or (e.is_action_pressed("left") and e is InputEventKey):choose(pick-1)
 elif e.is_action_pressed("ui_right") or (e.is_action_pressed("right") and e is InputEventKey):choose(pick+1)
 elif e.is_action_pressed("ui_up") or (e.is_action_pressed("forward") and e is InputEventKey):if pick>3:choose(pick-4)
 elif e.is_action_pressed("ui_down") or (e.is_action_pressed("back") and e is InputEventKey):if pick+4<list().size():choose(pick+4)
 elif e is InputEventJoypadButton and e.pressed:
  match e.button_index:
   JOY_BUTTON_A:wear()
   JOY_BUTTON_B:close()
   JOY_BUTTON_LEFT_SHOULDER:tab(true)
   JOY_BUTTON_RIGHT_SHOULDER:tab(false)
 elif e.is_action_pressed("ui_accept"):wear()
 elif e.is_action_pressed("ui_cancel") or e.is_action_pressed("pause"):close()
 elif e is InputEventKey and e.pressed and e.keycode==KEY_TAB:tab(not suits)
