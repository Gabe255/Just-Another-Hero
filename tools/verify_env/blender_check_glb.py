import bpy, sys
bpy.ops.wm.read_factory_settings(use_empty=True)
bpy.ops.import_scene.gltf(filepath=sys.argv[-1])
arms=[o for o in bpy.data.objects if o.type=="ARMATURE"]
print("CHECK objects", [o.type for o in bpy.data.objects])
print("CHECK bones", [b.name for a in arms for b in a.data.bones])
print("CHECK actions", [(a.name, round(a.frame_range[1]-a.frame_range[0])) for a in bpy.data.actions])
