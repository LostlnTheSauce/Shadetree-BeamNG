"""Permanent spin-on filter adapter. Local z=0 is the rubber gasket seat."""
from pathlib import Path
from math import cos,sin,pi
exec(Path("project700.py").read_text().split("# wash station")[0])
# The side of the upright crankcase is 115 mm inboard of the canister.
# Cast neck, gallery passages and the pad on the side of the block.
b("alloy",.120,0,.026,.036,.092,.061)
b("alloy",.064,0,.024,.112,.059,.033)
for s in (-1,1):
    pipe("alloy",[(.018,s*.023,.023),(.111,s*.023,.023)],.016,18)
    pipe("nickel",[(.009,s*.019,.039),(.113,s*.019,.048)],.0045,12)
    for z in (.008,.044):
        pipe("dark",[(.096,s*.035,z),(.106,s*.035,z)],.0075,12)
        pipe("nickel",[(.093,s*.035,z),(.098,s*.035,z)],.006,6)
        pipe("nickel",[(.093,s*.035,z),(.0932,s*.035,z)],.006,6)
cyl("alloy",.043,.004,.031,count=48)
cyl("alloy",.037,.031,.039,count=48)
cyl("nickel",.044,0,.006,count=56)
cyl("dark",.028,-.0007,0,count=48)
for i in range(8):
    a=2*pi*i/8
    cyl("alloy",.0044,-.001,-.0006,.020*cos(a),.020*sin(a),12)
cyl("nickel",.010,-.017,0,count=28)
for i in range(7):
    cyl("chrome",.0106,-.016+i*.002,-.0153+i*.002,count=28)
cyl("dark",.0067,-.0174,-.017,count=24)
save("oilAdapter143")

