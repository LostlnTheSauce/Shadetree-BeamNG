"""Pack mod/ into dist/shadetree.zip, ready for BeamNG's mods folder."""
import hashlib,zipfile
from pathlib import Path
root=Path(__file__).resolve().parent
out=root/"dist"/"shadetree.zip";out.parent.mkdir(exist_ok=True)
files=sorted(p for p in (root/"mod").rglob("*") if p.is_file())
with zipfile.ZipFile(out,"w",zipfile.ZIP_DEFLATED) as z:
    for p in files:
        # A fixed past date. BeamNG rebuilds its car cache on every spawn for dates still to come.
        e=zipfile.ZipInfo(p.relative_to(root/"mod").as_posix(),(2026,12,25,8,0,0));e.compress_type=zipfile.ZIP_DEFLATED
        z.writestr(e,p.read_bytes(),compresslevel=6)
print(len(files),"files in",out)
print("SHA-256",hashlib.sha256(out.read_bytes()).hexdigest())
