"""Batch original meshes by material for low draw-call browser rendering."""
import bpy,pathlib
root=pathlib.Path(__file__).resolve().parents[1]
bpy.ops.wm.open_mainfile(filepath=str(root/'blender/DaxiPaperTown.blend'))
objects=list(bpy.data.collections['Original paper old street'].objects)
groups={}
for obj in objects:
 if obj.type!='MESH':continue
 groups.setdefault(obj.data.materials[0].name,[]).append(obj)
exported=[]
for material, group in groups.items():
 bpy.ops.object.select_all(action='DESELECT')
 for obj in group:obj.select_set(True)
 bpy.context.view_layer.objects.active=group[0]
 bpy.ops.object.convert(target='MESH')
 bpy.ops.object.join()
 obj=bpy.context.object;obj.name='PaperTown_'+material;exported.append(obj)
bpy.ops.object.select_all(action='DESELECT')
for obj in exported:obj.select_set(True)
bpy.ops.export_scene.gltf(filepath=str(root/'game/assets/town.glb'),export_format='GLB',use_selection=True,export_apply=True)
print('Optimized town material batches:',len(exported))
