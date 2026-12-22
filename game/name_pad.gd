extends Control
## Type your own name with a thumb, a pad or real keys. The browser never opens a keyboard for a game canvas.
const HEAD=preload("res://assets/fonts/OpenSans-ExtraBoldItalic.ttf")
const BODY=preload("res://assets/fonts/OpenSans-Semibold.ttf")
const INK=Color("10131f")
const ROWS=[["Q","W","E","R","T","Y","U","I","O","P"],["A","S","D","F","G","H","J","K","L","'"],["Z","X","C","V","B","N","M","-","DEL"],["BACK","SPACE","DONE"]]
const LONGEST=22
var words=""
var spot=Vector2i.ZERO # x key, y row, for pads
var leaning=false
var done=Callable() # done(name), "" = changed your mind

func open(cb):
 done=cb
 words=""
 spot=Vector2i.ZERO
 show()
 queue_redraw()

func key(row,i):
 var w=430.0
 var x=i*w/10
 var wide=w/10
 if row==2 and i==8:wide*=2
 if row==3:
  x=[0.0,.3,.7][i]*w
  wide=[.3,.4,.3][i]*w
 return Rect2(x+2,84+row*62,wide-4,56)

func press(k):
 match k:
  "DEL":words=words.left(-1)
  "BACK":finish("")
  "DONE":if words.strip_edges()!="":finish(words.strip_edges())
  "SPACE":add(" ")
  _:add(k)
 queue_redraw()

func add(c):
 if words.length()>=LONGEST or (c==" " and (words=="" or words.ends_with(" "))):return
 words+=c.to_upper() if words=="" or words[-1] in [" ","-","'"] else c.to_lower()

func finish(text):
 hide()
 done.call(text)

func move(d):
 spot.y=wrapi(spot.y+d.y,0,ROWS.size())
 if d.y!=0: # the last row has three wide keys
  if spot.y==3:spot.x=clampi(spot.x/4,0,2)
  elif spot.y==(2 if d.y<0 else 0) and spot.x<3:spot.x*=4
 spot.x=wrapi(spot.x+d.x,0,ROWS[spot.y].size()) if d.x!=0 else mini(spot.x,ROWS[spot.y].size()-1)
 queue_redraw()

func input(e):
 if e is InputEventMouseButton and e.pressed and e.button_index==MOUSE_BUTTON_LEFT: # touches arrive as mouse too
  var p=e.position-global_position
  for r in ROWS.size():
   for i in ROWS[r].size():
    if key(r,i).grow(3).has_point(p):
     spot=Vector2i(i,r)
     press(ROWS[r][i])
     return
 elif e is InputEventKey and e.pressed:
  if e.keycode==KEY_ESCAPE:press("BACK")
  elif e.keycode in [KEY_ENTER,KEY_KP_ENTER]:press("DONE")
  elif e.keycode==KEY_BACKSPACE:press("DEL")
  elif e.unicode>=32 and char(e.unicode).to_upper()!=char(e.unicode).to_lower() or char(e.unicode) in [" ","-","'"]:
   add(char(e.unicode))
   queue_redraw()
 elif e is InputEventJoypadButton and e.pressed:
  match e.button_index:
   JOY_BUTTON_A:press(ROWS[spot.y][spot.x])
   JOY_BUTTON_B:press("BACK")
   JOY_BUTTON_X:press("DEL")
   JOY_BUTTON_START:press("DONE")
   JOY_BUTTON_DPAD_LEFT:move(Vector2i.LEFT)
   JOY_BUTTON_DPAD_RIGHT:move(Vector2i.RIGHT)
   JOY_BUTTON_DPAD_UP:move(Vector2i.UP)
   JOY_BUTTON_DPAD_DOWN:move(Vector2i.DOWN)
 elif e is InputEventJoypadMotion and e.axis in [JOY_AXIS_LEFT_X,JOY_AXIS_LEFT_Y]:
  if absf(e.axis_value)<.3:leaning=false
  elif absf(e.axis_value)>.65 and not leaning:
   leaning=true
   move(Vector2i(int(signf(e.axis_value)),0) if e.axis==JOY_AXIS_LEFT_X else Vector2i(0,int(signf(e.axis_value))))

func plate(r,color):
 var box=StyleBoxFlat.new()
 box.bg_color=color
 box.set_corner_radius_all(9)
 draw_style_box(box,r)

func _draw():
 plate(Rect2(0,0,430,60),Color("fbf7ea"))
 draw_string(BODY,Vector2(16,40),words+"|" if words!="" else "First and last name",HORIZONTAL_ALIGNMENT_LEFT,400,26,INK if words!="" else Color(INK,.5))
 for r in ROWS.size():
  for i in ROWS[r].size():
   var k=key(r,i)
   var on=spot==Vector2i(i,r)
   var ready=ROWS[r][i]=="DONE" and words.strip_edges()!=""
   plate(k,Color("ffd23c") if on else (Color("63ff9b") if ready else Color("26335a")))
   draw_string(HEAD,Vector2(k.position.x,k.get_center().y+8),ROWS[r][i],HORIZONTAL_ALIGNMENT_CENTER,k.size.x,22 if ROWS[r][i].length()<2 else 19,INK if on or ready else Color.WHITE)
