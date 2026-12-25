"""Rae's stand job. Optional path to an isolated, driven From Scratch test fixture."""
from pathlib import Path
import json,sys

def customer(vm, d, repeat_order=False):
    src=Path("mod/lua/ge/extensions/shadetree")
    vm.execute('package.path="mod/lua/common/?.lua;"..package.path')
    for name in "phase260 firstfire270 surface280 probe270 performance diagnosis instruments700 parts120 handling career500 stand1000 learning210 story800 desktop lab130 finder130 catalog900 delivery170 desk500 undercar running600 trackheat900 motor700 clock600".split():
        if vm.globals()["shadetree_"+name] is None:
            vm.globals()["shadetree_"+name]=vm.execute((src/(name+".lua")).read_text(encoding="utf8"),name=name)
    vm.globals().orderPlug510=vm.execute(Path("tests/plug510.lua").read_text(encoding="utf8"),name="plug510")
    run=vm.execute(Path("tests/customer290.lua").read_text(encoding="utf8"),name="customer290")
    return run(d,repeat_order)

if __name__=="__main__":
    exec(Path("tests/rebuild1100.py").read_text().split('vm.execute("""\nshadetree_spark')[0])
    if len(sys.argv)>1:
        d=vm.table_from(json.loads(Path(sys.argv[1]).read_text(encoding="utf8")),recursive=True)
    else:
        d=vm.execute("""
        local d=shadetree_assembly.new()
        local b=shadetree_business.ensure(d)
        b.careerSlot,b.economy,b.cash=10,true,0
        d.meters806=100
        return d
        """)
    final=customer(vm,d,len(sys.argv)==1)
    print("PASS customer drop-off with a plug repair, paid once, no race or dyno required.")
