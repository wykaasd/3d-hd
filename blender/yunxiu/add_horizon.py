"""Read-only setup for check-clearance.py. Open the walking surface .blend
first, then run this script before invoking the kit's clearance sampler.
The original horizon alone has no walkable surface, by design.
"""
from pathlib import Path
import bpy
source=Path(bpy.data.filepath).with_name('yunxiu_horizon.blend')
with bpy.data.libraries.load(str(source),link=False) as (catalog,items):
    items.objects=catalog.objects
for ob in items.objects:
    if ob is not None and ob.type=='MESH':
        bpy.context.scene.collection.objects.link(ob)
bpy.context.view_layer.update()
print('Placed',len(items.objects),'horizon items alongside the walking surfaces')
