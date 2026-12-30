"""Blender depth gauge, millimetres. Run ../render143/runtime/python.exe lining141.py.
Sliding scale reference https://www.sealey.co.uk/brake-pad-thickness-gauge-vs058/
Our tool seats directly on the exposed lining rather than assuming backing thickness.
"""
from pathlib import Path
template=Path("running080.py").read_text()
exec(template[:template.index("for i,R in [(1,142)")])
# A hooked jaw and polished neck with an indexed, ribbed red barrel.
c=(0,0,10)
strip("red",[(3,-34),(7,-34),(9,-32),(9,23),(7,25),(3,25),(3,-34)],c)
for i in range(10):
 ring("rubber",8.9,9.4,-26+i*3,-24.4+i*3,c)
ring("satin111",3,8,-38,-34,c)
ring("phosphate",3,6,-64,-38,c)
ring("satin111",3,4.2,-81,-64,c)
box("satin111",(-82,6.8,10),2,8.4,6,.38)
ring("brass",3,8,25,29,c)
ring("phosphate",3,5,29,41,c)
# Open rail beside a sliding silver scale.
box("satin111",(58,-4.1,10),36,2.2,6,.5)
box("phosphate",(58,-.5,6.4),36,8,1.2,.3)
for i in range(13):
 box("ivory" if i!=9 else "red",(57+i,-4.1,13.1),.42,2 if (12-i)%5==0 else 1,.22)
emit("p5lining141")
cyl("zinc",2.9,-83,76,c)
ring("brass",2.8,3.6,74,76,c)
box("red",(69,0,13),1.2,4,.8,.24)
emit("p5depthPin141")
