"""Pack mod/ into dist/shadetree.zip, ready for BeamNG's mods folder.

    pip install numpy pillow
    python build.py

Models get their surface texture coordinates on the way in (pack180.py, surface160.py), so don't zip mod/ by hand."""
import hashlib,time,zipfile
from multiprocessing import Pool
from pathlib import Path
import pack180
root=Path(__file__).resolve().parent;src=root/"mod";out=root/"dist"/"shadetree.zip"
def one(n):return n,pack180.finish(n,(src/n).read_bytes())
if __name__=="__main__":
    out.parent.mkdir(exist_ok=True)
    files=sorted(p.relative_to(src).as_posix() for p in src.rglob("*") if p.is_file())
    # The real build time. BeamNG only rebuilds a converted model when the packed one is newer.
    now=time.localtime()[:6]
    with Pool() as pool,zipfile.ZipFile(out,"w",zipfile.ZIP_DEFLATED,compresslevel=9) as z:
        for n,b in pool.imap(one,files,chunksize=8):
            e=zipfile.ZipInfo(n,now);e.compress_type=zipfile.ZIP_DEFLATED;z.writestr(e,b,compresslevel=9)
    h=hashlib.sha256()
    with out.open("rb") as f:
        for b in iter(lambda:f.read(1<<20),b""):h.update(b)
    print(len(files),"files in",out,round(out.stat().st_size/1e6),"MB");print("SHA-256",h.hexdigest())
