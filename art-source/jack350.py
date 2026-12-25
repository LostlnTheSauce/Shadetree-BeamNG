"""Rolling workshop jack with a removable frame saddle. All dimensions in metres."""
from pathlib import Path
exec(Path("undercar500.py").read_text(encoding="utf8").split("def around")[0])
# Narrow service cart runs transversely between the wheels. Long handle stays outside.
for s in [-1,1]:
    box('red',-.31,s*.112,.042,1.79,.037,.047)
    box('oxblood',-.31,s*.112,.034,1.79,.038,.012)
    for x in [-1.128,.493]:
        y=s*.143
        pipe('rubber',[(x,y-.024,.043),(x,y+.024,.043)],.043,16)
        pipe('ash',[(x,y-.029,.043),(x,y+.029,.043)],.028,12)
        pipe('nickel',[(x,y-.034,.043),(x,y+.034,.043)],.012,6)
    pipe('dark',[(-1.213,s*.069,.092),(-1.119,s*.069,.057)],.023)
    for x in [-.57,.57]:
        box('oxblood',x,s*.194,.043,.068,.38,.036)
        pipe('rubber',[(x-.023,s*.36,.033),(x+.023,s*.36,.033)],.033,14)
for x in [-.57,.57]:
    box('red',x,0,.051,.112,.51,.033)
    for y in [-.193,.193]:
        cyl('dark',.046,.043,.098,x,y,16)
        cyl('red',.042,.098,.113,x,y,16)
box('ash',-1.103,0,.051,.245,.202,.053)
box('red',-1.121,0,.097,.183,.182,.045)
box('ivory',-1.123,0,.143,.097,.096,.001)
for x in [-1.15,-1.122,-1.103]:
    box('dark',x,0,.144,.009,.084,.001)
pipe('nickel',[(-1.208,-.123,.103),(-1.208,.123,.103)],.02)
cyl('brass',.024,.142,.166,-1.09,-.058,6)
save('jack350')
# Handle rotates at the pin whenever a pump stroke is accepted.
pipe('dark',[(0,0,0),(-.072,0,.142)],.034)
pipe('red',[(-.05,0,.093),(-.47,0,.775)],.021)
pipe('nickel',[(-.325,0,.54),(-.343,0,.569)],.025)
pipe('rubber',[(-.342,0,.562),(-.48,0,.794)],.029)
save('jackHandle350')
# Ram scales along local Z. The head and pads retain their dimensions.
for x in [-.57,.57]:
    for y in [-.193,.193]:
        cyl('chrome',.029,0,.38,x,y,16)
save('jackPistons350')
for x in [-.57,.57]:
    box('red',x,0,.114,.077,.80,.044)
    for s in [-1,1]:
        y=.366*s
        box('ash',x,y,.158,.12,.105,.014)
        box('rubber',x,y,.172,.118,.103,.044)
        box('paper',x,y,.148,.078,.11,.012)
        cyl('nickel',.012,.158,.165,x,s*.278,6)
for y in [-.193,.193]:
    box('ash',0,y,.114,1.07,.046,.041)
save('jackPad350')
# Open contact ears attach to the stand and stay readable below the sill.
for s in [-1,1]:
    box('dark',0,s*.023,.005,.152,.014,.048)
    box('paper',0,s*.031,.011,.135,.003,.015)
box('rubber',0,0,.053,.147,.065,.012)
save('standSeat350')
# Outward-facing slide handles stay visible under the rocker panels.
pipe('nickel',[(0,0,.248),(.282,0,.197)],.012)
pipe('dark',[(.23,0,.206),(.352,0,.184)],.022)
pipe('red',[(.245,0,.203),(.335,0,.187)],.023)
pipe('paper',[(.34,0,.186),(.353,0,.184)],.023)
save('standGrip350')

