"""Blender open-boss geometry aligned to forging250.py. Millimetres."""
from pathlib import Path
exec(Path("condition080.py").read_text().split("if __name__")[0])
for k in ("Work","Loose"):
    soup=stock("sump"+k+"1100")
    for g in soup:
        if g[0] in ("brass","phosphate","nickel"):
            keep=g[1][:,:,1].mean(axis=1)<317
            g[1],g[2]=g[1][keep],g[2][keep]
    a=None
    for r,y,mat in [(16,316,"steel807"),(16,321,"steel807"),(15,322,"nickel"),(9,322,"steel807"),(8,321,"phosphate"),(8,320,"epdm"),(.002,320,"512_wet")]:
        ring=[bm.verts.new((r*cos(i*pi/14),y,-98+r*sin(i*pi/14))) for i in range(28)]
        if a:
            for i in range(28):
                f=bm.faces.new([a[i-1],ring[i-1],ring[i],a[i]])
                f.material_index=mi(mat)
        a=ring
    emit("sumpOpen"+k+"080",soup)
