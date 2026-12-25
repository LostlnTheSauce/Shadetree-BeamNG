"""Derive two bent beams from the shop forging, preserving both pin axes."""
from pathlib import Path
import bpy
src=Path("forging250.py").read_text().split("def cap(loose)")[0]
src=src.replace("ring=section(z,w,d)", """# Smooth bend confined to the beam. Shorten projected pin distance by 3 mm.
        t=max(0.,min(1.,(z-26)/(length-42)))
        sweep=11.5*sin(pi*t)**2
        ring=[(x+sweep,y,h-3*t) for x,y,h in section(z,w,d)]""")
src=src.replace(",0,length,[",",0,length-3,[")
exec(src)
for length,suffix in [(144.78,"Bent056"),(152.4,"600Bent056")]:
    conrod(length,suffix)
