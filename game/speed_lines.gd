extends Control
## Comic speed lines streaking in from the screen edges when the hero moves very fast.
var amount=0.0
var seed_shift=0

func _ready():
 mouse_filter=MOUSE_FILTER_IGNORE
 set_anchors_preset(PRESET_FULL_RECT)

func set_amount(a):
 if is_zero_approx(a) and is_zero_approx(amount):return
 amount=a
 seed_shift+=1
 queue_redraw()

func _draw():
 if amount<=.01:return
 var rng=RandomNumberGenerator.new()
 rng.seed=seed_shift/2 # new pattern every other frame so the lines flicker like ink strokes
 var c=get_viewport_rect().size/2 # anchors don't size a Control parented straight to a CanvasLayer
 var reach=c.length()
 for i in int(34*amount):
  var a=rng.randf()*TAU
  var dir=Vector2(cos(a),sin(a))
  var outer=c+dir*reach
  var inner=c+dir*reach*rng.randf_range(.55,.8)
  draw_line(inner,outer,Color(1,1,1,.22*amount+rng.randf()*.18*amount),rng.randf_range(1.5,3.5),true)
