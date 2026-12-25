# Bake ignition hardware onto the driving engine using the same engine origin.
from pathlib import Path
exec(Path('native155.py').read_text().split("for name in ('iron'")[0])
add('dist','dist',0,-.315,-.118)
add('dist','collar180')
add('dist','lock180',-.078,-.299,-.078)
for name in ('coil','coil120'):
    add(name,name,.235,-.32,-.097)
    add(name,'coilFoot150')
    add(name,'coilLatch180')
# Rebuild just the breather. Older art included a second, fixed steel fuel pipe.
text=Path("dress400.py").read_text()
ctx={}
exec(text[:text.index("materials=json.loads")]+text[text.index("materials=json.loads"):].splitlines()[0]+"\n"+text[text.index("pipe('rubber',[(-.255"):text.index("save('pcv400')")+len("save('pcv400')")],ctx)
add('feed','pcv400')
ns['emit']()
