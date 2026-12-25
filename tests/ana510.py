"""Offline customer stand fixture. Generated order, no profile access."""
from pathlib import Path
exec(Path("tests/rebuild1100.py").read_text().split('vm.execute("""\nshadetree_spark')[0])
vm.execute('package.path="mod/lua/common/?.lua;"..package.path')
src=Path("mod/lua/ge/extensions/shadetree")
for name in "phase260 firstfire270 surface280 probe270 performance diagnosis instruments700 parts120 handling career500 stand1000 learning210 story800 desktop lab130 finder130 catalog900 delivery170 desk500 undercar running600 trackheat900 motor700 clock600 heads160".split():
    if vm.globals()["shadetree_"+name] is None:
        vm.globals()["shadetree_"+name]=vm.execute((src/(name+".lua")).read_text(encoding="utf8"),name=name)
vm.execute(Path("tests/ana510.lua").read_text(encoding="utf8"),name="ana510")
