extends Node3D
## Security drone. The model comes from blender/props/sentinel.py; only the eyes and rotors move here.
const MODEL=preload("res://assets/supporting/Sentinel.glb")
var body=Node3D.new()
var eye
var rotors=[]

func setup(_block):
 add_child(body)
 var model=MODEL.instantiate()
 body.add_child(model)
 preload("res://assets/art/comic_apply.gd").apply(model)
 rotors=[model.find_child("Rotor_L"),model.find_child("Rotor_R")]
 eye=model.find_child("Eye")
 var glow=StandardMaterial3D.new() # one per drone: each flashes its own warning
 glow.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
 eye.material_override=glow

func update_pose(t,i,stun,charging):
 body.position.y=.095*sin(t*4+i)
 body.rotation.z=.06*cos(t*3+i)+(.5 if stun>0 else 0.0)
 eye.scale.y=1.7 if charging else 1.0
 eye.material_override.albedo_color=Color("5afaff" if stun>0 else ("fff782" if charging else "ff3c49"))
 for j in 2:rotors[j].rotation.y=t*23*(1 if j else -1)
