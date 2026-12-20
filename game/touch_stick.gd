extends Node2D

var value:=Vector2.ZERO
var held:=false
const REST=Vector2(136,508)

func place(center: Vector2, axis: Vector2, down: bool):
 held=down
 position=center if down else REST
 value=axis
 queue_redraw()

func _draw():
 var blue=Color("67eaff") if held else Color("bed6e4b0")
 draw_circle(Vector2.ZERO,77,Color("0c153b88"))
 draw_arc(Vector2.ZERO,77,0,TAU,60,blue,2,true)
 for i in 4:
  var p=Vector2.UP.rotated(i*PI/2)
  draw_line(p*61,p*69,blue,3,true)
 draw_circle(value*52,24,blue)
 draw_circle(value*52,19,Color("15315a"))
