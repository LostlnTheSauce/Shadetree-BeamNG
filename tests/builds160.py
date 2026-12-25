"""Validate the actual live test combinations through a save round trip."""
from pathlib import Path
import sweep121
vm=sweep121.fixture(None)
d=Path('mod/lua/ge/extensions/shadetree')
for k in 'motor700 parts desktop race120 turbo130 lab130 undercar running600 trackheat900 desk500 decor500 racing coach600 heads160 health front1100 diagnosis'.split():
    vm.globals()['shadetree_'+k]=vm.execute((d/(k+'.lua')).read_text(encoding='utf-8-sig'))
src=Path('tests/matrix160.inc').read_text().split("-- Vehicle setup")[0]
src=src.replace('return deepcopy(t)','return reload_save(t)')
code="""
for _,k in ipairs({"C","S","B","N","H","L"}) do 
 local d,n=build(k)
 print(k,n)
end
"""
vm.execute(src+code)
