extends Node3D
## Calendar days start at 1. The original varsity model stays the default NPC.
const CUTS=["Hoodie","","Flannel","Puffer","Sweats"]

static func outfit(day:int)->String:
 return "res://assets/street_npcs/PedJordan%s.glb"%CUTS[posmod(day-1,CUTS.size())]

# NPC wear() can finish before or after entering the scene tree. Filter only
# Jordan's legacy accessory, leaving every other NPC and attachment alone.
func _enter_tree():
 var rig=find_children("*","Skeleton3D",true,false)[0]
 if not rig.child_entered_tree.is_connected(_watch):
  rig.child_entered_tree.connect(_watch)

func _watch(socket:Node):
 if socket is BoneAttachment3D and not socket.child_entered_tree.is_connected(_check):
  socket.child_entered_tree.connect(_check)

func _check(node:Node):
 if node is MeshInstance3D and node.mesh==load("res://npc.gd").parts.get("Headset"):
  node.hide()
  node.queue_free()
