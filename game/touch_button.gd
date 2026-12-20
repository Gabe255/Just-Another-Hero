extends TouchScreenButton
## Round comic-style touch button: ink ring, accent rim, caption, pressed and highlighted states.
var radius=36.0
var accent=Color("59e9ff")
var caption=""
var lit=false
var down=false
var font

func setup(act,text,at,r,color):
 action=act
 caption=text
 position=at
 radius=r
 accent=Color(color)
 shape=CircleShape2D.new()
 shape.radius=r+6
 font=ThemeDB.fallback_font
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

func _draw():
 draw_circle(Vector2(3,4),radius,Color("05081888"))
 draw_circle(Vector2.ZERO,radius,accent.darkened(.25) if down else (Color("123060e6") if lit else Color("0c1634cc")))
 draw_arc(Vector2.ZERO,radius,0,TAU,48,Color("05081a"),5,true)
 draw_arc(Vector2.ZERO,radius-3,0,TAU,48,accent if (lit or down) else accent.darkened(.35),3 if lit else 2,true)
 if lit:draw_arc(Vector2.ZERO,radius+5,0,TAU,48,Color(accent,.45),3,true)
 var size=clampi(int(radius*.42),12,20)
 var w=font.get_string_size(caption,HORIZONTAL_ALIGNMENT_CENTER,-1,size).x
 var p=Vector2(-w/2,size*.36)
 draw_string_outline(font,p,caption,HORIZONTAL_ALIGNMENT_LEFT,-1,size,4,Color("05081a"))
 draw_string(font,p,caption,HORIZONTAL_ALIGNMENT_LEFT,-1,size,Color.WHITE)
