"""Use the workshop sump and rear flange on the driving engine."""
from pathlib import Path
import sys
src=Path('native155.py').read_text()
exec(src[:src.index('for name in (')].replace('model=="hex105"','model in ("bellBolt142","u5bell1","blockPlate186")').replace('("waterPump","timingCover","alt")','("mounts150",)').replace('[1,1,-1]','[1,-1,1]'))
for k in ('saddles150','loomPlug1501'):add('mounts150',k)
# The 1.8.6 housing with its plate on the block, where the workshop draws them.
add('mounts150','u5bell1',0,-.285,-.376)
add('mounts150','blockPlate186',0,-.303,-.376)
for x,z in ((-.202,-.428),(.212,-.448),(.175,-.490),(-.175,-.490),(.110,-.546),(-.110,-.546)):add('mounts150','bellBolt142',x,-.321,z)
if '--mounts' not in sys.argv:
    add('sump','sumpLoose1100',0,0,-.49)
    add('sump','sump155')
ns['emit']()
