"""Shared helpers: flat-shaded low-poly meshes with vertex colour, baked ambient occlusion, GLB export."""
import math, random
from pathlib import Path
import bpy
import bmesh
from mathutils import Matrix, Vector, noise
from mathutils.bvhtree import BVHTree

ROOT = Path(__file__).resolve().parent.parent
V = Vector


def rgb(h):
    h = h.lstrip("#")
    return tuple((c / 12.92 if c <= 0.04045 else ((c + 0.055) / 1.055) ** 2.4) for c in (int(h[i:i + 2], 16) / 255 for i in (0, 2, 4)))


def mix(a, b, t):
    t = max(0, min(1, t))
    return tuple(x + (y - x) * t for x, y in zip(a, b))


def at(x=0, y=0, z=0, rx=0, ry=0, rz=0, s=1):
    sc = Matrix.Diagonal((*(s if hasattr(s, "__len__") else (s, s, s)), 1))
    return Matrix.Translation((x, y, z)) @ Matrix.Rotation(rz, 4, "Z") @ Matrix.Rotation(ry, 4, "Y") @ Matrix.Rotation(rx, 4, "X") @ sc


class Mesh:
    """Faces with one colour each; slot = material name."""

    def __init__(self, seed=1):
        self.v, self.f, self.c, self.m = [], [], [], []
        self.r = random.Random(seed)

    def face(self, pts, col, slot="solid", var=0.05):
        k = 1 + self.r.uniform(-var, var)
        n = len(self.v)
        self.v += [V(p) for p in pts]
        self.f.append(tuple(range(n, n + len(pts))))
        self.c.append(tuple(min(1, x * k) for x in col))
        self.m.append(slot)

    def bm(self, b, col, slot="solid", xf=None, var=0.05, top=None):
        xf = xf or Matrix()
        b.normal_update()
        for f in b.faces:
            pts = [xf @ v.co for v in f.verts]
            c = col
            if top:
                n = (xf.to_3x3() @ f.normal).normalized()
                c = mix(col, top, (n.z - 0.25) * 2.2)
            self.face(pts, c, slot, var)
        b.free()

    def box(self, size, col, xf=None, slot="solid", bev=0.04, taper=1, **k):
        b = bmesh.new()
        bmesh.ops.create_cube(b, size=1)
        for v in b.verts:
            t = taper if v.co.z > 0 else 1
            v.co = V((v.co.x * size[0] * t, v.co.y * size[1] * t, v.co.z * size[2]))
        if bev:
            bmesh.ops.bevel(b, geom=b.edges[:], offset=min(bev, min(size) * 0.45), segments=1, affect="EDGES")
        self.bm(b, col, slot, xf, **k)

    def cyl(self, r1, r2, h, col, xf=None, slot="solid", n=8, bev=0, **k):
        b = bmesh.new()
        bmesh.ops.create_cone(b, cap_ends=True, segments=n, radius1=r1, radius2=r2, depth=h)
        if bev:
            bmesh.ops.bevel(b, geom=[e for e in b.edges if abs(e.verts[0].co.z - e.verts[1].co.z) < 1e-5], offset=bev, segments=1, affect="EDGES")
        self.bm(b, col, slot, xf, **k)

    def rock(self, r, col, xf=None, slot="solid", rough=0.3, sub=1, seed=0, **k):
        b = bmesh.new()
        bmesh.ops.create_icosphere(b, subdivisions=sub, radius=r)
        o = V((seed * 7.3, seed * 3.1, seed * 1.7))
        for v in b.verts:
            v.co *= 1 + rough * noise.noise(v.co / r * 1.1 + o)
        self.bm(b, col, slot, xf, **k)

    def ring(self, R, r, col, xf=None, slot="solid", n=24, m=6, **k):
        b = bmesh.new()
        vs = [[b.verts.new(((R + r * math.cos(2 * math.pi * j / m)) * math.cos(2 * math.pi * i / n), (R + r * math.cos(2 * math.pi * j / m)) * math.sin(2 * math.pi * i / n), r * math.sin(2 * math.pi * j / m))) for j in range(m)] for i in range(n)]
        for i in range(n):
            for j in range(m):
                b.faces.new((vs[i][j], vs[(i + 1) % n][j], vs[(i + 1) % n][(j + 1) % m], vs[i][(j + 1) % m]))
        self.bm(b, col, slot, xf, **k)

    def blade(self, prof, thick, col, edge, xf=None, slot="solid", eslot=None, flat=0.55):
        """prof: [(half_width_left, half_width_right, z)...]; diamond section with a bright cutting edge."""
        rows = []
        for l, r, z in prof:
            rows.append([V((-l, 0, z)), V((-l * flat, -thick * min(1, (l + r) * 6), z)), V((r * flat, -thick * min(1, (l + r) * 6), z)), V((r, 0, z)), V((r * flat, thick * min(1, (l + r) * 6), z)), V((-l * flat, thick * min(1, (l + r) * 6), z))])
        xf = xf or Matrix()
        for a, b in zip(rows, rows[1:]):
            for i in range(6):
                j = (i + 1) % 6
                e = i in (0, 2, 3, 5)
                self.face([xf @ p for p in (a[i], a[j], b[j], b[i])], edge if e else col, (eslot or slot) if e else slot, 0.03)
        self.face([xf @ p for p in reversed(rows[0])], col, slot)

    def join(self, o, xf=None):
        n = len(self.v)
        self.v += [(xf @ p if xf else p) for p in o.v]
        self.f += [tuple(i + n for i in f) for f in o.f]
        self.c += o.c
        self.m += o.m

    def build(self, name, ao=0.0, dist=2.0, rays=20, parent=None, loc=None, skip=("glow",)):
        me = bpy.data.meshes.new(name)
        me.from_pydata(self.v, [], self.f)
        slots = sorted(set(self.m))
        for s in slots:
            me.materials.append(bpy.data.materials.get(s) or bpy.data.materials.new(s))
        for p, s in zip(me.polygons, self.m):
            p.material_index = slots.index(s)
        me.update()
        col = me.color_attributes.new("Col", "FLOAT_COLOR", "CORNER")
        tree = BVHTree.FromPolygons(self.v, self.f) if ao else None
        cache = {}
        dirs = []
        for i in range(rays):
            z = (i + 0.5) / rays
            a = i * 2.39996
            q = math.sqrt(1 - z * z)
            dirs.append(V((q * math.cos(a), q * math.sin(a), z)))
        for p, c, s in zip(me.polygons, self.c, self.m):
            n = p.normal
            rot = V((0, 0, 1)).rotation_difference(n).to_matrix() if ao and s not in skip else None
            cen = p.center
            for li in p.loop_indices:
                k = 1.0
                if rot is not None:
                    q = me.vertices[me.loops[li].vertex_index].co
                    key = (round(q.x, 2), round(q.y, 2), round(q.z, 2), round(n.x, 1), round(n.y, 1), round(n.z, 1))
                    k = cache.get(key)
                    if k is None:
                        o = q.lerp(cen, 0.12) + n * 0.02
                        h = 0.0
                        for d in dirs:
                            hit = tree.ray_cast(o, rot @ d, dist)
                            if hit[0] is not None:
                                h += 1 - (hit[3] / dist) ** 1.5 * 0.7
                        k = cache[key] = 1 - ao * h / rays
                    # Occluded areas lean cool instead of going grey.
                    col.data[li].color = (c[0] * k, c[1] * (k * 0.96 + 0.04 * k), c[2] * (k ** 0.8), 1)
                else:
                    col.data[li].color = (*c, 1)
        me.color_attributes.active_color = col
        ob = bpy.data.objects.new(name, me)
        bpy.context.collection.objects.link(ob)
        if parent:
            ob.parent = parent
        if loc:
            ob.location = loc
        return ob


def reset():
    bpy.ops.wm.read_factory_settings(use_empty=True)


def export(file):
    p = ROOT / "models" / file
    bpy.ops.export_scene.gltf(filepath=str(p), export_format="GLB", export_yup=True, export_animations=False, export_vertex_color="ACTIVE", export_active_vertex_color_when_no_material=True)
    print("[art]", file, sum(len(m.polygons) for m in bpy.data.meshes), "faces", p.stat().st_size // 1024, "KB", flush=True)
