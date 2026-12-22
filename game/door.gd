extends Node3D
## Walk through a door instead of blinking: leaves swing, the hero steps in, a comic page turns, they step out the other side.
const WALK=.62
const TURN=.16
const OUT=.5
const PACE=2.7
var game
var swap:Callable
var way=Vector3.ZERO
var time=0.0
var swapped=false
var leaves=[]
var cam=Camera3D.new()
var layer=CanvasLayer.new()
var ink=Polygon2D.new()
var paper=Polygon2D.new()

func setup(g):
 game=g
 add_child(cam)
 cam.fov=52
 layer.layer=60
 add_child(layer)
 ink.color=Color("0b0d16")
 paper.color=Color("ffd84a")
 layer.add_child(ink)
 layer.add_child(paper)
 layer.hide()

# heading is the way the hero walks first; change swaps the world while the page covers the screen.
func begin(heading:Vector3,change:Callable):
 way=heading
 swap=change
 time=0.0
 swapped=false
 game.page="door"
 game.finger=null
 game.camera_finger=null
 game.controls.touch=Vector2.ZERO
 game.touch_ui.hide()
 game.hud_layer.hide()

func hang(at:Vector3,out:Vector3):
 clear()
 position=at
 rotation.y=atan2(out.x,out.z)
 var glow=game.block.box(self,Vector3(0,1.25,.05),Vector3(1.7,2.5,.04),"ffdf9e")
 glow.material_override.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
 leaves=[glow]
 for s in [-1,1]:
  var hinge=Node3D.new()
  add_child(hinge)
  hinge.position=Vector3(s*.86,1.25,.1)
  game.block.box(hinge,Vector3(-s*.42,0,0),Vector3(.84,2.5,.07),"232a44")
  game.block.box(hinge,Vector3(-s*.42,.25,0),Vector3(.56,1.5,.09),"8fc3e6")
  game.block.box(hinge,Vector3(-s*.74,-.1,.08),Vector3(.05,.5,.06),"ffcf5e")
  hinge.set_meta("side",s)
  leaves.append(hinge)

func swing(k):
 for n in leaves:
  if n.has_meta("side"):n.rotation.y=-float(n.get_meta("side"))*1.75*smoothstep(0,1,k)

func clear():
 for n in leaves:n.queue_free()
 leaves.clear()

func shut():
 clear()
 game.hud_layer.visible=game.page in ["","door"] # never over a scene that just started
 layer.hide()

func tick(dt):
 time+=dt
 var h=game.hero
 var inside=game.city.inside
 if not swapped:
  swing(time/.4)
  if time>.18 or leaves.is_empty():walk(dt)
  page_turn((time-WALK)/TURN)
  if time>=WALK+TURN:
   var from=inside.place
   swapped=true
   swap.call()
   if game.page!="door": # the change opened something else
    shut()
    return
   time=0
   if inside.place!="":
    clear()
    way=Vector3(0,0,-1)
    h.position=inside.entry()+Vector3(0,0,1.0)
   elif from!="":
    var door=inside.door_point(from)
    way=Vector3(-signf(door.x),0,0)
    hang(door-way*.28,way)
    swing(1)
    h.position=door-way*.35+Vector3.UP*.05
   h.reset_physics_interpolation()
   frame()
 else:
  if time<OUT:walk(dt)
  swing(1-time/OUT)
  page_turn(1+time/.24)
  if time>=OUT+.12:
   shut()
   h.velocity=Vector3.ZERO
   h.camera.make_current()
   game.menu("")

func walk(dt):
 var h=game.hero
 h.velocity=way*PACE
 h.state="Run"
 h.position+=h.velocity*dt
 h.visual.rotation.y=lerp_angle(h.visual.rotation.y,atan2(-way.x,-way.z),1-exp(-dt*18))
 h.visual.animate(h,dt,false,false)

# Street side gets its own angle so the doorway is in view; indoors the normal camera follows.
func frame():
 if leaves.is_empty():
  game.hero.camera.make_current()
  return
 cam.position=Vector3(2.3,1.9,5.0)
 cam.look_at(global_position+Vector3.UP*1.25)
 cam.make_current()

func page_turn(k):
 layer.visible=k>0 and k<2
 if not layer.visible:return
 var s=game.screen()
 var slant=s.y*.24
 var a=-slant-60 if k<=1 else lerpf(-slant-60,s.x+slant+60,k-1)
 var b=lerpf(-slant-60,s.x+slant+60,minf(k,1))
 ink.polygon=PackedVector2Array([Vector2(a-14,0),Vector2(b+14,0),Vector2(b+14-slant,s.y),Vector2(a-14-slant,s.y)])
 paper.polygon=PackedVector2Array([Vector2(a,0),Vector2(b,0),Vector2(b-slant,s.y),Vector2(a-slant,s.y)])
