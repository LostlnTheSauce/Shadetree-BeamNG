"""Check the clear aisles and loose parts on the old benches."""
from pathlib import Path
exec(Path("tests/shelf141.py").read_text().split("n=0")[0])
for x in (-3.0,-3.32,-3.6,-3.85,3.03,3.29,3.61):
    for y in (-1.94,1.08,-.69,2.62,3.77)+((-3.32,) if x>0 else ()):
        assert ray(x,y,1.6,0,0,-1,1.6)==1.6,(x,y)
for x in (-4.78,4.46):
    for y in (-.69,1.08,2.62):
        assert ray(x,y,1.6,0,0,-1,1.6)<1,(x,y)
vm.execute("""
local B=shadetree_bay1000
local items={{sku120="m4battery1",dock130=9,x=-3.11,y=2.62,z=.952},
 {x=-4.92,y=2.39,z=.93},{x=3.29,y=1.06,z=.92},{x=4.35,y=0,z=.03},
 {x=3.29,y=1.06,z=.92}}
local s={data={bay1000={items=items,park160=true}},grip10=5}
B.moveBenches171(s)
assert(items[2].x==-4.92)
s.loft130=true
B.moveBenches171(s)
assert(shadetree_battery130.onPad(items[1]))
assert(math.abs(items[2].x+4.78)<.001 and math.abs(items[2].y-1.14)<.001)
assert(math.abs(items[3].x-4.46)<.001)
assert(items[4].x==3.30 and items[5].x==3.29)
s.grip10=nil
B.moveBenches171(s)
assert(items[5].x==3.29)
""")
print("Clear aisles, bench collision and one-time loose parts migration passed.")
