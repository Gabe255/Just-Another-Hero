extends CanvasLayer
## First-run coaching: move, look, strike, fly. Shown once per profile; each step clears when the player does it.
var game
var step=0
var moved=0.0
var looked=0.0
var last_pos=Vector3.ZERO
var last_yaw=0.0
var hold=0.0
var box=PanelContainer.new()
var label=Label.new()
var count=Label.new()

func steps():
 var touch=not game.touch_buttons.is_empty()
 var move=["Drag your LEFT thumb to move" if touch else "Move with W A S D","",func():return moved>2.5]
 var look=["Drag the RIGHT side of the screen to look around" if touch else "Move the mouse to look around","",func():return looked>.9]
 if game.hero.civilian:return [move,look]
 return [move,["Tap STRIKE to punch. Tap it again to chain a combo" if touch else "Click or press J to punch. Keep pressing to chain a combo","strike",func():return game.hero.combat.move!=""],
  look,["Tap FLY to take off" if touch else "Press F to fly","fly",func():return game.hero.flying]]

func setup(owner_game):
 game=owner_game
 layer=6
 add_child(box)
 var style=StyleBoxFlat.new()
 style.bg_color=Color("091427e6")
 style.border_color=Color("59e9ff")
 style.set_border_width_all(3)
 style.set_corner_radius_all(14)
 style.content_margin_left=22
 style.content_margin_right=22
 style.content_margin_top=10
 style.content_margin_bottom=12
 box.add_theme_stylebox_override("panel",style)
 var column=VBoxContainer.new()
 box.add_child(column)
 count.add_theme_font_size_override("font_size",13)
 count.add_theme_color_override("font_color",Color("59e9ff"))
 count.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
 column.add_child(count)
 label.add_theme_font_size_override("font_size",24)
 label.add_theme_color_override("font_color",Color("ebf7ff"))
 label.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
 column.add_child(label)
 visible=false

func begin():
 step=0
 moved=0.0
 looked=0.0
 last_pos=game.hero.position
 last_yaw=game.hero.pivot.rotation.y
 visible=true
 show_step()

func show_step():
 var list=steps()
 if step>=list.size():
  label.text="Up you go." if game.chapter.cold else "You're ready, hero. Follow the yellow marker!"
  count.text="TRAINING COMPLETE"
  hold=3.0
  game.profile.data.tutorial_done=true
  return
 count.text="STEP %d / %d"%[step+1,list.size()]
 label.text=list[step][0]
 light(list[step][1],true)

func light(action,on):
 if action!="" and game.touch_buttons.has(action):game.touch_buttons[action].set_lit(on)

func tick(dt):
 if not visible:return
 box.position=Vector2((game.screen().x-box.size.x)/2,112)
 if hold>0:
  hold-=dt
  if hold<=0:visible=false
  return
 moved+=Vector2(game.hero.position.x-last_pos.x,game.hero.position.z-last_pos.z).length()
 last_pos=game.hero.position
 looked+=absf(wrapf(game.hero.pivot.rotation.y-last_yaw,-PI,PI))
 last_yaw=game.hero.pivot.rotation.y
 var list=steps()
 if game.chapter.cold and step==list.size()-1 and not game.chapter.down(): # finish the crew first
  box.hide()
  light("fly",false)
  return
 light(list[step][1] if step<list.size() else "",true)
 if step<list.size() and list[step][2].call():
  light(list[step][1],false)
  step+=1
  show_step()

# Used by tests and the pause menu to dismiss training.
func skip_all():
 for item in steps():light(item[1],false)
 visible=false
 game.profile.data.tutorial_done=true
