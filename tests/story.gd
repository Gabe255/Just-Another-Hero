extends SceneTree
## Plays every story issue start to finish, once being kind to everybody and once not. Scenes really run (fast-forwarded).
var g
var h
var ev
var failed=0
var pick=0

func _initialize():call_deferred("run")
func check(ok,name):
 if ok:print("PASS ",name)
 else:
  failed+=1
  print("FAIL ",name)
func wait(k):
 for i in k:await physics_frame
func put(p):
 h.position=p
 h.velocity=Vector3.ZERO
 h.reset_physics_interpolation()

# One frame of a very determined player.
func play(m,frame):
 h.hp=100
 match m.step.do:
  "go":put(m.aim_at()+Vector3(0,.1,0))
  "clues","fix":
   for s in m.spots:
    if not s.done:
     put(s.at+Vector3(1,.1,0))
     if frame%20==0:m.use(h)
     break
  "visit":if frame%10==0:g.city.inside.open(m.step.place,h)
  "tail":put(m.actor.position+Vector3(9,24,14))
  "chase":put(m.actor.position+Vector3(1.5,.1,0))
  "race":
   if m.load_n and not m.step.has("with"):
    if h.position.y>2:put(Vector3(0,.3,6))
    if m.ending<=0 and h.is_on_floor():m.use(h)
   elif m.faller and pick==0:
    put(m.faller.position+Vector3(.5,.1,0))
    m.use(h)
   elif m.leg<m.rings.size():put(m.rings[m.leg].position)
  "crew":
   if frame%8==0 and m.muscles and not m.muscles.standing().is_empty():m.muscles.hurt(m.muscles.standing()[0],40,Vector3.RIGHT,true)
  "carry":
   if frame%10!=0:return
   if m.load_n:put(m.step.to+Vector3(0,.1,0))
   else:
    for s in m.spots:
     if not s.done:
      put(s.n.position+Vector3(1,.1,0))
      break
   await wait(3)
   if m.step.do=="carry" and m.use_prompt(h)!="":m.use(h)
  "boss":
   put(m.events.arena.at+Vector3(m.events.arena.half.x,3,m.events.arena.half.y))
   if frame%30==0:
    m.events.untouchable=false
    if m.events.villain:m.events.damage_villain(2)

func issue(n):
 var c=g.campaign
 c.star.visible
 put(c.target()+Vector3(0,.1,0))
 h.change_outfit(false)
 await wait(3)
 if c.prompt()=="":
  check(false,"issue %d can be opened (%s %s)"%[n,c.tracking(),g.city.prompt])
  return
 c.begin()
 var seen=[]
 var stuck=0
 var last=-9
 for frame in 60000:
  if g.page=="grade":break
  if g.page=="cover":g.grade.done()
  elif g.page=="derby":g.derby.close()
  elif g.page=="cutscene":
   if frame%4==0:g.cutscene.t=g.cutscene.shots[g.cutscene.shot].len+.1 if g.cutscene.t>.05 else g.cutscene.t
  elif g.page=="city":g.dialog_cb.call(pick if pick<g.options.size() else 0,g.options[pick if pick<g.options.size() else 0])
  elif ev.active=="story" and ev.job:
   var m=ev.job
   if m.i!=last:
    last=m.i
    stuck=0
    seen.append(m.step.do)
   m.objective()
   m.marker()
   m.use_prompt(h)
   await play(m,frame)
  stuck+=1
  if stuck>4500:
   check(false,"issue %d stuck on step %d %s"%[n,last,seen])
   ev.clear()
   return
  await physics_frame
 var grade=g.grade.score
 check(g.page=="grade" and int(g.city.data.story.issue)==n,"issue %d finished: %s grade %.1f, #%d on The List"%[n,seen,grade,g.grade.place()])
 g.grade.done()
 g.grade.done()
 await wait(4)
 for i in 400:
  if g.page!="cutscene":break
  g.cutscene.t=99
  await physics_frame
 check(g.page=="" and ev.active=="" and h.bounds==Vector3.ZERO and h.visible,"issue %d hands the city back (page %s, call %s, bounds %s, seen %s, at %s)"%[n,g.page,ev.active,h.bounds,h.visible,h.position])

func run():
 g=load("res://patrol.tscn").instantiate()
 g.profile.path="user://story-%d.json"%Time.get_ticks_usec()
 root.add_child(g)
 h=g.hero
 ev=g.city.events
 for round in ([int(OS.get_environment("PICK"))] if OS.has_environment("PICK") else [0,1]):
  pick=round
  g.city.load_state({})
  g.start(round)
  g.tutorial.hide()
  g.menu("")
  g.incident.info.merge({"hp":[0,0],"closed":true,"rescued":true,"reported":true},true)
  g.campaign.first_night()
  await wait(5)
  for i in 200:
   if g.page!="cutscene":break
   g.cutscene.t=99
   await physics_frame
  check(g.page=="grade" and int(g.city.data.story.issue)==1,"the first night makes the news")
  g.grade.done()
  g.grade.done()
  ev.cool=9999
  ev.villain_cool=9999
  await wait(5)
  for n in range(2,9):
   var from=g.grade.place()
   await issue(n)
   if failed:break
   ev.cool=9999
   check(g.grade.place()<=from,"never slides down The List")
  if failed:break
  check(g.grade.place()==1,"the story ends at number one")
  var kind=round==0
  check(g.campaign.issues.friends().size()==(4 if kind else 0) or not kind and g.campaign.issues.friends().size()<2,"friends: "+str(g.campaign.issues.friends()))
  check(("Rubberband" in g.city.data.gone)==not kind,"Rubberband only leaves if you brush him off")
  var kept=JSON.parse_string(JSON.stringify(g.city.data))
  check(int(kept.story.issue)==8 and kept.grades.size()==8,"progress survives a save")
 if not failed:
  g.campaign.replay(3)
  await wait(40)
  g.grade.done()
  await wait(10)
  check(ev.active=="story" and g.campaign.current().number==3,"an old issue can be replayed")
  ev.clear()
  g.city.data.story.issue=8
  g.menu("")
  g.campaign.new_game_plus()
  check(g.campaign.open() and g.campaign.current().number==2 and g.grade.place()>=14,"New Game+ starts the climb again")
 print("Story failures ",failed)
 quit(1 if failed else 0)
