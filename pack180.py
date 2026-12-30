"""What every file goes through on its way into the ZIP. finish(name, bytes) -> bytes

Collada files get their finished surface (surface160). The materials of the engine
in the driven car stop casting shadows of their own. That car carries every engine
variant it could ever wear, 235 meshes in 1,489 pieces and 1.5 million triangles,
seen or not, and the game drew all of it again for the sun and for each street
lamp in reach. The body panels still cast the shadow of the car. Bench and bay
engines are separate models with stg_ materials and keep theirs.

python pack180.py   writes the same flag into the source material files"""
from pathlib import Path
from functools import lru_cache
import re,json
root=Path(__file__).resolve().parent
CAR=root/"mod/vehicles/barstow"
@lru_cache(1)
def engine():
    """Every material on a mesh of the engine package, whatever its name."""
    m=set()
    for k in set(re.findall(r'"(\w+)"',(CAR/"stg400_installed.jbeam").read_text(encoding="utf-8"))):
        p=CAR/(k+".dae")
        if p.exists():m|={x.decode() for x in re.findall(rb'<triangles\b[^>]*\bmaterial="([^"]+)"',p.read_bytes())}
    return m
def ours(k):return k.startswith("sg4_") or k in engine()
def quiet(b):
    """castShadows false for each engine material, everything else byte for byte."""
    s=b.decode("utf-8");nl="\r\n" if "\r\n" in s else "\n"
    d=json.loads(s);want=[k for k,v in d.items() if isinstance(v,dict) and v.get("class")=="Material" and ours(str(v.get("mapTo") or v.get("name") or k)) and v.get("castShadows") is not False]
    if not want:return b
    for k in want:
        m=re.search(r'\n([ \t]*)"'+re.escape(k)+r'"\s*:\s*\{',s)
        if "castShadows" in d[k] or not m:
            for q in want:d[q]["castShadows"]=False
            return json.dumps(d,indent=1).encode()
        i=m.end();t=re.match(r"\s*\n([ \t]*)",s[i:])
        s=s[:i]+(nl+t[1] if t else "")+'"castShadows": false,'+s[i:]
    x=json.loads(s);assert all(x[k]["castShadows"] is False for k in want)
    return s.encode("utf-8")
def finish(name,data):
    name=name.replace("\\","/")
    if name.endswith(".dae"):
        import surface160
        return surface160.finish(name,data)
    if name.startswith("vehicles/") and name.endswith(".materials.json"):return quiet(data)
    return data
if __name__=="__main__":
    for p in sorted((root/"mod/vehicles").rglob("*.materials.json")):
        b=p.read_bytes();c=quiet(b)
        if c!=b:p.write_bytes(c);print(p.relative_to(root))
