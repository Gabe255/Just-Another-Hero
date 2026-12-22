extends Node3D
## Reasons to look up: ring races through the streets and loose comic pages on the rooftops.
const RACES=[
 {"name":"LOOP SPRINT","color":"ffd24a","gold":13.0,"silver":18.0,"path":[Vector3(0,16,28),Vector3(0,20,-10),Vector3(0,26,-50),Vector3(-6,30,-78),Vector3(-34,30,-82),Vector3(-40,26,-58),Vector3(-40,22,-15),Vector3(-40,20,28),Vector3(-20,20,40),Vector3(0,18,40)]},
 {"name":"BAYVIEW DASH","color":"6fe6ff","gold":11.0,"silver":16.0,"path":[Vector3(40,16,-20),Vector3(40,18,20),Vector3(40,20,62),Vector3(56,20,80),Vector3(82,18,78),Vector3(82,16,44),Vector3(82,20,0),Vector3(82,24,-34)]}]
# Rooftops and ledges, found by dropping a line from the sky.
const PAGES=[Vector2(12.5,-22),Vector2(-16,8),Vector2(16,24),Vector2(-20,-14),Vector2(-52,-101),Vector2(20,-101),Vector2(-82,-20),Vector2(-66,30),Vector2(-110,82),Vector2(-82,113),Vector2(-28,-101),Vector2(-60,-29)]
const REACH=3.6
var game
var gates=[] # [race index, ring]
var pages={} # index -> node
var running=-1
var next=0
var clock=0.0
var ready_wait=0.0
var trail=[]
var timer

func setup(g):
 game=g
 for i in RACES.size():gates.append(hoop(RACES[i].path[0],RACES[i].path[1],RACES[i].color,2.6))
 timer=game.label(game.hud_layer,Vector2(476,70),30,"fff4d0")
 timer.custom_minimum_size.x=200
 timer.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
 timer.add_theme_constant_override("outline_size",10)
 timer.add_theme_color_override("font_outline_color",Color("101018"))
 timer.hide()

func hoop(at,toward,color,size):
 var n=MeshInstance3D.new()
 n.mesh=TorusMesh.new()
 n.mesh.inner_radius=size*.9
 n.mesh.outer_radius=size
 n.mesh.rings=36
 n.mesh.ring_segments=6
 n.material_override=StandardMaterial3D.new()
 n.material_override.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
 n.material_override.albedo_color=Color(color)
 add_child(n)
 n.position=at
 var way=(toward-at).normalized()
 n.basis=Basis(Quaternion(Vector3.UP,way))
 return n

func found():return game.city.data.get_or_add("comic_pages",[])

func place_pages():
 var owned=found()
 for i in PAGES.size():
  if pages.has(i) or i in owned or float(i) in owned:continue
  var p=PAGES[i]
  var floor_hit=game.hero.ray(Vector3(p.x,150,p.y),Vector3(p.x,-1,p.y))
  if floor_hit.is_empty():continue
  var n=Node3D.new()
  add_child(n)
  n.position=floor_hit.position+Vector3.UP*1.3
  var sheet=game.block.box(n,Vector3.ZERO,Vector3(.62,.86,.03),"fffaf0")
  sheet.material_override.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
  for q in [[-.13,.2,.28,.34,"49b6ff"],[.16,.2,.22,.34,"ffd24a"],[0,-.2,.52,.34,"ff5a6a"]]:
   for s in [-1,1]:
    var panel=game.block.box(n,Vector3(q[0]*s,q[1],.02*s),Vector3(q[2],q[3],.01),q[4])
    panel.material_override.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
  var glow=hoop(n.position,n.position+Vector3.UP,"ffd24a",.75)
  glow.reparent(n)
  pages[i]=n

func reset():
 for n in pages.values():n.queue_free()
 pages.clear()
 stop()
 ready_wait=.5

func stop():
 running=-1
 for n in trail:n.queue_free()
 trail.clear()
 timer.hide()

func start(i):
 running=i
 next=1
 clock=0
 var path=RACES[i].path
 for k in range(1,path.size()):
  trail.append(hoop(path[k],path[k]+(path[k]-path[k-1]),RACES[i].color,REACH))
 light()
 game.sfx.play("success")
 game.notify(RACES[i].name+"!  Fly through the rings.  Gold: %.0f seconds"%RACES[i].gold)

func light():
 for k in trail.size():
  trail[k].visible=k+1>=next
  trail[k].material_override.albedo_color=Color("ffffff") if k+1==next else Color(RACES[running].color).darkened(.35)

func tick(dt):
 var h=game.hero
 if ready_wait>0:
  ready_wait-=dt
  if ready_wait<=0:place_pages()
  return
 var open=game.incident.info.closed and game.city.events.active=="" and game.city.inside.place=="" and not h.civilian
 var body=h.position+Vector3.UP
 for i in gates.size():
  gates[i].visible=open and running<0
  gates[i].rotate_object_local(Vector3.UP,dt)
  if gates[i].visible and body.distance_to(gates[i].position)<2.7:start(i)
 for i in pages.keys():
  var n=pages[i]
  n.rotation.y+=dt*1.6
  if body.distance_to(n.position)<1.9:take(i)
 if running<0:return
 clock+=dt
 var race=RACES[running]
 timer.show()
 timer.text="%.1f    %d/%d"%[clock,next-1,race.path.size()-1]
 if body.distance_to(race.path[next])<REACH+.5:
  next+=1
  game.sfx.play("combo",1.0+next*.07)
  h.controls.vibrate()
  if next>=race.path.size():
   win(race)
   return
  light()
 # Missing it badly, a real emergency or suiting down all end the run.
 if clock>45 or not open or h.position.distance_to(race.path[next])>120:
  stop()
  game.notify("Race over. The ring will be there when you want another go.")

func win(race):
 var medal="GOLD" if clock<=race.gold else ("SILVER" if clock<=race.silver else "BRONZE")
 var best=game.city.data.get_or_add("races",{})
 var old=float(best.get(race.name,999.0))
 var record=clock<old
 if record:best[race.name]=snappedf(clock,.01)
 var pay={"GOLD":40,"SILVER":20,"BRONZE":10}[medal] if record else 0
 game.city.data.money+=pay
 var time_taken=clock
 stop()
 game.sfx.play("success",1.2)
 game.notify("%s   %.1f seconds%s"%[medal,time_taken,"   NEW BEST  +$%d"%pay if record else "   Best: %.1f"%old])
 game.save()

func take(i):
 game.hero.visual.grab(game.hero)
 var owned=found()
 owned.append(i)
 pages[i].queue_free()
 pages.erase(i)
 game.sfx.play("success",1.35)
 game.city.data.money+=15
 game.notify("Comic page %d of %d   +$15"%[owned.size(),PAGES.size()] if owned.size()<PAGES.size() else "ISSUE #1 COMPLETE! Jordan wants to frame it.   +$150")
 if owned.size()==PAGES.size():game.city.data.money+=135
 game.save()
