"""Build the speed shop laptop meshes from the actual Lua catalogs and local DAE files.

Requires Python 3.10+ and lupa.lua51. Run after the mesh generators.
Only geo500.js is written. The export is independent of geometry.js.
"""
import json
import re
from pathlib import Path
from xml.etree import ElementTree as ET

from lupa.lua51 import LuaRuntime

MOD = Path(__file__).resolve().parent / "mod"
SOURCE = MOD / "lua/ge/extensions/shadetree"
ASSETS = MOD / "art/shapes/shadetree_grant"
TARGET = MOD / "ui/modModules/shadetree12/geo500.js"


def catalog_parts():
    lua = LuaRuntime()
    lua.execute("""
        function vec3(...) return {...} end
        shadetree_business = {ensure=function(d) return d.business end}
    """)
    for module in ("performance", "undercar", "diagnosis", "racing", "decor500", "career500", "running600", "systems"):
        path = SOURCE / (module + ".lua")
        if not path.exists() and module == "career500":
            print("career500 not present, skipping")
            continue
        lua.globals()["shadetree_" + module] = lua.execute(path.read_text(encoding="utf-8-sig"))
    parts = set()
    for i, name in enumerate(("undercar", "diagnosis", "racing", "career500", "career500", "career500", "decor500"), 1):
        provider = lua.globals()["shadetree_" + name]
        if provider is None:
            continue
        d = lua.eval("{business={cash=5000, economy=true, seed=353},serial=1,rack={}}")
        rows = provider.rows(d, i)
        print(f"{name} {i}: {len(rows)} rows")
        for row in rows.values():
            if row.mesh:
                parts.add(row.mesh)
    for page in (1,2):
        provider=lua.globals().shadetree_running600
        d=lua.eval("{business={cash=5000, economy=true, seed=353},serial=1,rack={}}")
        for row in provider.rows(d,page).values():
            if row.mesh: parts.add(row.mesh)
    for row in lua.globals().shadetree_systems.rows(lua.table()).values():
        parts.add(row.mesh)
    parts.update("turboHot130 turbo62130 turbo76130 turbo88130 turboDrain130 turboDump130 turboCool130 turboValve130 turboDial130 spacer120 coil120 element120 elementRace120 r6Snout3 r6Snout4 p12prog p12safety p12heater p12purge p12gauge p12blanket efiBody120 efiPump120 efiReg120 efiFilter120 efiO2120 efiHarness120 efiScreen120 r6Case3 u5ratio273 u5ratio323 u5ratio355 u5ratio390 u5ratio430 u5ratio488 u5ratio513 rocker sump vac900 inlet9002 inlet9003 inlet9004 inlet9005 inlet9006".split())
    return parts


def rotate(name, x, y, z):
    # The viewer starts above the -X, +Y corner. Stand wheels upright with
    # the finished side facing the viewer, and face wall-mounted tools out.
    if name.startswith(("u5wheel", "u5runner", "r6mount", "u5clutch", "u5flywheel", "u5pressure", "u5converter")):
        return -z, y, x
    if name in ("d5air", "d5impact", "d5display", "d5pass", "d5lap", "d5win"):
        return -x, -y, z
    if name == "d5lights":
        return -x, y, -z
    return x, y, z


def mesh(path, name):
    root = ET.parse(path)
    vertices, groups = {}, {}
    for geo in root.iterfind(".//{*}mesh"):
        positions = geo.find("{*}vertices/{*}input[@semantic='POSITION']").get("source")[1:]
        raw = geo.find(f"{{*}}source[@id='{positions}']/{{*}}float_array")
        values = iter(map(float, raw.text.split()))
        coords = [tuple(round(n * 1_000_000) for n in rotate(name, *p))
                  for p in zip(values, values, values, strict=True)]
        for tri in geo.findall("{*}triangles"):
            inputs = tri.findall("{*}input")
            stride = 1 + max(int(node.get("offset", "0")) for node in inputs)
            start = int(tri.find("{*}input[@semantic='VERTEX']").get("offset", "0"))
            indices = [int(i) for i in (tri.find("{*}p").text or "").split()[start::stride]]
            assert len(indices) == int(tri.get("count")) * 3, name
            key = tri.get("material").removeprefix("stg_")
            dest = groups.setdefault(key, [])
            for i in indices:
                assert 0 <= i < len(coords), name
                dest.append(vertices.setdefault(coords[i], len(vertices)))
    assert vertices and groups, name
    return {"v": list(vertices), "f": groups}


def main():
    parts = catalog_parts() | set('carb sport quad iron dual filter lid base head1 head2 head3 piston ratchet coil crankshaft longblock'.split())
    meshes = {}
    for part in sorted(parts):
        if not re.fullmatch("[a-zA-Z0-9_]+", part):
            raise ValueError(part)
        path = ASSETS / f"stg_{part}.dae"
        if not path.is_file():
            print(f"No local DAE for {part}")
            continue
        meshes[part] = mesh(path, part)
    out = "export const geo500=" + json.dumps(meshes, separators=(",", ":")) + "\n"
    TARGET.write_bytes(out.encode("ascii"))
    tris = sum(len(f) // 3 for m in meshes.values() for f in m["f"].values())
    print(f"{len(meshes)}/{len(parts)} models, {tris:,} triangles, {len(out):,} bytes")


if __name__ == "__main__":
    main()

