"""Interaction and persistence checks for installed and loose carb parts."""
from pathlib import Path
exec(Path('tests/ana510.py').read_text().split('vm.execute(Path("tests/ana510.lua")')[0])
for name in ("metering900","bench900","career500"):
    vm.globals()["shadetree_"+name]=vm.execute((src/(name+".lua")).read_text(encoding="utf8"),name=name)
vm.execute(Path("tests/carb065.lua").read_text(encoding="utf8"),name="carb065")
