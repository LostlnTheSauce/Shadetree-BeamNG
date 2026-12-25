"""Street parts counter. Run from the project root to regenerate stg_town290.dae."""
from pathlib import Path
exec(Path("project700.py").read_text(encoding="utf8").split("# wash station")[0])

# Enamel cabinet, rolled steel shutters, glazed fascia and striped canopy.
b("dark",0,0,.45,3.32,1.03,.9)
b("blue",0,-.512,.48,3.24,.029,.73)
for side in [-1,1]:
    b("ivory",0,side*.535,.73,3.26,.021,.045)
    b("paper",0,side*.535,.65,3.26,.021,.035)
    b("blue",side*1.682,.04,1.24,.072,.985,2.48)
    b("ash",side*1.684,-.46,1.62,.085,.065,1.46)
    b("blue",0,side*.591,2.26,3.46,.085,.361)
    sign("ALDER AUTO PARTS",0,side*.64,2.26,.183,"ivory",side>0)
b("slate",0,0,2.492,3.55,1.31,.114)
b("glow",0,-.246,2.414,2.81,.069,.052)
b("ash",0,.505,1.58,3.31,.06,1.54)
for i in range(10): b("dark",0,.465,1.031+i*.112,3.31,.03,.027)
b("alloy",0,0,.916,3.42,1.125,.064)
b("oak",0,0,.957,3.46,1.15,.025)
# Centers and sequence match samples[] in world700.lua. Use physical forms
# and labels, leaving prices and ownership in the live catalog.
Y=-.28
for i,label in enumerate(["BATTERY","FILTER","THERMO","PUMP","PRESS","FAN"]):
    x=(i-2.5)*.54
    b("rubber",x,Y,.976,.512,.482,.012)
    b("dark",x,-.588,.889,.502,.027,.127)
    sign(label,x,-.607,.891,.064,"ivory")
    # A backing card and low riser behind each small part. The runtime
    # uses the actual catalog model for each, including the 80 Ah battery.
    b("ivory",x,.06,1.18,.367,.029,.398)
    b("blue",x,.039,1.34,.367,.014,.042)
    if 1<=i<=4:
        b("slate",x,Y,1.012,.22,.192,.06)
        b("paper",x,Y-.098,1.012,.154,.005,.021)
save("town290")
