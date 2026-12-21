extends Node3D
## Sensor aperture, pivoting nacelles and rotors keep warnings readable without nameplates.
var body=Node3D.new()
var eye
var rotors=[]

func setup(block):
 add_child(body)
 var ink="14213b"
 var red="d33550"
 block.box(body,Vector3.ZERO,Vector3(.76,.45,.62),ink)
 block.box(body,Vector3(0,.21,0),Vector3(.67,.11,.54),red)
 eye=block.box(body,Vector3(0,.02,.322),Vector3(.51,.095,.055),"ff8038")
 eye.material_override.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
 for s in [-1,1]:
  block.box(body,Vector3(.42*s,0,.05),Vector3(.18,.4,.52),red).rotation.z=-s*.22
  block.box(body,Vector3(.4*s,-.25,0),Vector3(.08,.18,.46),ink)
  var ring=MeshInstance3D.new()
  ring.mesh=TorusMesh.new()
  ring.mesh.inner_radius=.253
  ring.mesh.outer_radius=.345
  ring.mesh.rings=18
  ring.mesh.ring_segments=8
  ring.material_override=StandardMaterial3D.new()
  ring.material_override.albedo_color=Color(ink)
  body.add_child(ring)
  ring.position=Vector3(.77*s,.11,0)
  var rotor=block.box(ring,Vector3.ZERO,Vector3(.53,.04,.085),"ff6650")
  rotors.append(rotor)
  block.box(body,Vector3(.77*s,.06,0),Vector3(.095,.23,.095),red)

func update_pose(t,i,stun,charging):
 body.position.y=.095*sin(t*4+i)
 body.rotation.z=.06*cos(t*3+i)+(.5 if stun>0 else 0.0)
 eye.scale.y=2.5 if charging else 1
 eye.material_override.albedo_color=Color("5afaff" if stun>0 else ("fff782" if charging else "ff3c49"))
 for j in 2:rotors[j].rotation.y=t*23*(1 if j else -1)
