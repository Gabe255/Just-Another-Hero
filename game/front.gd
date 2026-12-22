extends Control
## The drawn side of the title and pause screens: logo, torn paper, halftone, the current issue and where you stand.
## The menu rows themselves are still patrol.gd's.
const HEAD=preload("res://assets/fonts/OpenSans-ExtraBoldItalic.ttf")
const BODY=preload("res://assets/fonts/OpenSans-Semibold.ttf")
const INK=Color("0d0f1a")
const PAPER=Color("fbf4e2")
const GOLD=Color("ffd23c")
const PINK=Color("ff4f6d")
const ROOF=Vector3(12.72,25.95,17.4) # the title stands on a Loop Street ledge, downtown behind it
const MENUS=["pause","settings","assist","bind","more"]
var game
var t=0.0
var last=""
var names={}
var art # kept: a texture freed after _draw shows white

func setup(g):
 game=g
 mouse_filter=Control.MOUSE_FILTER_IGNORE
 texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS

func _process(dt):
 var on=game.page if game.page in MENUS else ("select" if game.page=="select" else "")
 visible=on!=""
 if not visible:
  last=""
  return
 size=game.screen()
 if last=="" or (last=="select")!=(on=="select"):t=0
 last=on
 t+=dt
 queue_redraw()

func issue():return clampi(int(game.city.data.story.get("issue",0))+1,1,game.campaign.issues.LAST)

func named(n):
 if n not in names:names[n]=str(game.campaign.issues.issue(n).title)
 return names[n]

func write(s,p,size,color,font=HEAD,ink=0):
 if ink:draw_string_outline(font,p,s,HORIZONTAL_ALIGNMENT_LEFT,-1,size,ink,INK)
 draw_string(font,p,s,HORIZONTAL_ALIGNMENT_LEFT,-1,size,color)

func wide(s,size,font=HEAD):return font.get_string_size(s,HORIZONTAL_ALIGNMENT_LEFT,-1,size).x

# Block letters: an ink extrusion, a keyline and the face.
func block(s,p,size,color):
 var deep=int(size*.13)
 for k in range(deep,0,-2):draw_string_outline(HEAD,p+Vector2(k,k),s,HORIZONTAL_ALIGNMENT_LEFT,-1,size,int(size*.11),INK)
 write(s,p,size,color,HEAD,int(size*.11))

func dots(from,to,rows,color):
 # Halftone that thins out from `from` to `to`.
 var step=15.0
 for i in rows:
  var f=i/float(rows)
  var x=lerpf(from,to,f)
  var r=lerpf(7.6,.5,f)
  for j in int(size.y/step)+2:draw_circle(Vector2(x,j*step+(i%2)*step*.5),r,color)

func _draw():
 var ease_in=1-pow(1-clampf(t*2.6,0,1),3)
 if last=="select":title(ease_in)
 elif last!="":pause(ease_in) # a draw queued just before the menu closed must not fall through

func title(a):
 var h=size.y
 draw_colored_polygon([Vector2(-10,-10),Vector2(lerpf(0,500,a),-10),Vector2(lerpf(0,356,a),h+10),Vector2(-10,h+10)],Color(INK,.86))
 draw_set_transform(Vector2(lerpf(-160,0,a),0))
 draw_colored_polygon([Vector2(500,-10),Vector2(511,-10),Vector2(367,h+10),Vector2(356,h+10)],PINK)
 draw_colored_polygon([Vector2(518,-10),Vector2(523,-10),Vector2(379,h+10),Vector2(374,h+10)],GOLD)
 # Masthead
 draw_set_transform(Vector2(lerpf(-420,34,a),26+(h-648)*.18),-.05)
 block("JUST",Vector2(8,84),82,PAPER)
 block("ANOTHER",Vector2(4,162),82,PAPER)
 block("HERO",Vector2(0,258),108,GOLD)
 draw_set_transform(Vector2.ZERO)
 # Which issue is on the shelf
 var n=issue()
 var card=Vector2(size.x-24,h-22)
 var line="ISSUE #%d   /   %s"%[n,named(n).to_upper()]
 var w=wide(line,17)+36
 draw_colored_polygon([Vector2(card.x-w,card.y-32),Vector2(card.x,card.y-32),Vector2(card.x-9,card.y),Vector2(card.x-w-9,card.y)],INK)
 write(line,Vector2(card.x-w+13,card.y-10),17,GOLD)

func pause(a):
 var h=size.y
 var w=size.x
 var x=lerpf(w*.9,w*.53,a)
 draw_rect(Rect2(0,0,w,h),Color(INK,.55*a))
 draw_colored_polygon([Vector2(-10,-10),Vector2(x+70,-10),Vector2(x-70,h+10),Vector2(-10,h+10)],Color("0f1630f2"))
 dots(8,x*.5,14,Color("1c2a5ccc"))
 draw_colored_polygon([Vector2(x+70,-10),Vector2(x+84,-10),Vector2(x-56,h+10),Vector2(x-70,h+10)],Color("63efff"))
 draw_colored_polygon([Vector2(x+94,-10),Vector2(x+99,-10),Vector2(x-41,h+10),Vector2(x-46,h+10)],GOLD)
 if game.page!="pause":return
 # The current issue, lying on the table, and where you stand.
 var data=game.city.data
 var n=issue()
 art=load("res://assets/ui/covers/%d_%d.jpg"%[n,game.hero.origin])
 var cw=258.0
 var ch=cw*art.get_height()/art.get_width()
 draw_set_transform(Vector2(lerpf(w+200,w*.795,a),h*.36),.07)
 draw_rect(Rect2(-cw*.5+10,-ch*.5+12,cw+16,ch+16),Color(0,0,0,.45))
 draw_rect(Rect2(-cw*.5-8,-ch*.5-8,cw+16,ch+16),PAPER)
 draw_texture_rect(art,Rect2(-cw*.5,-ch*.5,cw,ch),false)
 draw_colored_polygon([Vector2(-cw*.5-22,-ch*.5-20),Vector2(-cw*.5+112,-ch*.5-20),Vector2(-cw*.5+102,-ch*.5+16),Vector2(-cw*.5-32,-ch*.5+16)],GOLD)
 write("ISSUE #%d"%n,Vector2(-cw*.5-12,-ch*.5+7),22,INK)
 draw_set_transform(Vector2.ZERO)
 var rank="NO LIST. JUST A HERO" if game.grade.unplugged() else "#%d ON THE LIST"%game.grade.place()
 var rows=[[rank,"RANK"],[named(n),"READING"],
  ["$%d   /   Level %d"%[data.money,1+int(game.profile.data.get("xp",0))/300],"POCKET"],
  ["%d of %d cleared"%[data.hideouts.size(),game.life.CAMP.CAMPS.size()],"HIDEOUTS"],["%d of %d found"%[data.comic_pages.size(),game.extras.PAGES.size()],"LOST PAGES"]]
 for i in rows.size():
  var late=clampf(t*3-.35-i*.12,0,1)
  var y=h*.36+ch*.5+44+i*32
  var left=lerpf(w+40,w*.655,1-pow(1-late,3))
  draw_colored_polygon([Vector2(left,y-20),Vector2(left+116,y-20),Vector2(left+109,y+6),Vector2(left-7,y+6)],Color("63efff") if i else GOLD)
  write(rows[i][1],Vector2(left+7,y-2),13,INK)
  write(rows[i][0],Vector2(left+128,y),17 if i else 20,PAPER,HEAD if i==0 else BODY,5)
