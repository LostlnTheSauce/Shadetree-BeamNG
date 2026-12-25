"""Use the workshop sump and rear flange on the driving engine."""
from pathlib import Path
src=Path('native155.py').read_text()
exec(src[:src.index('for name in (')].replace('model=="hex105"','model=="capBolt1100"').replace('("waterPump","timingCover","alt")','("mounts150",)').replace('[1,1,-1]','[1,-1,1]'))
for k in ('bell230','saddles150','loomPlug1501'):add('mounts150',k)
for x,z in ((.077,-.157),(.152,-.211),(.198,-.285)):
    for s in (-1,1):add('mounts150','capBolt1100',s*x,-.371,z)
add('sump','sumpLoose1100',0,0,-.49)
add('sump','sump155')
ns['emit']()
