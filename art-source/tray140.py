"""Workshop parts tray. Base on z=0, ribbed mat supports parts at 18 mm."""
from pathlib import Path
exec(Path("project700.py").read_text(encoding="utf8").split("# wash station")[0])
b("ember",0,0,.005,.526,.316,.010)
b("rubber",0,0,.013,.514,.304,.006)
for i in range(-16,17):
    b("dark",i*.015,0,.017,.006,.300,.002)
for a in (-1,1):
    b("ember",0,a*.155,.027,.526,.006,.042)
    b("ember",a*.260,0,.027,.006,.305,.042)
    b("red",0,a*.155,.047,.53,.01,.004)
    b("red",a*.260,0,.047,.01,.30,.004)
    pipe("chrome",[(a*.26,-.085,.031),(a*.294,-.085,.065),(a*.294,.085,.065),(a*.26,.085,.031)],.005)
    pipe("rubber",[(a*.294,-.067,.065),(a*.294,.067,.065)],.011)
    for j in (-1,1):
        b("alloy",a*.264,j*.085,.029,.008,.021,.022)
        b("rubber",a*.203,j*.116,.002,.076,.038,.004)
    sign("PARTS",0,a*.155,.027,.023,"ivory",a==1)
save("partsTray140")
