extends SceneTree
## Hands do what the game says they did: pick up, lift, throw, hand over, fall down, get up.
var g
var h
var b
var ev
var failed=0
func _initialize():call_deferred("run")
func check(ok,name):
 if ok:print("PASS ",name)
 else:
  failed+=1
  print("FAIL ",name)
func wait(k):
 for i in k:await physics_frame
func tap(a):
 Input.action_press(a)
 await wait(2)
 Input.action_release(a)
 await wait(1)
func put(p):
 h.position=p
 h.velocity=Vector3.ZERO
 h.reset_physics_interpolation()
func run():
 g=load("res://patrol.tscn").instantiate()
 g.profile.path="user://moves-%d.json"%Time.get_ticks_usec()
 root.add_child(g)
 await wait(20)
 g.start(0)
 g.tutorial.hide()
 h=g.hero
 b=g.block
 ev=g.city.events
 var ges=h.visual.gesture
 g.incident.info.merge({"hp":[0,0],"closed":true,"rescued":true,"reported":true},true)
 ev.cool=9999
 put(Vector3(0,.1,20))
 await wait(30)
 # Every gesture runs out by itself and leaves the body alone.
 var stuck=[]
 for k in ges.SET:
  if k=="down":continue
  ges.start(k)
  await wait(int(ges.SET[k][-1][0]*60)+4)
  if ges.kind==k:stuck.append(k)
 check(stuck.is_empty(),"every move ends (%s)"%[stuck])
 # Reach the ground.
 ges.start("pickup")
 await wait(18)
 check(h.visual.hand("R").y-h.position.y<.42,"his hand gets down to the street (%.2f)"%(h.visual.hand("R").y-h.position.y))
 await wait(50)
 # A bag waits for the hand, then rides on his back.
 ev.open("robbery")
 await wait(5)
 ev.robbery_down()
 await wait(3)
 put(ev.bag.position+Vector3(0,-.1,.9))
 h.visual.rotation.y=0
 await wait(4)
 var ground=ev.bag.position
 ev.use(h)
 await wait(6)
 check(ev.carried==ev.bag and ev.bag.position.distance_to(ground)<.05,"the bag stays put until he has it")
 await wait(16)
 check(ev.bag.position.distance_to(h.visual.hand("R"))<.12,"then it's in his hand (%.2f)"%ev.bag.position.distance_to(h.visual.hand("R")))
 await wait(50)
 check(ev.bag.position.distance_to(h.position+Vector3(0,1.25,0))<.5,"then on his back")
 ev.clear()
 ev.cool=9999
 # Lifting a car takes a moment, and so does throwing it.
 put(Vector3(5,.1,14))
 for car in b.cars:car.position.z=-30*car.lane
 await wait(6)
 await tap("use")
 var low=b.carried.position.y if b.carried else -1.0
 await wait(40)
 check(low<1.2 and b.carried and b.carried.position.y>2.5,"a car comes up off the street (%.1f then %.1f)"%[low,b.carried.position.y if b.carried else -1.0])
 h.pivot.rotation=Vector3(.1,0,0)
 Input.action_press("strike")
 await wait(3)
 var held=b.carried!=null
 Input.action_release("strike")
 await wait(12)
 check(held and b.carried==null and b.thrown!=null and b.thrown.linear_velocity.length()>15,"he winds up, then it flies")
 await wait(90)
 # Beaten: down, dark, up again.
 put(Vector3(0,.1,20))
 await wait(5)
 h.invulnerable=0
 h.hit(900)
 await wait(50)
 check(h.act.has("down") and h.visual.joint("Head").y-h.position.y<1.15,"beaten: his knees go (%.2f)"%(h.visual.joint("Head").y-h.position.y))
 h.hit(50)
 await wait(45)
 check(h.act.is_empty() and h.hp==100 and ges.kind=="rise","and he gets back up")
 await wait(80)
 check(ges.kind!="rise" and h.is_on_floor(),"and stands")
 # Change.
 var cash=g.city.data.money
 g.loot.drop(h.position+Vector3(3,0,0),5)
 await wait(150)
 check(g.city.data.money==cash+10 and g.loot.coins.is_empty(),"loose change finds its way to him (+$%d)"%(g.city.data.money-cash))
 # Digging in after a sprint.
 h.velocity=Vector3.ZERO
 put(Vector3(0,.1,25))
 await wait(5)
 var dug=0.0
 Input.action_press("forward")
 Input.action_press("boost")
 await wait(50)
 Input.action_release("forward")
 Input.action_release("boost")
 for i in 25:
  await physics_frame
  dug=maxf(dug,h.visual.skid)
 check(dug>.5,"he digs his heels in to stop")
 # Crooks: legs that go, at the speed they travel, instead of sliding around in one frozen pose.
 ev.open("ambush")
 ev.gang.wake()
 await wait(5)
 h.position=ev.gang.center+Vector3(0,.1,14)
 h.velocity=Vector3.ZERO
 var t=ev.gang.standing()[0]
 var seen={}
 var gone=0.0
 for i in 60:
  var from=t.n.position
  await physics_frame
  h.invulnerable=9
  gone+=t.n.position.distance_to(from)
  if t.n.visual.player.current_animation in ["Walk","Run"]:seen[snappedf(t.n.visual.player.current_animation_position,.05)]=true
 check(gone>.8 and seen.size()>6,"a thug's legs move when he does (%.1f m, %d poses)"%[gone,seen.size()])
 print("Move failures ",failed)
 quit(1 if failed else 0)
