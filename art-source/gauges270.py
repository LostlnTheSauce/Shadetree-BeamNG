"""Upper tray sidecar and individual probe geometry. Metres, Z up."""
from pathlib import Path
from math import sin, cos, pi
exec(Path('instruments700.py').read_text().split('for x in [-.313')[0])
# Two more slots at the end of the existing tray. Keep the laptop side open.
box("red",.412,.115,.108,.192,.222,.014)
box("dark",.412,.115,.122,.191,.212,.006)
for x in (.408,.503):box("ash",x,.114,.127,.005,.206,.007)
box("oxblood",.412,.222,.11,.192,.008,.041)
box("red",.483,.102,-.018,.012,.024,.128)
emit("wing270")
# Oil pressure gauge. Its moving needle is a separate piece.
cyl("rubber",.041,0,.026,0,.032,40)
cyl("chrome",.039,.026,.029,0,.032,40)
cyl("dark",.036,.029,.030,0,.032,40)
for i in range(41):
    a=(1.25-i*1.5/40)*pi
    def p(r):return (r*cos(a),.032+r*sin(a),.031)
    hose("red" if i<=5 else "ivory",[p(.022 if i%5==0 else .027),p(.033)],.00085)
cyl("nickel",.004,.030,.034,0,.032,12)
hose("brass",[(0,-.003,.012),(0,-.027,.012)],.007)
hose("rubber",[(0,-.026,.012),(0,-.065,.012),(-.007,-.079,.012),(-.028,-.08,.012),(-.033,-.069,.012),(-.033,-.034,.012)],.004)
hose("brass",[(-.033,-.04,.012),(-.033,-.025,.012)],.006)
emit("oilGauge")
hose("ember",[(-.005,0,0),(.027,0,0)],.00165)
emit("needle270")
# Inline tester with a glazed signal window and spring clip.
hose("rubber",[(0,.086,.014),(0,.052,.014)],.0115)
hose("paper",[(0,.053,.014),(0,.037,.014)],.013)
hose("glass",[(0,.038,.014),(0,.0,.014)],.011)
hose("paper",[(0,0,.014),(0,-.015,.014)],.013)
hose("rubber",[(0,-.015,.014),(0,-.066,.014),(-.009,-.08,.014),(-.026,-.08,.014),(-.033,-.07,.014),(-.033,-.025,.014)],.0036)
box("red",-.033,-.029,.008,.014,.047,.013)
for x in (-.038,-.028):box("nickel",x,.004,.009,.002,.026,.011)
emit("sparkLamp")
# Gauge test fitting, recessed steel centre and a hex at its base.
cyl("dark",.014,-.035,-.008,0,0,20)
cyl("brass",.012,-.008,.001,0,0,6)
cyl("nickel",.008,.001,.008,0,0,16)
cyl("dark",.0055,.008,.0086,0,0,16)
emit("tap270")
cyl('rubber',.0034,0,1,0,0,9)
emit("probeLead270")
cyl('brass',.007,-.006,.019,0,0,10)
cyl('rubber',.007,.019,.039,0,0,12)
emit("coupler270")

