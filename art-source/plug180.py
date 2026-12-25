"""One cast spark plug boss. Local zero is the machined washer face."""
from pathlib import Path

src=Path(__file__).with_name("models.py").read_text(encoding="utf8")
src=src[:src.index("box('alloy',0,0,0,.205")]
exec(src[:src.index("(out/'main.materials.json')")]+src[src.index("verts=[]"):])
lathe('ash',[(.007,-.040),(.013,-.040),(.013,-.017),(.016,-.006),
             (.016,-.0035),(.015,-.002),(.007,-.002),(.007,-.040)],count=24)
ring('nickel',.007,.015,-.002,0,24)
save("plugBoss180")
