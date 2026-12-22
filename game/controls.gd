extends RefCounted

var bindings = {
 "left":[KEY_A,-1],"right":[KEY_D,-1],"forward":[KEY_W,-1],"back":[KEY_S,-1],
 "jump":[KEY_SPACE,JOY_BUTTON_A],"fly":[KEY_F,JOY_BUTTON_Y],"descend":[KEY_C,JOY_BUTTON_DPAD_DOWN],
 "boost":[KEY_SHIFT,JOY_BUTTON_LEFT_STICK],"use":[KEY_E,JOY_BUTTON_DPAD_UP],
 "strike":[KEY_J,JOY_BUTTON_X],"blast":[KEY_K,JOY_BUTTON_RIGHT_SHOULDER],
 "guard":[KEY_L,JOY_BUTTON_LEFT_SHOULDER],"dash":[KEY_Q,JOY_BUTTON_B],
 "super":[KEY_R,JOY_BUTTON_RIGHT_STICK],"phone":[KEY_TAB,JOY_BUTTON_BACK],"pause":[KEY_ESCAPE,JOY_BUTTON_START]}
var pad=-1
var ps=false
var look=Vector2.ZERO
var mouse_strike=false
var touch=Vector2.ZERO
var touch_boost=false
var cfg
const GLYPHS=["A","B","X","Y","View","Home","Start","L3","R3","LB","RB","↑","↓","←","→"]
const SONY=["Cross","Circle","Square","Triangle","Share","PS","Options","L3","R3","L1","R1","↑","↓","←","→"]

func setup(settings):
 cfg=settings
 swapped=false
 for a in bindings:
  if cfg.bindings.has(a): bindings[a]=cfg.bindings[a]
  if not InputMap.has_action(a): InputMap.add_action(a)
  InputMap.action_erase_events(a)
  var k=InputEventKey.new()
  k.physical_keycode=int(bindings[a][0])
  InputMap.action_add_event(a,k)
  if bindings[a][1]>=0:
   var j=InputEventJoypadButton.new()
   j.button_index=int(bindings[a][1])
   j.device=-1
   InputMap.action_add_event(a,j)
 for a in ["left","right","forward","back","cam_l","cam_r","cam_u","cam_d"]:
  var i=["left","right","forward","back","cam_l","cam_r","cam_u","cam_d"].find(a)
  if not InputMap.has_action(a): InputMap.add_action(a)
  if i>=4:InputMap.action_erase_events(a)
  InputMap.action_set_deadzone(a,cfg.deadzone)
  var event=InputEventJoypadMotion.new()
  event.device=-1
  event.axis=int(i/2)
  event.axis_value=1 if i%2 else -1
  InputMap.action_add_event(a,event)
  if i>=4:
   # Arrow keys orbit the camera for keyboard players without a mouse.
   var key=InputEventKey.new()
   key.physical_keycode=[KEY_LEFT,KEY_RIGHT,KEY_UP,KEY_DOWN][i-4]
   InputMap.action_add_event(a,key)

func rebind(a,event):
 var slot=1 if event is InputEventJoypadButton else 0
 var code=event.button_index if slot else event.physical_keycode
 if slot and bindings[a][1]<0: return false
 for other in bindings:
  if bindings[other][slot]==code:
   bindings[other][slot]=bindings[a][slot]
   break
 bindings[a][slot]=code
 cfg.bindings=bindings.duplicate(true)
 setup(cfg)
 return true

func detect(e):
 if e is InputEventJoypadButton or (e is InputEventJoypadMotion and abs(e.axis_value)>cfg.deadzone):
  pad=e.device
  var n=Input.get_joy_name(pad).to_lower()
  ps="sony" in n or "playstation" in n or "dual" in n or "ps5" in n or "ps4" in n
 elif e is InputEventKey or e is InputEventMouseButton or e is InputEventScreenTouch: pad=-1
 if e is InputEventMouseMotion and Input.mouse_mode==Input.MOUSE_MODE_CAPTURED: look+=e.relative

# Y / Triangle talks, enters and picks up whenever there is something to use; otherwise it is flight.
var swapped=false
func use_on_fly(on):
 if on==swapped:return
 swapped=on
 var j=InputEventJoypadButton.new()
 j.button_index=int(bindings.fly[1])
 j.device=-1
 InputMap.action_erase_event("fly" if on else "use",j)
 InputMap.action_add_event("use" if on else "fly",j)
 for a in ["fly","use"]:Input.action_release(a)

func hint(a):
 var i=int(bindings["fly" if a=="use" and swapped else a][1])
 if pad>=0:
  if i<0: return "LS"
  return (SONY if ps else GLYPHS)[i] if i<GLYPHS.size() else "Btn "+str(i)
 return OS.get_keycode_string(int(bindings[a][0]))

func vibrate():
 if pad>=0: Input.start_joy_vibration(pad,cfg.rumble,cfg.rumble*0.6,0.12)
