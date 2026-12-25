"""Check installed filter folds, seals and sleeve clearances against the loose parts."""
from pathlib import Path
import xml.etree.ElementTree as ET
import numpy as np

native = Path("mod/vehicles/barstow")
loose = Path("mod/art/shapes/shadetree_grant")


def read(path):
    mesh = ET.parse(path)
    vertices, normals = [np.fromstring(a.text, sep=" ").reshape(-1, 3)
                         for a in mesh.findall(".//{*}float_array")]
    result = {}
    for group in mesh.findall(".//{*}triangles"):
        ids = np.fromstring(group.find("{*}p").text, dtype=int, sep=" ").reshape(-1, 3, 2)
        assert len(ids) == int(group.get("count"))
        xyz = vertices[ids[:, :, 0]]
        a, b, c = xyz.transpose(1, 0, 2)
        face = np.cross(b-a, c-a)
        size = np.linalg.norm(face, axis=1)
        assert np.all(size > 1e-12), path
        alignment = (normals[ids[:, :, 1]] * face[:, None, :]).sum(axis=2)
        assert np.all(alignment >= .999 * size[:, None]), path
        result[group.get("material")[4:]] = xyz
    return result


def check_sleeve(groups, material, center):
    def radius_at(key, z):
        pts = groups[key].reshape(-1, 3) - center
        ring = pts[np.isclose(pts[:, 2], z), :2]
        return np.linalg.norm(ring, axis=1)
    shell = radius_at("steel807", -.040)
    sleeve = radius_at(material, -.039)
    assert sleeve.min() - shell.max() > .0009


keys = ["filter", "filterOpen", "element120", "elementRace120"]
keys += ["rise120"+name for name in keys] + ["twins900filter", "m4fuelFilter1", "m4fuelFilter2"]
count = 0
for key in keys:
    part = read(native / ("sg4_"+key+".dae"))
    source = read(loose / ("stg_"+key.removeprefix("rise120")+".dae"))
    assert {m: len(x) for m, x in source.items()} == {m: len(x) for m, x in part.items()}, key
    count += sum(map(len, part.values()))
    if key.startswith("m4fuelFilter"):
        material = "paper" if key.endswith("1") else "blue"
        check_sleeve(source, material, [0, 0, 0])
        check_sleeve(part, material, [-.413, -1.524, .774])
    elif "rubber" in part:
        heights = np.unique(part["rubber"][:, :, 2])
        assert len(heights) == 4 and np.diff(heights).min() > .003, key
print("PASS", len(keys), "installed filter variants,", count, "triangles and loose counterparts")
