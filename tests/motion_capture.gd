extends SceneTree
var game
var hero
func _initialize():
 call_deferred("showcase")

func frames(n):
 for i in n:await physics_frame

func shot(tag):
 await RenderingServer.frame_post_draw
 if root.get_texture().get_image().save_png(OS.get_environment("PATROL_CAPTURE")+"/"+tag+".png")!=OK:
  quit(1)
 print("CAPTURE ",tag)

func showcase():
 if OS.get_environment("PATROL_CAPTURE").is_empty():
  quit(1)
  return
 game=load("res://patrol.tscn").instantiate()
 game.profile.path="user://capture-"+str(Time.get_ticks_usec())+".json"
 root.add_child(game)
 game.start(0)
 hero=game.hero
 await frames(14)
 Input.action_press("forward")
 await frames(14)
 await shot("run")
 Input.action_press("boost")
 await frames(19)
 await frames(2)
 await shot("electric")
 Input.action_release("boost")
 Input.action_release("forward")
 hero.reset()
 hero.position=Vector3(0,.04,-5)
 await frames(6)
 Input.action_press("blast")
 await frames(6)
 await shot("blast")
 Input.action_release("blast")
 Input.action_press("guard")
 await frames(10)
 await shot("guard")
 Input.action_release("guard")
 hero.position=Vector3(-3,0,-11.5)
 for i in 3:
  Input.action_press("strike")
  await frames([5,6,9][i])
  await shot(["jab","cross","launcher"][i])
  Input.action_release("strike")
  await frames(12)
 hero.position=Vector3(0,1.55,14)
 hero.velocity=Vector3.DOWN*14
 await frames(10)
 await shot("landing")
 game.start(1)
 await frames(6)
 Input.action_press("fly")
 await frames(3)
 Input.action_release("fly")
 Input.action_press("jump")
 await frames(28)
 await shot("hover")
 Input.action_release("jump")
 Input.action_press("forward")
 Input.action_press("boost")
 await frames(33)
 await shot("jet")
 quit()
