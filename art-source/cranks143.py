from pathlib import Path
import crank12
exec(Path("project700.py").read_text().split("# wash station")[0])
crank12.build(b,cyl,save,pipe,tri)
import piston12
piston12.rods(b,cyl,save,tri)
