"""Soft clouds: many puffs fused into one skin, smooth shaded. -> models/nubes.glb"""
import math, random, sys
from pathlib import Path
import bpy
from mathutils import Vector as V, noise
ROOT = Path(__file__).resolve().parent.parent
bpy.ops.wm.read_factory_settings(use_empty=True)


def cloud(name, seed, L, A, H, n, vox, tris):
    """Big puffs in the middle, small ones on top of them like a cauliflower, flattish belly."""
    r = random.Random(seed); mb = []
    for i in range(n):
        t = r.uniform(-1, 1); k = (1 - t * t) ** .5; x = t * L; y = r.uniform(-1, 1) * A * k; q = r.uniform(.75, 1.15) * H * (.45 + .55 * k); mb.append((V((x, y, q * .25)), q))
    for c, q in list(mb):
        for j in range(5):
            a, b = r.uniform(0, math.tau), r.uniform(.15, 1.35); d = V((math.cos(a) * math.cos(b), math.sin(a) * math.cos(b), math.sin(b))); mb.append((c + d * q * .82, q * r.uniform(.3, .52)))
    obs = []
    for c, q in mb: bpy.ops.mesh.primitive_ico_sphere_add(subdivisions=3, radius=q, location=c); obs.append(bpy.context.object)
    for o in obs: o.select_set(True)
    bpy.context.view_layer.objects.active = obs[0]; bpy.ops.object.join(); o = bpy.context.object; o.name = name; bpy.ops.object.transform_apply(location=True)
    m = o.modifiers.new("v", "REMESH"); m.mode = "VOXEL"; m.voxel_size = vox; bpy.ops.object.modifier_apply(modifier="v")
    m = o.modifiers.new("s", "SMOOTH"); m.factor = .5; m.iterations = 4; bpy.ops.object.modifier_apply(modifier="s")
    for v in o.data.vertices:
        p = v.co; v.co = p + v.normal * (.16 * H * .35 * noise.noise(p * 1.1 / H * 2.2) + .05 * H * noise.noise(p * 5.0 / H))
        if v.co.z < 0: v.co.z *= .38
    m = o.modifiers.new("d", "DECIMATE"); m.ratio = min(1, tris / (len(o.data.polygons) * 2)); bpy.ops.object.modifier_apply(modifier="d")
    bpy.ops.object.shade_smooth(); o.data.name = name; mt = bpy.data.materials.get("nube") or bpy.data.materials.new("nube"); o.data.materials.clear(); o.data.materials.append(mt); o.select_set(False)
    for q in bpy.context.selected_objects: q.select_set(False)
    print("[art]", name, len(o.data.polygons), [round(x, 1) for x in o.dimensions])


cloud("nube1", 3, 4.6, 1.7, 2.1, 9, .16, 6500)
cloud("nube2", 8, 6.0, 1.5, 1.45, 12, .15, 6500)
cloud("nube3", 14, 2.6, 1.5, 1.9, 6, .14, 4500)
bpy.ops.export_scene.gltf(filepath=str(ROOT / "models" / "nubes.glb"), export_format="GLB", export_yup=True, export_animations=False)
