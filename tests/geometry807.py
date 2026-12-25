"""Shadetree 0.8.7 COLLADA checks: finite data, face indices, normals, triangle counts, bounds, cable and pump fit."""
import sys
from pathlib import Path
from xml.etree import ElementTree as ET
import numpy as np

DIR = Path("mod/art/shapes/shadetree_grant")
NS = {"c": "http://www.collada.org/2005/11/COLLADASchema"}
NAMES = ("stg_m4chargeCable", "stg_m4upperHose", "stg_m4lowerHose", "stg_carb", "stg_quad", "stg_sport",
         "stg_auxIron", "stg_auxIronLeft", "stg_pump", "stg_coverS1P1", "stg_rail807")
TERMINAL = np.array([-.257, .318, -.094])  # stud on connections150 alternator
FAN_C, FAN_R, FAN_Y = np.array([0, .461, -.210]), .20, (.438, .49)
PUMP_ORIGIN, NIPPLE = np.array([.200, .362, .030]), np.array([.207, .337, -.306])
REACH, LIMIT = .015, 2.0
fails = []


def fail(name, msg):
    fails.append(f"{name}: {msg}")


def floats(src, name):
    fa = src.find("c:float_array", NS)
    text = (fa.text or "").split()
    if int(fa.get("count")) != len(text):
        fail(name, f"{fa.get('id')} count {fa.get('count')} != {len(text)}")
    a = np.array(text, dtype=float)
    acc = src.find("c:technique_common/c:accessor", NS)
    n, stride = int(acc.get("count")), int(acc.get("stride", 1))
    if n * stride > a.size:
        fail(name, f"{src.get('id')} accessor {n}x{stride} exceeds {a.size}")
        n = a.size // stride
    a = a[:n * stride].reshape(n, stride)
    if not np.isfinite(a).all():
        fail(name, f"{src.get('id')} has non-finite values")
    return a


def node_matrix(root, geom_id):
    """Accumulated node transform for the first instance of geom_id (translate/scale/matrix; rotate unsupported)."""
    def walk(node, m):
        for ch in node:
            tag = ch.tag.split("}")[1]
            v = np.array((ch.text or "").split(), dtype=float)
            if tag == "matrix":
                m = m @ v.reshape(4, 4)
            elif tag == "translate":
                t = np.eye(4); t[:3, 3] = v; m = m @ t
            elif tag == "scale":
                m = m @ np.diag([*v, 1])
            elif tag == "rotate":
                ax = v[:3] / np.linalg.norm(v[:3]); a = np.radians(v[3])
                k = np.array([[0, -ax[2], ax[1]], [ax[2], 0, -ax[0]], [-ax[1], ax[0], 0]])
                r = np.eye(4); r[:3, :3] = np.eye(3) + np.sin(a) * k + (1 - np.cos(a)) * k @ k; m = m @ r
        for ig in node.findall("c:instance_geometry", NS):
            if ig.get("url") == "#" + geom_id:
                return m
        for ch in node.findall("c:node", NS):
            r = walk(ch, m)
            if r is not None:
                return r
        return None
    for n in root.iterfind(".//c:visual_scene/c:node", NS):
        r = walk(n, np.eye(4))
        if r is not None:
            return r
    return None


def load(name):
    """Return world-space triangles (N,3,3) and corner normals (N,3,3) for every geometry in the file."""
    path = DIR / f"{name}.dae"
    if not path.exists():
        fail(name, "missing")
        return None, None
    root = ET.parse(path).getroot()
    tris, norms = [], []
    bound = {im.get("symbol") for im in root.iterfind(".//c:instance_material", NS)}
    for geom in root.iterfind(".//c:library_geometries/c:geometry", NS):
        mesh = geom.find("c:mesh", NS)
        srcs = {s.get("id"): floats(s, name) for s in mesh.findall("c:source", NS)}
        verts = {v.get("id"): v.find("c:input[@semantic='POSITION']", NS).get("source")[1:]
                 for v in mesh.findall("c:vertices", NS)}
        if mesh.find("c:polylist", NS) is not None or mesh.find("c:polygons", NS) is not None:
            fail(name, "non-triangle primitives")
        m = node_matrix(root, geom.get("id"))
        if m is None:
            fail(name, f"{geom.get('id')} not instanced in scene")
            m = np.eye(4)
        for tri in mesh.findall("c:triangles", NS):
            if tri.get("material") and tri.get("material") not in bound:
                fail(name, f"material {tri.get('material')} not bound")
            ins = tri.findall("c:input", NS)
            stride = max(int(i.get("offset")) for i in ins) + 1
            count = int(tri.get("count"))
            p = np.array((tri.find("c:p", NS).text or "").split(), dtype=np.int64)
            if p.size != count * 3 * stride:
                fail(name, f"{tri.get('material')} p has {p.size} ints, expected {count}*3*{stride}")
                continue
            p = p.reshape(count * 3, stride)
            pos = nrm = None
            for i in ins:
                sid, off = i.get("source")[1:], int(i.get("offset"))
                if i.get("semantic") == "VERTEX":
                    sid, sem = verts.get(sid, sid), "POSITION"
                else:
                    sem = i.get("semantic")
                arr = srcs.get(sid)
                if arr is None:
                    fail(name, f"unknown source {sid}"); continue
                idx = p[:, off]
                if idx.min() < 0 or idx.max() >= len(arr):
                    fail(name, f"{sem} index out of range (max {idx.max()} of {len(arr)})"); continue
                if sem == "POSITION":
                    pos = arr[idx, :3]
                elif sem == "NORMAL":
                    nrm = arr[idx, :3]
            if pos is None:
                fail(name, "triangles without positions"); continue
            pos = pos @ m[:3, :3].T + m[:3, 3]
            tris.append(pos.reshape(count, 3, 3))
            if nrm is None:
                fail(name, f"{tri.get('material')} has no normals")
                nrm = np.zeros_like(pos)
            else:
                nrm = nrm @ np.linalg.inv(m[:3, :3])
            norms.append(nrm.reshape(count, 3, 3))
    if not tris:
        fail(name, "no triangles")
        return None, None
    return np.concatenate(tris), np.concatenate(norms)


def check_normals(name, t, n):
    face = np.cross(t[:, 1] - t[:, 0], t[:, 2] - t[:, 0])
    area = np.linalg.norm(face, axis=1)
    if (area < 1e-12).any():
        fail(name, f"{int((area < 1e-12).sum())} degenerate triangles")
    face = face / np.maximum(area, 1e-30)[:, None]
    length = np.linalg.norm(n, axis=2)
    if np.abs(length - 1).max() > 1e-3:
        fail(name, f"normal length off by {np.abs(length - 1).max():.4f}")
    dots = np.einsum("fk,fck->fc", face, n / np.maximum(length, 1e-30)[..., None])[area >= 1e-12]
    flipped = int((dots < -.1).sum())
    if flipped:
        fail(name, f"{flipped} corner normals oppose winding")


def samples(t, k=8):
    """Barycentric grid on every triangle so long thin faces are covered, not just their corners."""
    u = [(i / k, j / k) for i in range(k + 1) for j in range(k + 1 - i)]
    w = np.array([(1 - a - b, a, b) for a, b in u])
    return np.einsum("sc,fck->fsk", w, t).reshape(-1, 3)


def point_triangle(q, t):
    """Exact closest distance from point q to triangles t (Ericson)."""
    a, b, c = t[:, 0], t[:, 1], t[:, 2]
    ab, ac, ap = b - a, c - a, q - a
    d1, d2 = (ab * ap).sum(1), (ac * ap).sum(1)
    bp, cp = q - b, q - c
    d3, d4 = (ab * bp).sum(1), (ac * bp).sum(1)
    d5, d6 = (ab * cp).sum(1), (ac * cp).sum(1)
    va, vb, vc = d3 * d6 - d5 * d4, d5 * d2 - d1 * d6, d1 * d4 - d3 * d2
    den = np.where(va + vb + vc == 0, 1e-30, va + vb + vc)
    v, w = vb / den, vc / den
    best = a + ab * v[:, None] + ac * w[:, None]
    def pick(mask, pts):
        best[mask] = pts[mask]
    with np.errstate(divide="ignore", invalid="ignore"):
        pick((va <= 0) & (d4 - d3 >= 0) & (d5 - d6 >= 0),
             b + (c - b) * np.nan_to_num((d4 - d3) / ((d4 - d3) + (d5 - d6)))[:, None])
        pick((vb <= 0) & (d2 >= 0) & (d6 <= 0), a + ac * np.nan_to_num(d2 / (d2 - d6))[:, None])
        pick((vc <= 0) & (d1 >= 0) & (d3 <= 0), a + ab * np.nan_to_num(d1 / (d1 - d3))[:, None])
        pick((d6 >= 0) & (d5 <= d6), c)
        pick((d3 >= 0) & (d4 <= d3), b)
        pick((d1 <= 0) & (d2 <= 0), a)
    return np.linalg.norm(best - q, axis=1).min()


def fan_clearance(pts):
    """Signed distance to the fan's swept cylinder (axis Y); negative means inside."""
    dr = np.hypot(pts[:, 0] - FAN_C[0], pts[:, 2] - FAN_C[2]) - FAN_R
    dy = np.maximum(FAN_Y[0] - pts[:, 1], pts[:, 1] - FAN_Y[1])
    out = np.hypot(np.maximum(dr, 0), np.maximum(dy, 0))
    return np.where((dr < 0) & (dy < 0), np.maximum(dr, dy), out).min()


meshes = {}
print(f"{'mesh':20} {'tris':>6}  {'min':>26}  {'max':>26}")
for name in NAMES:
    t, n = load(name)
    if t is None:
        print(f"{name:20} {'--':>6}  missing or empty")
        continue
    meshes[name] = t
    check_normals(name, t, n)
    lo, hi = t.reshape(-1, 3).min(0), t.reshape(-1, 3).max(0)
    if np.abs(np.r_[lo, hi]).max() > LIMIT:
        fail(name, f"bounds exceed {LIMIT} m")
    fmt = lambda v: " ".join(f"{x:8.3f}" for x in v)
    print(f"{name:20} {len(t):6d}  {fmt(lo)}  {fmt(hi)}")

if "stg_m4chargeCable" in meshes:
    t = meshes["stg_m4chargeCable"]
    gap = point_triangle(TERMINAL, t)
    clear = fan_clearance(samples(t))
    print(f"charge cable: terminal gap {gap:.4f} m, fan clearance {clear:.4f} m")
    if gap > REACH:
        fail("stg_m4chargeCable", f"misses rear terminal by {gap:.4f} m")
    if clear <= 0:
        fail("stg_m4chargeCable", f"enters fan swept volume ({clear:.4f} m)")

if "stg_pump" in meshes:
    gap = point_triangle(NIPPLE, meshes["stg_pump"] + PUMP_ORIGIN)
    print(f"pump: nipple gap {gap:.4f} m")
    if gap > REACH:
        fail("stg_pump", f"misses pump nipple by {gap:.4f} m")

for f in fails:
    print("FAIL", f)
print("geometry807", "FAILED" if fails else "ok", f"({len(meshes)}/{len(NAMES)} meshes)")
sys.exit(1 if fails else 0)
