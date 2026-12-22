extends Control
## Comic speech box for conversations: one line at a time, tap to continue, choices only when there is a real choice.
const HEAD=preload("res://assets/fonts/OpenSans-ExtraBoldItalic.ttf")
const BODY=preload("res://assets/fonts/OpenSans-Semibold.ttf")
const INK=Color("10131f")
const PAPER=Color("fffdf3")
const GOLD=Color("ffd23c")
const ICE=Color("6fe6ff")
var g
var words=Label.new()
var who=""
var note=""
var pages=[]
var at=0
var shown=0.0
var clock=0.0

func setup(game):
 g=game
 mouse_filter=MOUSE_FILTER_IGNORE
 words.mouse_filter=MOUSE_FILTER_IGNORE
 words.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
 words.add_theme_font_override("font",BODY)
 words.add_theme_font_size_override("font_size",24)
 words.add_theme_color_override("font_color",INK)
 add_child(words)
 hide()

func open():
 pages=[]
 note=""
 for line in g.dialog_lines:
  if line.begins_with("Wallet ") or line.begins_with("Bond "):note=line
  else:pages.append(line)
 if pages.is_empty():pages=[""]
 at=0
 turn()

func turn():
 shown=0
 who=g.title.text
 var line=pages[at]
 var cut=line.find(": ")
 if cut>0 and cut<20:
  who=line.left(cut).to_upper()
  line=line.substr(cut+2)
 words.text=line
 words.visible_characters=0
 words.visible=not bare() # not even for the first frame
 g.sfx.speak(who,line)

# Inside a cutscene the speaker has a balloon already: only the answers show.
func bare():return g.cutscene.playing
func last():return at>=pages.size()-1
func choosing():return last() and g.options.size()>1

func box():
 var s=g.screen()
 var w=minf(860,s.x-80)
 return Rect2(s.x/2-w/2,s.y-172,w,140)

func choice(i):
 var b=box()
 var h=minf(48,(b.position.y-56)/g.options.size())
 if bare():b.position+=Vector2(g.screen().x-34-b.end.x,g.screen().y-20-b.position.y)
 return Rect2(b.end.x-390,b.position.y-26-h*(g.options.size()-i),390,h-6)

# p is the tap point; null means a key or pad button.
func press(p=null):
 if shown<words.text.length():
  shown=words.text.length()
  return
 if not last():
  at+=1
  turn()
  return
 if g.options.size()<2:
  g.index=0
  g.choose()
  return
 if p==null:
  g.choose()
  return
 for i in g.options.size():
  if choice(i).has_point(p):
   g.index=i
   g.choose()
   return

func _process(dt):
 if not visible:return
 clock+=dt
 shown=float(words.text.length()) if bare() else minf(shown+dt*58,words.text.length())
 words.visible=not bare()
 words.visible_characters=int(shown)
 var b=box()
 words.position=b.position+Vector2(34,28)
 words.size=Vector2(b.size.x-90,b.size.y-36)
 queue_redraw()

func blob(r,color,radius):
 var st=StyleBoxFlat.new()
 st.bg_color=color
 st.border_color=INK
 st.set_border_width_all(4)
 st.set_corner_radius_all(radius)
 st.shadow_color=Color("0005")
 st.shadow_size=6
 draw_style_box(st,r)

func _draw():
 var b=box()
 if not bare():
  blob(b,PAPER,30)
  var mine=who=="YOU"
  var w=HEAD.get_string_size(who,HORIZONTAL_ALIGNMENT_LEFT,-1,20).x+36
  blob(Rect2(b.position+Vector2(26,-22),Vector2(w,38)),ICE if mine else GOLD,14)
  draw_string(HEAD,b.position+Vector2(44,5),who,HORIZONTAL_ALIGNMENT_LEFT,-1,20,INK)
 if note!="":
  var nw=HEAD.get_string_size(note,HORIZONTAL_ALIGNMENT_LEFT,-1,17).x+30
  blob(Rect2(b.end.x-nw-26,b.position.y-18,nw,34),PAPER,12)
  draw_string(HEAD,Vector2(b.end.x-nw-11,b.position.y+6),note,HORIZONTAL_ALIGNMENT_LEFT,-1,17,INK)
 if shown<words.text.length():return
 if choosing():
  for i in g.options.size():
   var r=choice(i)
   var on=i==g.index
   blob(r,GOLD if on else PAPER,16)
   var size=20
   while size>13 and BODY.get_string_size(g.options[i],HORIZONTAL_ALIGNMENT_LEFT,-1,size).x>r.size.x-40:size-=1
   draw_string(BODY,Vector2(r.position.x+22,r.get_center().y+size*.36),g.options[i],HORIZONTAL_ALIGNMENT_LEFT,r.size.x-36,size,INK)
 else:
  var p=b.end-Vector2(40,34-4*sin(clock*6))
  draw_colored_polygon(PackedVector2Array([p+Vector2(-13,-8),p+Vector2(13,-8),p+Vector2(0,9)]),INK)
