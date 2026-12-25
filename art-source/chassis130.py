"""Original drivetrain and rear axle parts, in metres. Run from Shadetree."""
from pathlib import Path
import json
exec(Path("undercar500.py").read_text().split("def wheel(")[0])
# Rubber-isolated saddle and steel wings. Two captive fasteners live in Lua.
box('dark',0,0,-.022,.68,.072,.052)
box('rubber',0,0,.03,.125,.083,.038)
box('nickel',0,0,.068,.133,.086,.007)
for i in (-1,1):
    pipe('ash',[(i*.28,0,.002),(i*.386,0,.055),(i*.445,0,.055)],.031)
    box('dark',i*.424,0,.023,.114,.106,.019)
    box('dark',i*.424,0,.042,.041,.05,.048)
    cyl('alloy',.024,.020,.024,i*.424,0,16)
    cyl('rubber',.011,.018,.020,i*.424,0,16)
    box('nickel',i*.09,0,-.025,.009,.065,.005)
emit("cross130")
# Machined billet web between the ring gear and crank hub.
ring("nickel",.022,.062,0,.023)
ring("nickel",.114,.143,0,.023)
ring("alloy",.075,.137,.023,.026)
lathe("ash",[(.142,.002),(.146,.002),(.146,.016),(.142,.016)],count=180,pleat=.0035)
for a in around(12):
    radial("nickel",a,.086,.002,.071,.021,.018)
bolts(6,.044,.023)
emit("flywheel3")
# Street automatic with a ribbed red pan and a new pressure line.
src=Path("undercar500.py").read_text()
exec(src[src.index("for i in range(1,6):"):src.index("    emit('gearbox'")].replace("range(1,6)", "[4]"))
box('ember',0,.184,-.27,.19,.014,.26)
for i in range(8):
    box('nickel',0,.198,-.242+i*.029,.166,.004,.006)
pipe('brass',[(.101,0,-.23),(.125,0,-.22),(.125,.126,-.151),(.106,.126,-.151)],.006)
emit("gearbox6")

def brace(x,front,low,high,sign):
    a=(x,front,low)
    b=(x,front+.62*sign,low-.018)
    c=(x,front+.62*sign,high)
    pipe("red",[b,a,c],.017,12)
    pipe("red",[b,c],.015,12)
    for u,v in ((.28,.52),(.52,.76),(.76,.96)):
        pipe("oxblood",[(x,front+.62*u*sign,low-.018*u),
                        (x,front+.62*v*sign,low+(high-low)*v)],.009,8)
    for xx,y,z in (a,b,c):
        pipe("dark",[(xx-.024,y,z),(xx+.024,y,z)],.025)
        pipe("nickel",[(xx-.032,y,z),(xx+.032,y,z)],.012)
for n in (7,8):
    for z in (0,.338):
        pipe('dark',[(0,-.026,z),(0,.026,z)],.022)
        pipe('chrome',[(0,-.032,z),(0,.032,z)],.010)
    cyl("nickel",.01,0,.338)
    cyl("brass",.024,.016,.183)
    cyl("dark",.025,.064,.13)
    cyl("red",.026,.076,.09)
    cyl("nickel",.026,.167,.176)
    cyl("dark",.019,.229,.318)
    pipe("ember",[(0,0,.034),(.033,0,.034)],.009)
    if n==8: brace(.057,.595,.028,.252,-1)
    save("r6rearShock"+str(n))
out=Path('mod/vehicles/barstow')
for side in (-1,1): brace(side*.555,.78,.2,.43,1)
save('ladder130')

def dampers(ladder):
    item=dict(information=dict(authors="Shadetree",name="Lake ladder damper pair" if ladder else "Lake adjustable rear dampers",value=739 if ladder else 369),
              slotType="barstow_shock_R",variables=[["name","type","unit","category","default","min","max","title","description"],
              ["$damp_bump_R","range","N/m/s","Suspension",3000,500,7500,"Rear compression","Low speed damping",{"stepDis":100}],
              ["$damp_rebound_R","range","N/m/s","Suspension",7000,500,15000,"Rear rebound","Low speed damping",{"stepDis":100}]],
              flexbodies=[["mesh","[group]:","nonFlexMaterials"],["barstow_shock_R",["barstow_shock_R"]]],
              beams=[["id1:","id2:"]])
    if ladder: item["flexbodies"].append(["stg_ladder130",["barstow_axle_R","barstow_leaf_R"]])
    for side in ('l','r'):
        a,b="axsh"+side,"b6"+side*2
        item["beams"].append([a,b,dict(beamType="|BOUNDED",beamLongBound=1,beamShortBound=1,
            beamSpring=0,beamDamp="$damp_bump_R",beamDampFast="$=$damp_bump_R*0.55",
            beamDampRebound="$damp_rebound_R",beamDampReboundFast="$=$damp_rebound_R*0.55",
            beamDampVelocitySplit=.32,dampCutoffHz=450,beamLimitSpring=0,beamLimitDamp=0,beamDeform=14000,beamStrength=132000)])
        item["beams"].append([a,b,dict(beamType="|BOUNDED",beamSpring=0,beamDamp=0,
            beamLimitSpring=245000,beamLimitDamp=4400,longBoundRange=.08,shortBoundRange=.09,
            boundZone=.04,beamLimitDampRebound=0,dampCutoffHz=450,beamDeform=16000,beamStrength=135000)])
        if ladder:
            # The front segment of the leaf already constrains the lower leg.
            # Add a compliant upper stay to oppose axle rotation, not tire grip.
            item["beams"].append(["rx1"+side,"ax2"+side,dict(beamType="|NORMAL",beamSpring=235000,
                beamDamp=410,beamPrecompression=1,beamDeform=27000,beamStrength=70000)])
    return item
(out/'stg130_lake.jbeam').write_text(json.dumps({'barstow_shock_R_stg130':dampers(False),'barstow_shock_R_ladder130':dampers(True)},indent=2))

