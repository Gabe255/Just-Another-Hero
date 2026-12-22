extends Control
## Freeze the moment, walk the camera around it, pick a pose and a print style, keep the picture with the comics.
const POSES=["As you were","Ready","Power up","Release","Flight","Landing"]
const STYLES=["Color","Ink","Sunset","Midnight","Newsprint"]
const ACTIONS=["Pose","Style","Closer","Farther","Take it","Done"]
var game
var cam=Camera3D.new()
var film=ColorRect.new()
var yaw=0.0
var tilt=-.1
var reach=3.4
var lift=1.05
var pose=0
var style=0
var fingers={}
var kept={}

func setup(g):
 game=g
 set_anchors_and_offsets_preset(PRESET_FULL_RECT)
 mouse_filter=MOUSE_FILTER_IGNORE
 g.add_child(cam)
 cam.fov=48
 film.set_anchors_preset(PRESET_FULL_RECT)
 film.mouse_filter=MOUSE_FILTER_IGNORE
 film.show_behind_parent=true
 var m=ShaderMaterial.new()
 m.shader=preload("res://assets/art/shaders/photo.gdshader")
 film.material=m
 add_child(film)
 hide()

func open():
 game.menu("photo")
 game.panel.hide()
 game.dim.hide()
 var h=game.hero
 kept={"v":h.velocity,"f":h.flying,"l":h.landing}
 yaw=h.pivot.rotation.y+PI*.85
 tilt=-.08
 reach=3.4
 lift=1.05
 pose=0
 set_style(0)
 fingers.clear()
 show()
 cam.make_current()

func close():
 hide()
 var h=game.hero
 h.velocity=kept.v
 h.flying=kept.f
 h.landing=kept.l
 h.camera.make_current()
 game.menu("")

func set_style(i):
 style=posmod(i,STYLES.size())
 film.material.set_shader_parameter("style",style)
 film.visible=style>0

func _process(dt):
 if not visible:return
 var h=game.hero
 var c=game.controls
 var pad=Input.get_vector("cam_l","cam_r","cam_u","cam_d",.2)
 var move=Input.get_vector("left","right","forward","back",.2)
 yaw-=pad.x*dt*2.2+move.x*dt*1.4
 tilt=clampf(tilt-pad.y*dt*1.4,-1.2,1.1)
 lift=clampf(lift-move.y*dt*1.2,-.2,2.6)
 c.look=Vector2.ZERO
 var focus=h.position+Vector3.UP*lift
 var out=Vector3.BACK.rotated(Vector3.RIGHT,tilt).rotated(Vector3.UP,yaw)
 var wall=h.ray(focus,focus+out*reach)
 cam.position=wall.position-out*.15 if wall else focus+out*reach
 cam.position.y=maxf(cam.position.y,.15)
 cam.look_at(focus)
 if pose>0:
  h.flying=pose==4
  h.landing=.3 if pose==5 else 0.0
  h.velocity=-h.visual.global_basis.z*(30.0 if pose==4 else 0.0)
  h.visual.animate(h,dt,pose==4,false)
  if pose in [2,3]:h.visual.power(1.0,float(pose-2))
 queue_redraw()

func spot(i):
 var w=minf(150,(size.x-60)/ACTIONS.size())
 return Rect2(size.x*.5-w*ACTIONS.size()*.5+i*w+5,size.y-70,w-10,50)

func _draw():
 for i in ACTIONS.size():
  var r=spot(i)
  draw_rect(Rect2(r.position+Vector2(3,4),r.size),Color(0,0,0,.4))
  draw_rect(r,Color("ffd23c") if i==4 else Color("fbf4e2"))
  draw_rect(r,Color("0d0f1a"),false,3)
  var t=[POSES[pose],STYLES[style]][i] if i<2 else ACTIONS[i]
  draw_string(game.moments.BODY,r.position+Vector2(0,32),t,HORIZONTAL_ALIGNMENT_CENTER,r.size.x,17,Color("0d0f1a"))

func act(i):
 game.sfx.play("click")
 match i:
  0:pose=(pose+1)%POSES.size()
  1:set_style(style+1)
  2:reach=maxf(1.1,reach-.6)
  3:reach=minf(14,reach+.6)
  4:snap()
  5:close()

func snap():
 modulate.a=0
 film.reparent(game.hud) # keep the style, lose the buttons
 await RenderingServer.frame_post_draw
 await RenderingServer.frame_post_draw
 var img=get_viewport().get_texture().get_image()
 film.reparent(self)
 modulate.a=1
 game.moments.keep(img)
 game.life.white.color.a=.8
 game.sfx.play("success")
 game.notify("Saved with your comics")

func input(e):
 if e is InputEventMouseButton and e.pressed:
  if e.button_index==MOUSE_BUTTON_WHEEL_UP:act(2)
  elif e.button_index==MOUSE_BUTTON_WHEEL_DOWN:act(3)
  elif e.button_index==MOUSE_BUTTON_LEFT:
   for i in ACTIONS.size():if spot(i).has_point(e.position):act(i)
 elif e is InputEventMouseMotion and e.button_mask&MOUSE_BUTTON_MASK_LEFT and fingers.size()<2:
  yaw-=e.relative.x*.006
  tilt=clampf(tilt-e.relative.y*.005,-1.2,1.1)
 elif e is InputEventScreenTouch:
  if e.pressed:fingers[e.index]=e.position
  else:fingers.erase(e.index)
 elif e is InputEventScreenDrag and fingers.has(e.index):
  if fingers.size()==2: # pinch
   var other=fingers.values()[1 if fingers.keys()[0]==e.index else 0]
   reach=clampf(reach*fingers[e.index].distance_to(other)/maxf(20,e.position.distance_to(other)),1.1,14)
  fingers[e.index]=e.position
 elif e.is_action_pressed("pause") or (e is InputEventJoypadButton and e.pressed and e.button_index==JOY_BUTTON_B):close()
 elif e is InputEventJoypadButton and e.pressed:
  match e.button_index:
   JOY_BUTTON_A:act(4)
   JOY_BUTTON_X:act(0)
   JOY_BUTTON_Y:act(1)
   JOY_BUTTON_LEFT_SHOULDER:act(3)
   JOY_BUTTON_RIGHT_SHOULDER:act(2)
