extends Node3D
## The climb up The List: which issue is next, where it starts, checkpoints, choices and the grade at the end.
const HALL=preload("res://hall.gd")
var game
var issues=preload("res://issues.gd").new()
var book={} # this issue's checkpoint and score sheet, saved with the city
var flags={}
var star
var hall
var spin=0.0
var hint=0.0

func setup(g):
 game=g
 issues.setup(g)
 star=Node3D.new()
 add_child(star)
 var pole=MeshInstance3D.new()
 star.add_child(pole)
 pole.mesh=CylinderMesh.new()
 pole.mesh.top_radius=1.5
 pole.mesh.bottom_radius=1.5
 pole.mesh.height=14
 pole.mesh.cap_top=false
 pole.mesh.cap_bottom=false
 pole.position.y=7
 var m=StandardMaterial3D.new()
 m.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
 m.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
 m.cull_mode=BaseMaterial3D.CULL_DISABLED
 m.albedo_color=Color(1,.82,.23,.2)
 pole.material_override=m
 for k in 2:
  var bar=g.block.box(star,Vector3(0,2.1,0),Vector3(.95,1.3,.09),"fbf4e2" if k==0 else "ffd23c")
  bar.position.z=.06*(k*2-1)
  bar.material_override=g.smash.paint("fbf4e2" if k==0 else "ffd23c",true)
 star.hide()

# The city's saved story is the only truth; these point into it.
func load_book():
 var s=game.city.data.story
 book=s.get_or_add("book",{})
 flags=s.get_or_add("flags",{})

func finished():return int(game.city.data.story.get("issue",0))
func current():return issues.issue(finished()+1)
func open():return finished()>=1 and finished()<issues.LAST
func tracking():return open() and game.city.events.active=="" and game.city.inside.place=="" and game.incident and game.incident.info.closed and not game.story.busy() and not game.story.tracking()
func target():return current().at
func objective():return "ISSUE #%d   /   %s"%[current().number,current().hook]
func prompt():
 if not tracking() or game.hero.carrying or game.hero.position.distance_to(target())>3.4:return ""
 return "Open issue #%d   /   %s"%[current().number,current().title]

func begin():
 if prompt()=="":return false
 cover(func():
  game.menu("")
  game.city.events.open("story"))
 return true

func with_cover(info):
 var shown=info.duplicate()
 var file="res://assets/ui/covers/%d_%d.jpg"%[info.number,game.hero.origin]
 if ResourceLoader.exists(file):shown.cover=load(file)
 return shown

# Fresh issues show their cover first; coming back to a checkpoint goes straight in.
func cover(then):
 if int(book.get("step",0))>0:
  then.call()
  return
 game.menu("cover")
 game.panel.hide()
 game.hud_layer.hide()
 game.grade.cover(with_cover(current()),then)

func checkpoint():
 var step=current().steps[int(book.step)]
 stage(step.get("hall",false))
 game.save()

func stage(on):
 var h=game.hero
 if on and hall==null:
  hall=HALL.new()
  add_child(hall)
  hall.build(game)
  game.city.street(false)
  game.city.events.visible=true
  h.bounds=HALL.AT
  h.position=HALL.AT+Vector3(0,.05,22)
  h.velocity=Vector3.ZERO
  h.pivot.rotation=Vector3(-.12,0,0)
  h.reset_physics_interpolation()
 elif not on and hall!=null:
  hall.queue_free()
  hall=null
  h.bounds=Vector3.ZERO
  h.position=Vector3(77,.1,-78)
  h.velocity=Vector3.ZERO
  h.reset_physics_interpolation()
  game.city.street(true)

func tick(dt):
 star.visible=tracking()
 if star.visible:
  spin+=dt
  star.position=target()
  star.get_child(1).rotation.y=spin
  star.get_child(2).rotation.y=spin
 if hall:hall.tick(dt)

# Last page turned: grade it, move up The List, then whatever the issue left hanging.
func complete():
 var info=current()
 var goals=info.goals.map(func(g):return [g[0],bool(g[1].call(self))])
 stage(false)
 game.city.events.clear()
 game.city.events.cool=30.0
 game.city.events.last_kind="story"
 game.city.events.last_result="success"
 var replay=int(book.get("replay",0))
 game.city.data.story["issue"]=maxi(finished()+1,replay)
 book.clear()
 game.city.data.money+=200
 game.gain_xp(300)
 page(info,goals,func():
  game.menu("")
  if game.city.data.story.issue>=issues.LAST:issues.credits()
  else:
   game.subtitle("Jordan",info.get("tease","Next issue's on your map. Gold marker."),5.0,3)
  game.save())

func page(info,goals,then):
 var shown=with_cover(info)
 game.menu("grade")
 game.panel.hide()
 game.hud_layer.hide()
 game.grade.issue_over(shown,goals,then)

# The first night ends on the news.
func first_night():
 load_book()
 if finished()>=1:
  game.menu("done")
  return
 var hurt=game.hero.hp<70
 var goals=[["Freed the courier",true],["Called it in",game.incident.info.reported],["Still standing",not hurt]]
 var close=func():
  game.city.data.story["issue"]=1
  page(issues.issue(1),goals,func():
   game.menu("")
   game.subtitle("Jordan","Gold marker on your map. That's Gold Standard's press day. We are GOING.",5.5,3)
   game.save())
 if game.testing:
  game.city.data.story["issue"]=1
  game.menu("done")
  return
 game.cutscene.roll(issues.news(),close)

func journal():
 var n=finished()
 var lines=["The List: #%d of 20     %d fans"%[game.grade.place(),int(game.city.data.fans)]]
 var opts=[]
 if open():
  lines.append("Issue #%d: %s"%[current().number,current().title])
  lines.append(current().hook)
  opts.append("Show me where")
 elif n>=issues.LAST:lines.append("Story complete. The city still needs you.")
 for k in range(2,mini(n,issues.LAST)+1):opts.append("Replay #%d  %s   /   %s"%[k,issues.issue(k).title,"%.1f"%float(game.city.data.grades.get(str(k),0.0))])
 if n>=issues.LAST:opts.append("New Game+")
 opts.append("The ink mystery")
 opts.append("Back to CityWatch")
 game.dialog("STORY JOURNAL",lines,opts,func(_i,a):
  if a.begins_with("Replay"):replay(int(a.get_slice("#",1).get_slice(" ",0)))
  elif a=="New Game+":new_game_plus()
  elif a=="The ink mystery":game.story.journal()
  elif a=="Show me where":
   game.menu("")
   game.notify(current().hook)
  else:game.menu("phone"))

func replay(n):
 var real=finished()
 game.city.data.story["issue"]=n-1
 book.clear()
 book["replay"]=real
 game.menu("")
 cover(func():
  game.menu("")
  game.city.events.open("story"))

# Keep the powers, suits, money and comics. The city forgets, the villains don't.
func new_game_plus():
 var d=game.city.data
 var learned=d.learned.duplicate()
 d.story.merge({"issue":1,"plus":int(d.story.get("plus",0))+1,"book":{},"flags":{}},true)
 d.learned=learned
 d.gone=[]
 d.fans=0
 load_book()
 game.profile.data["difficulty"]=2
 game.menu("")
 game.notify("NEW GAME PLUS   /   Back to twenty out of twenty. They remember your moves.")
 game.save()
