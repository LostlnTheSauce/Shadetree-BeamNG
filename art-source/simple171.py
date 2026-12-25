"""The freight shed keeps the working inserts from the old carts."""
from pathlib import Path
import textwrap
exec(Path("project700.py").read_text().split("# wash station")[0])
s=Path("battery130.py").read_text()
materials.update(json.loads((out/"cell130.main.materials.json").read_text()))
box("slate",0,0,.840,.75,.44,.06)
box("rubber",0,0,.90,.742,.434,.020)
exec(s[s.index("# 12V charger"):s.index("save('charge130')")])
save("charger171")
s=Path("rackart.py").read_text()
exec(textwrap.dedent(s[s.index("    # ---- 8 plug sockets"):s.index("    save('organizer')")]).replace("'red'","'slate'"))
save("ignition171")

# Same display and click surface as the alignment machine, on the bench.
s=Path("running600.py").read_text()
box('dark',0,0,.88,.56,.28,.014)
h=.89
exec(textwrap.dedent(s[s.index("        box('dark',0,.103,h"):s.index("    elif name=='balance':")]).replace('-.142,.882','-.142,.899'))
save("r6align171")
