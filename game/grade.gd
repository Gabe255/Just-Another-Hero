extends Control
## Every job ends like a comic at the grading desk: goals check off, then the condition grade slams down.
## Grades win fans, fans move you up The List. Street calls get a small card, story issues get the whole page.
const HEAD=preload("res://assets/fonts/OpenSans-ExtraBoldItalic.ttf")
const BODY=preload("res://assets/fonts/OpenSans-Semibold.ttf")
const INK=Color("0d0f1a")
const PAPER=Color("fbf4e2")
const GOLD=Color("ffd23c")
const GREEN=Color("2fae5d")
const STEPS=[10.0,9.9,9.8,9.6,9.4,9.2,9.0,8.5,8.0,7.5,7.0,6.5,6.0,5.5,5.0,4.5,4.0]
const FAMOUS=["Daybreak","Gold Standard","Astra","Overkill","Flashpoint","Frostbite","Echo","Rubberband","The Good Umbrella","Hall Monitor","Signal Boost","Night Librarian","Captain Crosswalk","Sir Duke (a goose)","The Valet","Wet Floor","Local Legend","Kevin","Dave's Cousin"]
const FANS=[200,500,900,1400,2000,2800,3700,4800,6000,7500,9000,11000,13500,16000,19000,22500,26000,30000,35000]
# How far fans alone can carry you after each finished issue: [worst place, best place].
const WINDOW=[[20,20],[20,14],[18,12],[15,9],[12,7],[10,5],[7,3],[4,2],[1,1]]
const STAMP=1.35
var game
var kind="" # "", call, issue
var t=0.0
var title=""
var goals=[]
var score=10.0
var gained=0
var was=20
var now=20
var issue={}
var best=0.0
var after=Callable()
var said=0

func setup(g):
 game=g
 set_anchors_and_offsets_preset(PRESET_FULL_RECT)
 mouse_filter=MOUSE_FILTER_IGNORE
 hide()

static func rate(x):
 for s in STEPS:if x>=s-.051:return s
 return 4.0

static func word(s):
 return "MINT" if s>=9.9 else ("NEAR MINT" if s>=9.2 else ("VERY FINE" if s>=8 else ("FINE" if s>=6 else ("GOOD" if s>=5 else "WELL LOVED"))))

static func tone(s):
 return Color("ffd23c") if s>=9.2 else (Color("6fe6ff") if s>=8 else (Color("8fd77a") if s>=6 else Color("d8c3a0")))

func place():
 var d=game.city.data
 var climbed=20
 for f in FANS:if int(d.fans)>=f:climbed-=1
 var w=WINDOW[clampi(int(d.story.get("issue",0)),0,WINDOW.size()-1)]
 return clampi(climbed,w[1],w[0])

# The List around you, top to bottom: [place, name, is it you].
func ladder(at,span=2):
 var names=FAMOUS.filter(func(n):return n not in game.city.data.gone)
 names.insert(mini(at-1,names.size()),"You")
 var rows=[]
 for i in range(maxi(0,at-1-span),mini(names.size(),at+span)):rows.append([i+1,names[i],names[i]=="You"])
 return rows

# The good ending: nobody is ranked any more.
func unplugged():return game.city.data.story.get("flags",{}).get("ending","")=="unplugged"

func earn(fans):
 was=place()
 gained=fans
 game.city.data.fans=int(game.city.data.fans)+fans
 now=place()

func call_over(headline,seconds,reported,lost):
 kind="call"
 title=headline
 goals=[["Fast work",seconds<75],["Barely a scratch",lost<=20],["Called it in",reported]]
 score=rate(10.0-clampf((seconds-75)/75.0,0,1)*2.2-clampf((lost-20)/60.0,0,1)*2.4-(0.0 if reported else .6))
 earn(roundi(score*score*3.2))
 start()

func issue_over(info,list,then):
 kind="issue"
 issue=info
 title=info.title
 goals=list
 var hit=0
 for g in list:hit+=int(g[1])
 score=rate(lerpf(6.0,10.0,float(hit)/maxf(1,list.size())))
 var d=game.city.data
 best=float(d.get_or_add("grades",{}).get(str(int(info.number)),0.0))
 earn(roundi(maxf(0,score*score-best*best)*24))
 d.grades[str(int(info.number))]=maxf(best,score)
 after=then
 start()

# An issue opens with its cover, the way you would pick it off the rack.
func cover(info,then):
 kind="cover"
 issue=info
 title=info.title
 goals=info.goals
 after=then
 start()
 game.sfx.play("page",.9)

func start():
 t=0
 said=0
 show()

func done():
 if kind=="cover" and t<.5:return
 if kind=="issue" and t<STAMP+1.0:
  t=maxf(t,STAMP+1.0)
  return
 var then=after
 after=Callable()
 kind=""
 hide()
 if then.is_valid():then.call()

func _process(dt):
 if kind=="":return
 if kind=="call" and game.page!="":
  hide()
  return
 show()
 t+=minf(dt,.05)
 if kind=="cover":
  if t-minf(dt,.05)<.34 and t>=.34:game.sfx.play("boom",1.1,-6)
  if t>4.6:done()
  queue_redraw()
  return
 var ticks=goals.size()
 while said<ticks and t>.45+said*.22:
  if goals[said][1]:game.sfx.play("land",1.5+said*.18,-8)
  said+=1
 if said==ticks and t>=STAMP:
  said+=1
  game.sfx.play("boom",1.25,-5)
  game.sfx.play("success",1.0 if score>=9.2 else .85)
  if kind=="call":game.hero.shake=maxf(game.hero.shake,.22)
 if kind=="call" and t>5.2:done()
 queue_redraw()

func text(p,s,size,color,font=BODY,align=HORIZONTAL_ALIGNMENT_LEFT,width=-1.0):
 draw_string(font,p,s,align,width,size,color)

func poly(points,color):draw_colored_polygon(PackedVector2Array(points),color)

# The grade itself: huge for an instant, then it lands.
func stamp(at,size):
 if t<STAMP-.14:return
 var k=clampf((t-STAMP+.14)/.14,0,1)
 var wobble=sin(t*60)*maxf(0,.05-(t-STAMP)*.12) if t>STAMP else 0.0
 draw_set_transform(at,-.07+wobble,Vector2.ONE*lerpf(3.2,1.0,k*k)*size)
 var c=tone(score)
 c.a=k
 var ink=Color(INK,k)
 for r in [[Vector2(-64,-52),Vector2(128,104),ink],[Vector2(-59,-47),Vector2(118,94),c]]:
  poly([r[0],r[0]+Vector2(r[1].x,0),r[0]+r[1],r[0]+Vector2(0,r[1].y)],r[2])
 text(Vector2(-60,14),"10" if score>=10 else "%.1f"%score,56,ink,HEAD,HORIZONTAL_ALIGNMENT_CENTER,120)
 text(Vector2(-60,38),word(score),17 if word(score).length()<9 else 15,ink,HEAD,HORIZONTAL_ALIGNMENT_CENTER,120)
 draw_set_transform(Vector2.ZERO)

func tick_box(p,on,shown,size=22.0):
 draw_rect(Rect2(p,Vector2.ONE*size),INK)
 draw_rect(Rect2(p+Vector2.ONE*2.5,Vector2.ONE*(size-5)),Color("fffdf6"))
 if shown and on:
  draw_polyline([p+Vector2(size*.2,size*.52),p+Vector2(size*.44,size*.78),p+Vector2(size*.95,size*.02)],GREEN,size*.2)
 elif shown:draw_line(p+Vector2(size*.28,size*.5),p+Vector2(size*.72,size*.5),Color("a59c88"),size*.14)

func _draw():
 if kind=="call":draw_call()
 elif kind=="issue":draw_issue()
 elif kind=="cover":draw_cover()

func draw_cover():
 var s=size
 var c=Color(issue.get("color","3a56c8"))
 var out=clampf((t-4.25)/.35,0,1)
 draw_rect(Rect2(Vector2.ZERO,s),INK)
 # Speed lines behind the book.
 for k in 26:
  var a=k*TAU/26+t*.05
  var far=s.length()
  poly([s*.5,s*.5+Vector2.from_angle(a)*far,s*.5+Vector2.from_angle(a+.11)*far],Color(c,.34))
 for y in 10:
  for x in 46:draw_circle(Vector2(x*28+(y%2)*14,s.y-8-y*20),lerpf(9,1,y/10.0),Color(c.lightened(.35),.28))
 var slam=clampf(t/.34,0,1)
 var h=minf(s.y*.9,640.0)
 var w=h*344.0/470.0
 var mid=Vector2(s.x*.5-w*.5-30-out*s.x*.6,s.y*.5)
 var hit=maxf(0,.12-(t-.34)*.3) if t>.34 else 0.0
 draw_set_transform(mid+Vector2(sin(t*90),cos(t*77))*hit*60,-.05+(1-slam)*.5,Vector2.ONE*lerpf(2.6,1.0,slam*slam))
 var r=Rect2(-w/2,-h/2,w,h)
 draw_rect(Rect2(r.position+Vector2(12,14),r.size),Color(INK,.6))
 draw_rect(r.grow(6),PAPER)
 if issue.get("cover"):draw_texture_rect(issue.cover,r,false)
 else:draw_rect(r,c)
 draw_set_transform(Vector2.ZERO)
 var k=1.0-pow(1.0-clampf((t-.45)/.35,0,1),3)
 var o=Vector2(lerpf(s.x+40,s.x*.5+10,k)+out*s.x,s.y*.5-150)
 poly([o+Vector2(0,-8),o+Vector2(210,-14),o+Vector2(204,30),o+Vector2(4,34)],GOLD)
 text(o+Vector2(16,22),"ISSUE #%d"%int(issue.number),28,INK,HEAD)
 var room=s.x-o.x-24
 var big=54
 while big>30 and HEAD.get_string_size(title.to_upper(),HORIZONTAL_ALIGNMENT_LEFT,-1,big).x>room:big-=2
 draw_string_outline(HEAD,o+Vector2(0,92),title.to_upper(),HORIZONTAL_ALIGNMENT_LEFT,-1,big,12,INK)
 text(o+Vector2(0,92),title.to_upper(),big,PAPER,HEAD)
 for i in goals.size():
  var on=clampf((t-.95-i*.16)/.2,0,1)
  if on<=0:continue
  var y=126+i*40
  tick_box(o+Vector2((1-on)*60,y),false,false,24)
  text(o+Vector2(38+(1-on)*60,y+20),goals[i][0],21,Color(PAPER,on))

func draw_call():
 var out=clampf((5.2-t)/.35,0,1)
 var slide=1.0-pow(1.0-clampf(t/.3,0,1),3)
 var o=Vector2(size.x*.5-170,lerpf(-190,84,slide*out))
 if t>STAMP:o+=Vector2(sin(t*90),cos(t*70))*maxf(0,5-(t-STAMP)*22)
 poly([o+Vector2(6,8),o+Vector2(506,2),o+Vector2(498,146),o+Vector2(0,152)],Color(INK,.45))
 poly([o+Vector2(-4,-4),o+Vector2(506,-10),o+Vector2(498,142),o+Vector2(2,148)],INK)
 poly([o+Vector2(1,1),o+Vector2(500,-4),o+Vector2(493,137),o+Vector2(6,143)],PAPER)
 poly([o+Vector2(1,1),o+Vector2(500,-4),o+Vector2(499,36),o+Vector2(3,41)],INK)
 text(o+Vector2(18,31),title,26,GOLD,HEAD,HORIZONTAL_ALIGNMENT_LEFT,460)
 for i in goals.size():
  var on=t>.45+i*.22
  tick_box(o+Vector2(20,54+i*29),goals[i][1],on)
  text(o+Vector2(52,72+i*29),goals[i][0],20,INK if goals[i][1] or not on else Color("8d8574"))
 if t>STAMP+.25:
  text(o+Vector2(232,82),"+%d fans"%gained,20,INK,HEAD)
  text(o+Vector2(232,110),"%d fans"%int(game.city.data.fans) if unplugged() else "The List: #%d"%now if now==was else "UP TO #%d!"%now,18 if now==was else 22,INK if now==was else Color("d2342f"),HEAD)
 stamp(o+Vector2(420,86),.88)

func draw_issue():
 var s=size
 var veil=clampf(t/.25,0,1)
 draw_rect(Rect2(Vector2.ZERO,s),Color(INK,.93*veil))
 var o=Vector2(s.x*.5-520,s.y*.5-290)
 # Print dots fading down the page.
 for y in 9:
  for x in 40:draw_circle(Vector2(x*32+(y%2)*16-20,s.y-12-y*22),lerpf(9,1,y/9.0),Color(tone(score),.09*veil))
 # The issue in its slab.
 var drop=1.0-pow(1.0-clampf(t/.4,0,1),3)
 var c=o+Vector2(20,lerpf(-640,0,drop))
 if t>STAMP:c+=Vector2(sin(t*80),cos(t*64))*maxf(0,9-(t-STAMP)*36)
 var slab=Rect2(c,Vector2(372,580))
 draw_rect(slab.grow(4),INK)
 draw_rect(slab,Color("dfe9f2"))
 draw_rect(Rect2(c+Vector2(8,8),Vector2(356,78)),Color("2f62d8"))
 text(c+Vector2(22,40),"JUST ANOTHER HERO",22,PAPER,HEAD)
 text(c+Vector2(22,68),"Issue #%d   Westbrook Edition"%int(issue.number),16,Color("cfe0ff"))
 var art=Rect2(c+Vector2(14,96),Vector2(344,470))
 draw_rect(art.grow(3),INK)
 if issue.get("cover"):draw_texture_rect(issue.cover,art,false)
 else:draw_rect(art,Color(issue.get("color","3a56c8")))
 poly([c+Vector2(300,96),c+Vector2(358,96),c+Vector2(200,566),c+Vector2(142,566)],Color(1,1,1,.07)) # shine on the plastic
 # The write-up.
 var r=o+Vector2(430,0)
 text(r+Vector2(0,34),"ISSUE #%d COMPLETE"%int(issue.number),20,Color("a9b6d8"),HEAD)
 text(r+Vector2(0,82),title,46 if title.length()<20 else 38,GOLD,HEAD,HORIZONTAL_ALIGNMENT_LEFT,620)
 for i in goals.size():
  var on=t>.45+i*.22
  var y=112+i*42
  tick_box(r+Vector2(0,y),goals[i][1],on,28)
  text(r+Vector2(42,y+23),goals[i][0],23,PAPER if goals[i][1] or not on else Color("7f88a3"))
 if t>STAMP+.3:
  var k=clampf((t-STAMP-.3)/.7,0,1)
  var y=112+goals.size()*42+26
  text(r+Vector2(0,y+22),"+%d fans"%roundi(gained*k),30,PAPER,HEAD)
  if gained==0:text(r+Vector2(150,y+22),"Beat your best to win more",18,Color("a9b6d8"))
  # The List: your card climbs past the people you just passed.
  var at=lerpf(was,now,smoothstep(.2,1.0,k))
  text(r+Vector2(0,y+66),"THE LIST",20,Color("a9b6d8"),HEAD)
  if unplugged():text(r+Vector2(0,y+118),"Switched off. For good.",30,GOLD,HEAD)
  var rows=ladder(now) if not unplugged() else []
  for i in rows.size():
   var line=y+82+i*37
   var you=rows[i][2]
   draw_rect(Rect2(r+Vector2(0,line),Vector2(420,32)),GOLD if you else Color("20263c"))
   text(r+Vector2(12,line+24),"#%d"%rows[i][0],20,INK if you else Color("8fa0cc"),HEAD)
   text(r+Vector2(76,line+24),"Just Another Hero" if you else rows[i][1],20,INK if you else PAPER,HEAD if you else BODY)
   if you and now<was:text(r+Vector2(300,line+24),"up %d"%(roundi(was-at)),18,INK,HEAD,HORIZONTAL_ALIGNMENT_RIGHT,108)
  if t>STAMP+1.0 and fmod(t,1.4)<1.0:text(Vector2(0,s.y-18),game.controls.hint("jump")+"   Turn the page" if game.controls.pad>=0 or not game.touch_ui.visible else "Tap to turn the page",18,Color("cfd8f0"),BODY,HORIZONTAL_ALIGNMENT_CENTER,s.x)
 stamp(c+Vector2(318,64),1.12)
